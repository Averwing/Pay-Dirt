-- Learns good places to farm in the background, while you just play: what your loot is worth,
-- where it came from and the way you walked. Finds are passed on like trails, without names.
-- Everything learned lives in the saved settings, never in the add-on's files, so an update
-- can't overwrite it.
local _, ns = ...
local IDLE, AWAY = 180, 600      -- seconds without loot that end a stretch; outside that end a dungeon
local LEAST, MOST = 600, 40      -- seconds a stretch must last; finds that are kept
local LOOTS, MONTH = 15, 30 * 86400
local KINDS = { herb = true, ore = true, skin = true, mob = true, dungeon = true, group = true }
local GOODS = { [6] = "skin", [7] = "ore", [9] = "herb" } -- trade goods: leather, metal and stone, herbs
local out, den, door             -- the stretch outdoors, the dungeon, and where you last stood outside

local function hidden(v) return issecretvalue and issecretvalue(v) end
local function on() return PayDirtDB.learn ~= false end
local function gold(silver) return ns.Coins(silver * 100) end

-- Zones, not caves or towns inside them.
local function zone()
  local map = C_Map.GetBestMapForUnit("player")
  for _ = 1, 4 do
    local info = map and C_Map.GetMapInfo(map)
    if not info then return end
    if info.mapType == 3 then return map end
    map = info.parentMapID
  end
end

