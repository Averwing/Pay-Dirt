-- Remembers what you find and walk while farming, and swaps it with other Pay Dirt! players:
-- ore and herb spots, gold an hour, and good trails. Never who found it: names aren't kept or passed on.
-- Everything waits two minutes before it is sent, so nobody can use it to follow you.
local _, ns = ...
local PREFIX = "PayDirt"
local EVERY, DELAY, MOST = 20, 120, 600
local queue, heard, parts = {}, {}, {}

local function hidden(v) return issecretvalue and issecretvalue(v) end
local function send(text, now)
  if PayDirtDB.share == false then return end
  queue[#queue + 1] = { text = text, at = now and 0 or GetTime() }
end
ns.Send = send

-- Finds: kind -> map -> small square -> x and y in tenths of a percent, packed in one number.
local function remember(kind, map, x, y)
  local kinds = PayDirtDB.finds
  kinds[kind] = kinds[kind] or {}
  kinds[kind][map] = kinds[kind][map] or {}
  local land, cell = kinds[kind][map], math.floor(x / 8) * 1000 + math.floor(y / 8)
  if land[cell] then return false end
  local count = 0
  for _ in pairs(land) do count = count + 1 end
  if count >= MOST then return false end
  land[cell] = x * 10000 + y
  return true
end

local lastGuid
function ns.Gathered()
  local guid = GetLootSourceInfo and GetLootSourceInfo(1)
  if hidden(guid) or not guid or guid == lastGuid then return end
  local id = tonumber((select(6, strsplit("-", guid))))
  local kind = guid:find("^GameObject") and ns.nodeKind[id]
  if not kind then return end
  lastGuid = guid
  local map = C_Map.GetBestMapForUnit("player")
  local x, y = ns.PlayerOn(map)
  if not x then return end
  x, y = math.floor(x * 10 + .5), math.floor(y * 10 + .5)
  if remember(kind, map, x, y) then send(("N;%s;%d;%d,%d"):format(kind, map, x, y)) end
end

-- The trail you walk while timing a farm -------------------------------------
function ns.Track()
  local s = ns.Session()
  local spot = s and ns.Find(s.id)
  if not spot or spot.kind == "dungeon" then return end
  local x, y = ns.PlayerOn(ns.MapID(spot.zone))
  if not x then return end
  s.path = s.path or {}
  local n = #s.path
  if n >= 2 and (s.path[n - 1] - x) ^ 2 + (s.path[n] - y) ^ 2 < .8 ^ 2 then return end
  if n >= 1600 then return end
  s.path[n + 1], s.path[n + 2] = math.floor(x * 10 + .5) / 10, math.floor(y * 10 + .5) / 10
end

-- Leaves out points that a straight line passes close to, until at most 90 are left.
local function simplify(flat)
  local off = .3
  while true do
    local keep = {}
    local function walk(a, b)
      local ax, ay, bx, by = flat[a * 2 - 1], flat[a * 2], flat[b * 2 - 1], flat[b * 2]
      local dx, dy = bx - ax, by - ay
      local long, far, at = dx * dx + dy * dy, off * off, nil
      for i = a + 1, b - 1 do
        local px, py = flat[i * 2 - 1] - ax, flat[i * 2] - ay
        local t = long > 0 and math.max(0, math.min(1, (px * dx + py * dy) / long)) or 0
        local d = (px - dx * t) ^ 2 + (py - dy * t) ^ 2
        if d > far then far, at = d, i end
      end
      if at then walk(a, at) walk(at, b) else keep[#keep + 1] = b end
    end
    keep[1] = 1
    walk(1, #flat / 2)
    if #keep <= 90 then
      local out = {}
      for _, i in ipairs(keep) do out[#out + 1] = flat[i * 2 - 1] out[#out + 1] = flat[i * 2] end
      return out
    end
    off = off * 1.4
  end
end

ns.Simplify = simplify

local function tellPath(id, path, now)
  local total = math.ceil(#path / 48)
  for part = 1, total do
    local words = {}
    for i = (part - 1) * 48 + 1, math.min(part * 48, #path), 2 do words[#words + 1] = ("%d,%d"):format(path[i] * 10 + .5, path[i + 1] * 10 + .5) end
    send(("P;%s;%d;%d/%d;%s"):format(id, path.silver, part, total, table.concat(words, " ")), now)
  end
end
function ns.RunSaved(session, seconds)
  local silver = math.floor(session.copper * 36 / seconds + .5)
  if silver < 1 then return end
  local spot = ns.Find(session.id)
  if spot and spot.found then
    if session.path and #session.path >= 24 and spot.mine then
      ns.KeepFind({ map = spot.mine.map, kind = spot.mine.kind, path = simplify(session.path), items = spot.mine.items,
        level = UnitLevel("player"), silver = silver, minutes = math.min(600, math.floor(seconds / 60)) })
    end
    return
  end
  send(("R;%s;%d;%d"):format(session.id, silver, math.min(600, seconds / 60)))
  local had = PayDirtDB.paths[session.id]
  if session.path and #session.path >= 24 and (not had or silver > had.silver) then
    local path = simplify(session.path)
    path.silver = silver
    path.map, path.kind = spot and ns.MapID(spot.zone), spot and spot.kind -- kept for when an update drops the farm
    PayDirtDB.paths[session.id] = path
    tellPath(session.id, path)
  end
end

-- What other miners make: the middle result, and how many there are.
function ns.Others(spot)
  local list = {}
  for _, r in pairs(PayDirtDB.others[spot.id] or {}) do list[#list + 1] = r.silver end
  if #list == 0 then return end
  table.sort(list)
  return list[math.ceil(#list / 2)] * 100, #list
end

-- Listening. Everything is checked before it is believed. ---------------------
local function believable(spot, silver) return spot and silver >= 1 and silver <= (spot.hi or spot.lo) * 300 end
local function code(name) -- a number instead of the name, so one miner counts once
  local n = 5381
  for i = 1, #name do n = (n * 33 + name:byte(i)) % 4294967296 end
  return n
end
function ns.Hear(text, sender)
  if text:find("^F;") then return ns.HearFind(text, code(sender)) end
  local kind, map, spots = text:match("^N;(%a+);(%d+);([%d, ]+)$")
  if kind then
    map = tonumber(map)
    if (kind ~= "ore" and kind ~= "herb") or map > 99999 or not C_Map.GetMapInfo(map) then return end
    for x, y in spots:gmatch("(%d+),(%d+)") do
      x, y = tonumber(x), tonumber(y)
      if x > 0 and x < 1000 and y > 0 and y < 1000 then remember(kind, map, x, y) end
    end
    return
  end
  local id, silver, minutes = text:match("^R;([%a%-]+);(%d+);(%d+)$")
  if id then
    silver, minutes = tonumber(silver), tonumber(minutes)
    if not believable(ns.Find(id), silver) or minutes < 10 or minutes > 600 then return end
    local list = PayDirtDB.others[id] or {}
    PayDirtDB.others[id] = list
    list[code(sender)] = { silver = silver, at = time() }
    local count, oldest = 0, nil
    for k, r in pairs(list) do count = count + 1 if not oldest or r.at < list[oldest].at then oldest = k end end
    if count > 40 then list[oldest] = nil end
    return
  end
  local pid, psilver, part, total, body = text:match("^P;([%a%-]+);(%d+);(%d)/(%d);([%d, ]+)$")
  if not pid then return end
  psilver, part, total = tonumber(psilver), tonumber(part), tonumber(total)
  if not believable(ns.Find(pid), psilver) or total > 4 or part < 1 or part > total then return end
  local had = PayDirtDB.shared[pid]
  if had and had.silver >= psilver then return end
  local key = sender .. pid .. psilver
  parts[key] = parts[key] or {}
  parts[key][part] = body
  local path = { silver = psilver }
  for i = 1, total do
    if not parts[key][i] then return end
    for x, y in parts[key][i]:gmatch("(%d+),(%d+)") do
      x, y = tonumber(x), tonumber(y)
      if x > 1000 or y > 1000 then return end
      path[#path + 1], path[#path + 2] = x / 10, y / 10
    end
  end
  parts = {}
  if #path >= 16 and #path <= 200 then PayDirtDB.shared[pid] = path ns.Refresh() end
end

-- Telling: one short message every 20 seconds, on one channel at a time. When there is
-- nothing new, something already known is passed along, so it travels from miner to miner.
local function known()
  if #PayDirtDB.found > 0 and math.random(4) == 1 then return ns.TellFind(PayDirtDB.found[math.random(#PayDirtDB.found)], true) end
  local pick, seen = nil, 0
  for kind, lands in pairs(PayDirtDB.finds) do
    for map, land in pairs(lands) do
      seen = seen + 1
      if math.random(seen) == 1 then pick = { kind, map, land } end
    end
  end
  local id, path
  seen = 0
  for _, set in ipairs({ PayDirtDB.paths, PayDirtDB.shared }) do
    for k, p in pairs(set) do
      seen = seen + 1
      if math.random(seen) == 1 then id, path = k, p end
    end
  end
  if path and (not pick or math.random(6) == 1) then return tellPath(id, path, true) end
  if not pick then return end
  local all, words = {}, {}
  for _, v in pairs(pick[3]) do all[#all + 1] = v end
  for _ = 1, math.min(20, #all) do
    local v = table.remove(all, math.random(#all))
    words[#words + 1] = math.floor(v / 10000) .. "," .. v % 10000
  end
  send(("N;%s;%d;%s"):format(pick[1], pick[2], table.concat(words, " ")), true)
end
local turn = 0
function ns.Tell()
  -- Nothing is sent before the tour has explained sharing.
  if PayDirtDB.share == false or not PayDirtDB.toured or InCombatLockdown() or IsInInstance()
    or C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
  if #queue == 0 then known() end
  for i, item in ipairs(queue) do
    if GetTime() - item.at >= DELAY or item.at == 0 then
      -- "YELL" reaches add-ons close by. Nothing shows in anyone's chat.
      local channels = { "YELL" }
      if IsInGuild() then channels[#channels + 1] = "GUILD" end
      if IsInGroup() then channels[#channels + 1] = IsInRaid() and "RAID" or "PARTY" end
      turn = turn % #channels + 1
      item.left = item.left or #channels
      pcall(C_ChatInfo.SendAddonMessage, PREFIX, item.text, channels[turn])
      item.left = item.left - 1
      if item.left <= 0 then table.remove(queue, i) end
      return
    end
  end
  while #queue > 60 do table.remove(queue, 1) end
end

function ns.StartSharing()
  C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
  local ear = CreateFrame("Frame")
  ear:RegisterEvent("CHAT_MSG_ADDON")
  ear:SetScript("OnEvent", function(_, _, prefix, text, _, sender)
    if hidden(prefix) or hidden(text) or hidden(sender) or prefix ~= PREFIX or PayDirtDB.share == false then return end
    if not sender or sender:match("^[^%-]+") == ns.Name() or #text > 255 then return end
    local now = GetTime()
    if heard[sender] and now - heard[sender] < 5 then return end
    heard[sender] = now
    ns.Hear(text, sender)
  end)
  local tell, track = EVERY, 0
  ear:SetScript("OnUpdate", function(_, elapsed)
    tell, track = tell - elapsed, track - elapsed
    if track <= 0 then track = 2 ns.Track() end
    if tell <= 0 then tell = EVERY + math.random() * 5 ns.Tell() end
  end)
end