-- One lucky item can't make a spot look good: it adds a quarter of the rest at most.
local function fair(w) return math.min(w.copper, (w.copper - w.big) * 1.25) end
local function best(items)
  local list = {}
  for id, i in pairs(items) do list[#list + 1] = { id, i.worth, i.n >= 3 } end
  -- What drops again and again tells what the farm is; a lucky find comes after it.
  table.sort(list, function(a, b) if a[3] ~= b[3] then return a[3] end if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
  local ids = {}
  for i = 1, math.min(3, #list) do ids[i] = list[i][1] end
  return ids
end
local function fresh(map)
  return { map = map, start = time(), last = time(), copper = 0, big = 0, loots = 0, items = {}, kinds = {}, path = {}, level = UnitLevel("player") }
end
local function count(w, worth, id)
  w.last, w.copper, w.loots = time(), w.copper + worth, w.loots + 1
  if not id then w.kinds.mob = (w.kinds.mob or 0) + worth return end
  w.big = math.max(w.big, worth)
  local i = w.items[id] or { worth = 0, n = 0 }
  w.items[id], i.worth, i.n = i, i.worth + worth, i.n + 1
  local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
  local kind = class == 7 and GOODS[sub] or "mob"
  w.kinds[kind] = (w.kinds[kind] or 0) + worth
end

-- Finds ----------------------------------------------------------------------
local function middle(path)
  local x, y, n = 0, 0, #path / 2
  for i = 1, #path, 2 do x, y = x + path[i], y + path[i + 1] end
  return x / n, y / n
end
local function same(a, b)
  if a.map ~= b.map or a.kind ~= b.kind or (a.inst or 0) ~= (b.inst or 0) then return false end
  return (a.inst or 0) > 0 or (a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 < 12 ^ 2
end
local function near(list, f)
  for i, e in ipairs(list) do if same(e, f) then return e, i end end
end
-- Drops the poorest one when there are too many.
local function trim(list, worth)
  while #list > MOST do
    local low = 1
    for i = 2, #list do if worth(list[i]) < worth(list[low]) then low = i end end
    table.remove(list, low)
  end
end
local function proven(e) return e.runs >= 2 or e.minutes >= 20 end

-- A finished stretch of your own. A better run brings its trail; a poorer one never replaces it.
function ns.KeepFind(f)
  if f.silver < 100 then return end
  f.x, f.y = middle(f.path)
  local e = near(PayDirtDB.found, f)
  local was = e and proven(e)
  if e then
    local all = e.minutes + f.minutes
    e.silver = math.floor((e.silver * e.minutes + f.silver * f.minutes) / all + .5)
    e.minutes, e.runs = math.min(600, all), e.runs + 1
    if f.silver > e.best then
      e.best, e.items, e.level = f.silver, f.items, f.level
      if #f.path >= 24 or #e.path < 24 then e.path = f.path end
    end
  else
    e = f
    e.id = ("found-%d-%s-%d-%d"):format(f.map, f.kind, f.inst or 0, math.floor(f.x) * 100 + math.floor(f.y))
    e.best, e.runs = f.silver, 1
    table.insert(PayDirtDB.found, e)
    trim(PayDirtDB.found, function(v) return v.silver end)
    if not near(PayDirtDB.found, f) then return end
  end
  ns.TellFind(e)
  if proven(e) and not was then
    local spot = ns.FoundSpot(e.id)
    if spot then
      ns.Print(("New find: %s, %s, %s an hour. Look under Finds."):format(spot.name, spot.zone, gold(e.silver)))
      ns.Say("found", nil, "cheer")
    end
  end
  ns.Refresh()
end

-- Is this one of the farms on our list? Then your trail belongs to that one.
local function listed(kind, map, path)
  for _, spot in ipairs(ns.spots) do
    if spot.kind == kind and ns.MapID(spot.zone) == map then
      local marks = {}
      for _, flat in ipairs(ns.trails[spot.id] or {}) do for i = 1, #flat, 2 do marks[#marks + 1] = { flat[i], flat[i + 1] } end end
      for _, p in ipairs(spot.pts or {}) do marks[#marks + 1] = p end
      local close = 0
      for i = 1, #path, 2 do
        for _, m in ipairs(marks) do
          if (m[1] - path[i]) ^ 2 + (m[2] - path[i + 1]) ^ 2 < 6 ^ 2 then close = close + 1 break end
        end
      end
      if close / (#path / 2) >= .6 then return spot end
    end
  end
end

local function finishOut()
  local w = out
  out = nil
  if not w then return end
  local seconds = w.last - w.start
  if seconds < LEAST or w.loots < LOOTS then return end
  for i = #w.path, w.upTo + 1, -1 do w.path[i] = nil end -- the walk home isn't part of it
  if #w.path < 2 then return end
  local kind, most = "mob", 0
  for k, worth in pairs(w.kinds) do if worth > most then kind, most = k, worth end end
  local copper = fair(w)
  local spot = listed(kind, w.map, w.path)
  if spot then return ns.RunSaved({ id = spot.id, copper = copper, path = w.path }, seconds) end
  ns.KeepFind({ map = w.map, kind = kind, path = #w.path > 4 and ns.Simplify(w.path) or w.path, items = best(w.items),
    level = w.level, silver = math.floor(copper * 36 / seconds + .5), minutes = math.min(600, math.floor(seconds / 60)) })
end

local function finishDen()
  local w = den
  den = nil
  if not w or not w.door then return end
  local seconds = (w.left or w.last) - w.start -- the time between runs counts too
  if seconds < LEAST or w.loots < LOOTS then return end
  ns.KeepFind({ map = w.door[1], kind = w.group and "group" or "dungeon", inst = w.inst, path = { w.door[2], w.door[3] },
    items = best(w.items), level = w.level, silver = math.floor(fair(w) * 36 / seconds + .5), minutes = math.min(600, math.floor(seconds / 60)) })
end

-- Watching -------------------------------------------------------------------
-- Called for the coins and items you loot while no farm is being timed.
function ns.Learned(worth, id)
  if not on() then return end
  local inside, where = IsInInstance()
  if inside then
    if where == "party" and den then
      count(den, worth, id)
      den.group = den.group or IsInGroup() or nil
    end
    return
  end
  local map = zone()
  if not map then return end
  if out and (out.map ~= map or time() - out.last > IDLE) then finishOut() end
  if not out then
    local x, y = ns.PlayerOn(map)
    out = fresh(map)
    out.path = x and { math.floor(x * 10 + .5) / 10, math.floor(y * 10 + .5) / 10 } or {}
  end
  count(out, worth, id)
  out.upTo = #out.path
end

local function watch()
  if not on() or ns.Session() then finishOut() finishDen() return end
  local inside, where = IsInInstance()
  if inside then
    finishOut()
    if where ~= "party" then return finishDen() end
    local _, _, _, _, _, _, _, inst = GetInstanceInfo()
    if hidden(inst) or not inst then return end
    if den and den.inst ~= inst then finishDen() end
    if not den then
      den = fresh()
      den.inst, den.door = inst, door
    end
    den.left = nil
    return
  end
  if den then
    den.left = den.left or time()
    if time() - den.left > AWAY then finishDen() end
  end
  local map = zone()
  local x, y = ns.PlayerOn(map)
  if x then door = { map, math.floor(x * 10 + .5) / 10, math.floor(y * 10 + .5) / 10 } end
  if not out then return end
  if map ~= out.map or time() - out.last > IDLE or UnitOnTaxi("player") then return finishOut() end
  local p = out.path
  local n = #p
  if not x or n >= 1600 or n >= 2 and (p[n - 1] - x) ^ 2 + (p[n] - y) ^ 2 < .8 ^ 2 then return end
  p[n + 1], p[n + 2] = door[2], door[3]
end

-- Sharing --------------------------------------------------------------------
-- "F;map;kind;silver;minutes;level;dungeon;items;part/total;x,y x,y ..."
function ns.TellFind(e, now)
  if PayDirtDB.share == false then return end
  local head = ("F;%d;%s;%d;%d;%d;%d;%s;"):format(e.map, e.kind, math.min(99999, e.silver), e.minutes, e.level, e.inst or 0, table.concat(e.items, ","))
  local total = math.ceil(#e.path / 40)
  for part = 1, total do
    local words = {}
    for i = (part - 1) * 40 + 1, math.min(part * 40, #e.path), 2 do words[#words + 1] = ("%d,%d"):format(e.path[i] * 10 + .5, e.path[i + 1] * 10 + .5) end
    ns.Send(head .. part .. "/" .. total .. ";" .. table.concat(words, " "), now)
  end
end

local bits, held = {}, 0
function ns.HearFind(text, who)
  local head, map, kind, silver, minutes, level, inst, items, part, total, body =
    text:match("^(F;(%d+);(%a+);(%d+);(%d+);(%d+);(%d+);([%d,]*);)(%d)/(%d);([%d, ]+)$")
  if not head then return end
  map, silver, minutes, level, inst, part, total = tonumber(map), tonumber(silver), tonumber(minutes), tonumber(level), tonumber(inst), tonumber(part), tonumber(total)
  local info = map <= 99999 and C_Map.GetMapInfo(map)
  if not info or info.mapType ~= 3 or not KINDS[kind] or (kind == "dungeon" or kind == "group") ~= (inst > 0) then return end
  local top = 0
  for _, s in ipairs(ns.spots) do top = math.max(top, s.hi or s.lo) end
  if silver < 100 or silver > top * 150 or minutes < 10 or minutes > 600 or level < 1 or level > 60 or inst > 99999 then return end
  if part < 1 or part > total or total > 5 then return end
  local key = who .. head .. total
  if not bits[key] then
    held = held + 1
    if held > 30 then bits, held = {}, 1 end
    bits[key] = {}
  end
  bits[key][part] = body
  local path = {}
  for i = 1, total do
    if not bits[key][i] then return end
    for x, y in bits[key][i]:gmatch("(%d+),(%d+)") do
      x, y = tonumber(x), tonumber(y)
      if x > 1000 or y > 1000 then return end
      path[#path + 1], path[#path + 2] = x / 10, y / 10
    end
  end
  bits[key] = nil
  held = held - 1
  if #path < 2 or #path > 200 then return end
  local ids = {}
  for id in items:gmatch("%d+") do if #ids < 3 and #id < 8 then ids[#ids + 1] = tonumber(id) end end
  local f = { map = map, kind = kind, inst = inst > 0 and inst or nil, path = path, items = ids, level = level, best = silver }
  f.x, f.y = middle(path)
  local e = near(PayDirtDB.foundBy, f)
  if not e then
    e = f
    e.by = {}
    e.id = ("heard-%d-%s-%d-%d"):format(map, kind, inst, math.floor(f.x) * 100 + math.floor(f.y))
    table.insert(PayDirtDB.foundBy, e)
  elseif silver > e.best and (#path >= 24 or #e.path < 24) then
    e.path, e.items, e.level, e.best = path, ids, level, silver
  end
  local miners, oldest = 0, nil
  e.by[who] = { silver = silver, at = time() }
  for k, r in pairs(e.by) do miners = miners + 1 if not oldest or r.at < e.by[oldest].at then oldest = k end end
  if miners > 40 then e.by[oldest] = nil end
  trim(PayDirtDB.foundBy, function(v) return v.best end)
  ns.Refresh()
end

-- The finds as spots for the list --------------------------------------------
local spots = {}
local function nameOf(e)
  if e.inst then
    local name = GetRealZoneText(e.inst)
    return (name and name ~= "" and name or "Dungeon") .. (e.kind == "group" and " with a group" or ", solo")
  end
  local item = e.items[1] and C_Item.GetItemInfo(e.items[1])
  if e.items[1] and not item then C_Item.RequestLoadItemDataByID(e.items[1]) end
  return (item or ns.KIND[e.kind]) .. (e.kind == "mob" and " hunt" or " loop")
end
local function spotFor(e)
  local s = spots[e.id] or { id = e.id, found = true }
  spots[e.id] = s
  local info = C_Map.GetMapInfo(e.map)
  local loot = {}
  for _, id in ipairs(e.items) do loot[#loot + 1] = C_Item.GetItemInfo(id) end
  s.name, s.zone, s.loot = nameOf(e), info and info.name or "?", #loot > 0 and table.concat(loot, ", ") or "Coins and odds and ends"
  s.kind, s.level = e.inst and "dungeon" or e.kind, math.max(1, e.level - 3)
  s.skill = ns.GATHER[e.kind] and 1 or nil
  s.path, s.pts = #e.path >= 24 and e.path or nil, { { e.path[1], e.path[2] } }
  s.solo = e.kind ~= "group"
  return s
end
function ns.FoundSpots()
  local list, used = {}, {}
  for _, e in ipairs(PayDirtDB.found) do
    local s = spotFor(e)
    local other = near(PayDirtDB.foundBy, e)
    s.miners = 0
    if other then
      used[other] = true
      for _ in pairs(other.by) do s.miners = s.miners + 1 end
      -- Their way shows only when it earned more than yours.
      if other.best > e.best and #other.path >= 24 then s.path = other.path end
    end
    s.lo, s.mine, s.sure = e.silver / 100, e, proven(e)
    s.timed = not s.sure or nil
    list[#list + 1] = s
  end
  for i = #PayDirtDB.foundBy, 1, -1 do
    local e = PayDirtDB.foundBy[i]
    local worth = {}
    for k, r in pairs(e.by) do
      if time() - r.at > MONTH then e.by[k] = nil else worth[#worth + 1] = r.silver end
    end
    if #worth == 0 then table.remove(PayDirtDB.foundBy, i)
    elseif not used[e] then
      table.sort(worth)
      local s = spotFor(e)
      s.lo, s.mine, s.miners, s.sure = worth[math.ceil(#worth / 2)] / 100, nil, #worth, #worth >= 3
      s.timed = not s.sure or nil
      list[#list + 1] = s
    end
  end
  return list
end
function ns.FoundSpot(id)
  if not tostring(id):find("^%a+%-%d") then return end
  for _, s in ipairs(ns.FoundSpots()) do if s.id == id then return s end end
end

-- For Pack Rat and Long Overdue: the ways really walked by you or another miner, never the
-- planned ones, as { continent = 1, { north, west }, ... } in yards. Theirs to read; the
-- lists are made fresh, so nothing of ours can be changed by accident.
PayDirtAPI = PayDirtAPI or {}
function PayDirtAPI.WalkedTrails()
  local all = {}
  local function give(map, flat)
    if not map or #flat < 4 then return end
    local list = {}
    for i = 1, #flat, 2 do
      local continent, north, west = ns.World(map, flat[i], flat[i + 1])
      if continent then
        list.continent = continent
        list[#list + 1] = { north, west }
      end
    end
    if #list > 1 then all[#all + 1] = list end
  end
  for _, set in ipairs({ "paths", "shared" }) do
    for id, p in pairs(PayDirtDB and PayDirtDB[set] or {}) do
      local spot = ns.Find(id)
      give(p.map or spot and ns.MapID(spot.zone), p)
    end
  end
  for _, set in ipairs({ "found", "foundBy" }) do
    for _, e in ipairs(PayDirtDB and PayDirtDB[set] or {}) do give(e.map, e.path) end
  end
  return all
end

-- Starting -------------------------------------------------------------------
function ns.StartLearning()
  PayDirtDB.found, PayDirtDB.foundBy = PayDirtDB.found or {}, PayDirtDB.foundBy or {}
  -- A reload or a short break doesn't lose what you were doing.
  local w = PayDirtCharDB.watch
  PayDirtCharDB.watch = nil
  if w and time() - w.at < IDLE then out, den, door = w.out, w.den, w.door
  elseif w then
    out, den, door = w.out, w.den, w.door
    finishOut()
    finishDen()
  end
  -- An update may take a farm off the list. A trail learned there stays, as a find.
  local gone = {}
  for _, set in ipairs({ "paths", "shared" }) do
    for id, p in pairs(PayDirtDB[set]) do
      local spot = ns.Find(id)
      if spot then p.map, p.kind, p.level = ns.MapID(spot.zone), spot.kind, spot.level
      elseif p.map and p.kind then gone[#gone + 1] = { set, id, p } end
    end
  end
  for _, g in ipairs(gone) do
    local set, id, p = g[1], g[2], g[3]
    local path = {}
    for i, v in ipairs(p) do path[i] = v end
    PayDirtDB[set][id] = nil
    local f = { map = p.map, kind = p.kind, path = path, items = {}, level = p.level or 1, silver = p.silver, minutes = 20 }
    if set == "paths" then ns.KeepFind(f)
    else
      f.x, f.y = middle(path)
      if not near(PayDirtDB.foundBy, f) then
        f.id, f.best, f.by = "heard-" .. p.map .. "-" .. id, p.silver, { [0] = { silver = p.silver, at = time() } }
        table.insert(PayDirtDB.foundBy, f)
      end
    end
  end
  local frame, wait = CreateFrame("Frame"), 0
  frame:SetScript("OnUpdate", function(_, elapsed)
    wait = wait - elapsed
    if wait <= 0 then wait = 2 watch() end
  end)
  if PayDirtDB.toured and not PayDirtDB.learnTold then
    ns.Print("New: I now learn good places to farm while you just play, and " .. (PayDirtDB.share == false and "keep them for you" or "pass them on like trails, without names") .. ". See Finds in the window. /paydirt learn turns it off.")
  end
  PayDirtDB.learnTold = true
end
function ns.StopLearning()
  if out or den then PayDirtCharDB.watch = { at = time(), out = out, den = den, door = door } end
end
