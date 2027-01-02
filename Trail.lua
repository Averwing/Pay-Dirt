-- Draws the trail to farm on the world map and the minimap, and the way to it over ground
-- that Pack Rat and Long Overdue have learned (they are only read, never changed).
local _, ns = ...
local TEX = "Interface\\AddOns\\PayDirt\\Textures\\"
local ICON = { herb = 0, ore = 1, skin = 2, mob = 3 }
local active -- { spot, map, title, lists = { { {x, y}, ... }, ... }, dots, world }
local dirty = true

local function hidden(v) return issecretvalue and issecretvalue(v) end
local function unflat(flat)
  local out = {}
  for i = 1, #flat, 2 do out[#out + 1] = { flat[i], flat[i + 1] } end
  return out
end

-- World positions: north and west, in yards.
function ns.World(map, x, y)
  local continent, pos = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(x / 100, y / 100))
  if not continent or not pos then return end
  local north, west = pos:GetXY()
  return continent, north, west
end
function ns.Standing()
  local north, west, _, continent = UnitPosition("player")
  if hidden(north) or hidden(west) or not north or not west then return end
  return continent, north, west
end
local standing = ns.Standing
function ns.PlayerOn(map)
  local pos = map and C_Map.GetPlayerMapPosition(map, "player")
  if not pos then return end
  local x, y = pos:GetXY()
  if hidden(x) or hidden(y) or not x or x <= 0 or y <= 0 then return end
  return x * 100, y * 100
end

-- Which trails there are for a spot: ours, the one you walked, and the best from other miners.
-- The one that earns the most comes first, so a trail from an update never pushes away a
-- better one that you or another miner walked.
function ns.TrailsFor(spot)
  local out = {}
  if spot.found then
    if spot.path then out[1] = { title = spot.mine and "the trail you found" or "a trail another miner found", lists = { unflat(spot.path) } } end
    return out
  end
  if ns.trails[spot.id] then
    local lists = {}
    for i, flat in ipairs(ns.trails[spot.id]) do lists[i] = unflat(flat) end
    out[1] = { title = "Dusty's trail", lists = lists, silver = ns.Pay(spot) * (spot.timed and 50 or 100) }
  end
  local own, other = PayDirtDB.paths[spot.id], PayDirtDB.shared[spot.id]
  if own then out[#out + 1] = { title = "your own trail, " .. ns.Coins(own.silver * 100) .. " an hour", lists = { unflat(own) }, silver = own.silver } end
  if other then out[#out + 1] = { title = "another miner's trail, " .. ns.Coins(other.silver * 100) .. " an hour", lists = { unflat(other) }, silver = other.silver } end
  for i, t in ipairs(out) do t.turn = i end
  table.sort(out, function(a, b) if a.silver ~= b.silver then return a.silver > b.silver end return a.turn < b.turn end)
  return out
end

function ns.HasTrail(spot) return (spot.path or ns.trails[spot.id] or PayDirtDB.paths[spot.id] or PayDirtDB.shared[spot.id]) and true or false end

local function dotsFor(spot, map)
  if spot.kind ~= "ore" and spot.kind ~= "herb" then return {} end
  local out, seen, ids = {}, {}, ns.nodeIds[spot.id]
  local function add(x, y)
    local cell = math.floor(x * 2) * 1000 + math.floor(y * 2)
    if not seen[cell] then seen[cell] = true out[#out + 1] = { x, y } end
  end
  if ids and type(ObjectDB) == "table" and ObjectDB.Get then
    for _, id in ipairs(ids) do
      local ok, spawns = pcall(ObjectDB.Get, id, "spawns")
      for _, p in ipairs(ok and type(spawns) == "table" and spawns[ids.area] or {}) do add(p[1], p[2]) end
    end
  end
  if #out == 0 and ns.veins[spot.id] then for _, p in ipairs(unflat(ns.veins[spot.id])) do add(p[1], p[2]) end end
  local finds = PayDirtDB.finds[spot.kind] and PayDirtDB.finds[spot.kind][map]
  for _, v in pairs(finds or {}) do add(math.floor(v / 10000) / 10, v % 10000 / 10) end
  return out
end

function ns.ActiveTrail() return active and active.spot.id, active and active.last end
function ns.HideTrail()
  if active then ns.Guide() end
  active, dirty = nil, true
  if ns.minimapTrail then ns.minimapTrail() end
end

-- Each press shows the next trail for the spot; after the last one it is put away.
function ns.ShowTrail(spot, keep)
  local list = ns.TrailsFor(spot)
  if #list == 0 then return false end
  local turn = active and active.spot == spot and not keep and active.turn + 1 or 1
  if turn > #list then ns.HideTrail() ns.Refresh() return true end
  local map = ns.MapID(spot.zone)
  if not map then ns.Print("Couldn't find the map for " .. spot.zone .. ".") return true end
  active = { spot = spot, map = map, turn = turn, last = turn == #list, lists = list[turn].lists, dots = dotsFor(spot, map), world = {} }
  for i, points in ipairs(active.lists) do
    active.world[i] = {}
    for j, p in ipairs(points) do
      local continent, north, west = ns.World(map, p[1], p[2])
      active.continent = continent or active.continent
      active.world[i][j] = north and { north, west } or nil
    end
  end
  dirty = true
  ns.Guide(spot, active.continent, active.world[1])
  if ns.ActiveSpots() then ns.HideSpots() end -- one thing on the map at a time
  ns.Say("trail", nil, "map")
  ns.Print(("%s, %s: showing %s."):format(spot.name, spot.zone, list[turn].title))
  if not InCombatLockdown() then C_Map.OpenWorldMap(map) end
  ns.Refresh()
  return true
end

-- The way there, over learned ground ---------------------------------------
local CELL = 40
local DIRS = { { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 }, { -1, -1 }, { 0, -1 }, { 1, -1 } }
local function lands(continent)
  local lo = type(LongOverdueDB) == "table" and type(LongOverdueDB.trails) == "table" and LongOverdueDB.trails[continent]
  local pr = type(PackRatDB) == "table" and type(PackRatDB.trails) == "table" and PackRatDB.trails[continent]
  return type(lo) == "table" and lo or {}, type(pr) == "table" and pr or {}
end
local function split(key) local x = math.floor(key / 100000 + .5) return x, key - x * 100000 end
local function rat(x, y) return (x + 1000) * 2000 + y + 1000 end
local function nearest(lo, pr, north, west)
  local x, y, best, near = math.floor(north / CELL), math.floor(west / CELL), nil, nil
  for dx = -4, 4 do
    for dy = -4, 4 do
      local far = dx * dx + dy * dy
      if (not near or far < near) and (lo[(x + dx) * 100000 + y + dy] or pr[rat(x + dx, y + dy)]) then
        best, near = (x + dx) * 100000 + y + dy, far
      end
    end
  end
  return best
end
local function search(lo, pr, start, goal)
  local gx, gy = split(goal)
  local heap, cost, from, done, looked = { { start, 0 } }, { [start] = 0 }, {}, {}, 0
  while heap[1] and looked < 15000 do
    local top, tail = heap[1], table.remove(heap)
    if #heap > 0 then -- sift the last one down
      local i, n = 1, #heap
      while i * 2 <= n do
        local c = i * 2
        if c < n and heap[c + 1][2] < heap[c][2] then c = c + 1 end
        if tail[2] <= heap[c][2] then break end
        heap[i], i = heap[c], c
      end
      heap[i] = tail
    end
    local at = top[1]
    if at == goal then
      local path = {}
      while at do table.insert(path, 1, at) at = from[at] end
      return path
    end
    if not done[at] then
      done[at], looked = true, looked + 1
      local x, y = split(at)
      local function step(to)
        local tx, ty = split(to)
        local total = cost[at] + math.sqrt((tx - x) ^ 2 + (ty - y) ^ 2)
        if not cost[to] or total < cost[to] then
          cost[to], from[to] = total, at
          local value, i = total + math.sqrt((tx - gx) ^ 2 + (ty - gy) ^ 2), #heap + 1
          while i > 1 and heap[math.floor(i / 2)][2] > value do heap[i], i = heap[math.floor(i / 2)], math.floor(i / 2) end
          heap[i] = { to, value }
        end
      end
      if type(lo[at]) == "table" then for to in pairs(lo[at]) do step(to) end end
      local mask = pr[rat(x, y)]
      if type(mask) == "number" then
        for i, d in ipairs(DIRS) do
          if math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then step((x + d[1]) * 100000 + y + d[2]) end
        end
      end
    end
  end
end

local way, wayKey, wayAt = nil, nil, -100
-- Points { north, west } from you to the closest part of the trail, and whether the way is known.
function ns.WayThere()
  if not active then return end
  local continent, north, west = standing()
  if not continent or continent ~= active.continent then return end
  local best, near
  for _, list in ipairs(active.world) do
    for _, p in pairs(list) do
      local far = (p[1] - north) ^ 2 + (p[2] - west) ^ 2
      if not near or far < near then best, near = p, far end
    end
  end
  if not best or near < 100 ^ 2 then return end
  local key = table.concat({ math.floor(north / CELL), math.floor(west / CELL), math.floor(best[1]), math.floor(best[2]) }, ":")
  if key ~= wayKey and GetTime() - wayAt > 3 then
    way, wayKey, wayAt = nil, key, GetTime()
    local lo, pr = lands(continent)
    local start, goal = nearest(lo, pr, north, west), nearest(lo, pr, best[1], best[2])
    local path = start and goal and start ~= goal and search(lo, pr, start, goal)
    if path then
      way = {}
      for i, k in ipairs(path) do
        local x, y = split(k)
        way[i] = { (x + .5) * CELL, (y + .5) * CELL }
      end
      way[#way + 1] = best
    end
  end
  if way then
    local out = { { north, west } }
    for _, p in ipairs(way) do out[#out + 1] = p end
    return out, true
  end
  return { { north, west }, best }, false
end

-- World map -----------------------------------------------------------------
local layer, lines, rims, pics = nil, {}, {}, {}
local usedLines, usedPics = 0, 0
local shownMap, shownScale
local function stitched()
  return OpenMapAPI and OpenMapAPI.CanvasFromWorldPos and OpenMapAPI.IsStitched and OpenMapAPI.IsStitched() or false
end
local function onMap(shown, continent, north, west)
  if stitched() then return OpenMapAPI.CanvasFromWorldPos(continent, north, west) end
  local found, pos = C_Map.GetMapPosFromWorldPos(continent, CreateVector2D(north, west), shown)
  if found == shown and pos then return pos:GetXY() end
end
local function spotOn(shown, x, y)
  if shown == active.map and not stitched() then return x / 100, y / 100 end
  local continent, north, west = ns.World(active.map, x, y)
  if continent then return onMap(shown, continent, north, west) end
end
local function inside(x, y) return x and y and (stitched() or x >= 0 and x <= 1 and y >= 0 and y <= 1) end

local function line(canvas, scale, x1, y1, x2, y2, r, g, b)
  usedLines = usedLines + 1
  local top, rim = lines[usedLines], rims[usedLines]
  if not top then
    rim, top = layer:CreateLine(nil, "BORDER"), layer:CreateLine(nil, "ARTWORK")
    lines[usedLines], rims[usedLines] = top, rim
  end
  rim:SetColorTexture(.12, .05, .02, .95)
  top:SetColorTexture(r, g, b)
  for part, thick in pairs({ [top] = 4, [rim] = 7 }) do
    part:SetThickness(thick / scale)
    part:SetStartPoint("TOPLEFT", canvas, x1, -y1)
    part:SetEndPoint("TOPLEFT", canvas, x2, -y2)
    part:Show()
  end
end
local function pic(canvas, scale, file, size, x, y, level)
  usedPics = usedPics + 1
  local t = pics[usedPics]
  if not t then t = layer:CreateTexture(nil, "OVERLAY") pics[usedPics] = t end
  t:SetDrawLayer("OVERLAY", level or 0)
  t:SetTexture(TEX .. file)
  t:SetTexCoord(0, 1, 0, 1)
  t:SetVertexColor(1, 1, 1)
  t:SetRotation(0)
  t:SetSize(size / scale, size / scale)
  t:ClearAllPoints()
  t:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
  t:Show()
  return t
end

local function draw()
  usedLines, usedPics = 0, 0
  local map, scale, canvas = WorldMapFrame:GetMapID(), WorldMapFrame:GetCanvasScale(), WorldMapFrame:GetCanvas()
  if active and map and scale and scale > 0 then
    local art = stitched() and OpenMapAPI.ArtTopLevel and OpenMapAPI.ArtTopLevel() or 0
    layer:SetFrameLevel(math.max(8001, art + 4))
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    for _, p in ipairs(active.dots) do
      local x, y = spotOn(map, p[1], p[2])
      if inside(x, y) then
        local c = ICON[active.spot.kind]
        pic(canvas, scale, "Icons", 15, x * w, y * h, 1):SetTexCoord(c / 4, (c + 1) / 4, 0, .5)
      end
    end
    -- the way there: teal footprints; further apart when it is only the direction
    local steps, known = ns.WayThere()
    if steps then
      local carry, gap = 0, (known and 11 or 20) / scale
      for i = 1, #steps - 1 do
        local x1, y1 = onMap(map, active.continent, steps[i][1], steps[i][2])
        local x2, y2 = onMap(map, active.continent, steps[i + 1][1], steps[i + 1][2])
        if inside(x1, y1) and inside(x2, y2) then
          local dx, dy = (x2 - x1) * w, (y2 - y1) * h
          local long = math.sqrt(dx * dx + dy * dy)
          while carry < long and usedPics < 900 do
            pic(canvas, scale, "Dot", 8, x1 * w + dx * carry / long, y1 * h + dy * carry / long, 2):SetVertexColor(.3, .95, .8)
            carry = carry + gap
          end
          carry = carry - long
        end
      end
    end
    for n, points in ipairs(active.lists) do
      local r, g, b = 1, .35, .15
      if n > 1 then r, g, b = 1, .8, .25 end
      local carry, gap = 30 / scale, 70 / scale
      for i = 1, #points - 1 do
        local x1, y1 = spotOn(map, points[i][1], points[i][2])
        local x2, y2 = spotOn(map, points[i + 1][1], points[i + 1][2])
        if inside(x1, y1) and inside(x2, y2) then
          x1, y1, x2, y2 = x1 * w, y1 * h, x2 * w, y2 * h
          line(canvas, scale, x1, y1, x2, y2, r, g, b)
          local dx, dy = x2 - x1, y2 - y1
          local long = math.sqrt(dx * dx + dy * dy)
          while carry < long do -- arrows along the way
            pic(canvas, scale, "Arrow", 18, x1 + dx * carry / long, y1 + dy * carry / long, 3):SetRotation(math.atan2(-dy, dx))
            carry = carry + gap
          end
          carry = carry - long
        end
      end
    end
    local first = active.lists[1][1]
    local x, y = spotOn(map, first[1], first[2])
    if inside(x, y) then pic(canvas, scale, "Dusty", 46, x * w, y * h - 16 / scale, 5):SetTexCoord(.75, 1, 0, .5) end
  end
  for i = usedLines + 1, #lines do lines[i]:Hide() rims[i]:Hide() end
  for i = usedPics + 1, #pics do pics[i]:Hide() end
end

-- The note on the map that says what each colour means. Drag it anywhere.
local key
local function buildKey()
  key = CreateFrame("Frame", "PayDirtMapKey", WorldMapFrame, "BackdropTemplate")
  key:SetSize(236, 124)
  key:SetFrameStrata("HIGH")
  key:SetFrameLevel(9500)
  key:SetClampedToScreen(true)
  key:SetMovable(true)
  key:EnableMouse(true)
  key:RegisterForDrag("LeftButton")
  key:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  key:SetBackdropColor(.1, .06, .05, .94)
  key:SetBackdropBorderColor(1, .8, .36)
  local at = PayDirtDB.key
  key:SetPoint("TOPLEFT", WorldMapFrame.ScrollContainer or WorldMapFrame, "TOPLEFT", at and at[1] or 56, at and at[2] or -14)
  key:SetScript("OnDragStart", key.StartMoving)
  key:SetScript("OnDragStop", function()
    key:StopMovingOrSizing()
    local home = WorldMapFrame.ScrollContainer or WorldMapFrame
    PayDirtDB.key = { key:GetLeft() - home:GetLeft(), key:GetTop() - home:GetTop() }
    key:ClearAllPoints()
    key:SetPoint("TOPLEFT", home, "TOPLEFT", PayDirtDB.key[1], PayDirtDB.key[2])
  end)
  key.title = ns.Text(key, 17, ns.GOLD, 12, -8, "", true)
  key.title:SetWidth(212)
  key.title:SetWordWrap(false)
  key.rows = {}
  for i = 1, 4 do
    local mark = key:CreateTexture(nil, "ARTWORK")
    key.rows[i] = { mark = mark, text = ns.Text(key, 14, ns.CREAM, 48, 0) }
  end
end
local function showKey()
  if not active then if key then key:Hide() end return end
  if not key then buildKey() end
  key.title:SetText(active.spot.name)
  local notes = { { "Main trail: follow the arrows", 1, .35, .15 } }
  if #active.lists > 1 then notes[2] = { "Extra loop: optional, more " .. (active.spot.kind == "herb" and "herbs" or "veins"), 1, .8, .25 } end
  notes[#notes + 1] = { "The way from you to the trail", dot = true }
  if #active.dots > 0 then notes[#notes + 1] = { active.spot.kind == "herb" and "Where herbs can grow" or "Where veins can appear", icon = ICON[active.spot.kind] } end
  for i, row in ipairs(key.rows) do
    local n, y = notes[i], -34 - (i - 1) * 21
    row.mark:SetShown(n ~= nil)
    row.text:SetShown(n ~= nil)
    if n then
      row.text:SetText(n[1])
      row.text:SetPoint("TOPLEFT", 48, y)
      row.mark:ClearAllPoints()
      row.mark:SetPoint("CENTER", key, "TOPLEFT", 28, y - 8)
      row.mark:SetTexCoord(0, 1, 0, 1)
      row.mark:SetVertexColor(1, 1, 1)
      if n.dot then
        row.mark:SetTexture(TEX .. "Dot")
        row.mark:SetVertexColor(.3, .95, .8)
        row.mark:SetSize(11, 11)
      elseif n.icon then
        row.mark:SetTexture(TEX .. "Icons")
        row.mark:SetTexCoord(n.icon / 4, (n.icon + 1) / 4, 0, .5)
        row.mark:SetSize(18, 18)
      else
        row.mark:SetColorTexture(n[2], n[3], n[4])
        row.mark:SetSize(26, 5)
      end
    end
  end
  key:SetHeight(42 + #notes * 21)
  key:Show()
end

function ns.AttachMap()
  if layer or not WorldMapFrame or not WorldMapFrame.GetCanvas then return end
  local canvas = WorldMapFrame:GetCanvas()
  -- A plain frame of our own over the map, so it can't get in the way of the game's map in a fight.
  layer = CreateFrame("Frame", nil, canvas)
  layer:SetAllPoints(canvas)
  local since = 0
  layer:SetScript("OnUpdate", function(_, elapsed)
    since = since + elapsed
    local map, scale = WorldMapFrame:GetMapID(), WorldMapFrame:GetCanvasScale()
    if dirty or map ~= shownMap or scale ~= shownScale or active and since > 1 then
      if dirty then showKey() end
      shownMap, shownScale, dirty, since = map, scale, false, 0
      draw()
    end
  end)
  if hooksecurefunc and WorldMapFrame.OnCanvasScaleChanged then
    hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function() if active and layer:IsVisible() then draw() end end)
  end
end

-- Minimap -------------------------------------------------------------------
local mini, miniLines = nil, {}
-- The part of a line inside the circle, as two fractions of it.
local function clip(x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  local a, b, c = dx * dx + dy * dy, 2 * (x1 * dx + y1 * dy), x1 * x1 + y1 * y1 - .9
  local root = b * b - 4 * a * c
  if a == 0 or root <= 0 then return end
  root = math.sqrt(root)
  local from, to = math.max(0, (-b - root) / (2 * a)), math.min(1, (-b + root) / (2 * a))
  if from < to then return from, to end
end
-- Ear Licker draws its own path here, to a customer or helper. One path at a time.
local function theirPath()
  local theirs = type(EarLickerAPI) == "table" and EarLickerAPI.Guiding
  if type(theirs) ~= "function" then return false end
  local ok, guiding = pcall(theirs)
  return ok and guiding and true or false
end
function ns.minimapTrail()
  local used = 0
  local continent, pn, pw = standing()
  local radius = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
  local facing = GetCVarBool("rotateMinimap") and GetPlayerFacing() or nil
  if active and continent == active.continent and radius and radius > 0 and not hidden(facing) and not theirPath() then
    local cos, sin = facing and math.cos(facing) or 1, facing and math.sin(facing) or 0
    local function at(p)
      local up, right = (p[1] - pn) / radius, (pw - p[2]) / radius
      return right * cos + up * sin, up * cos - right * sin
    end
    local half = Minimap:GetWidth() / 2
    for n, list in ipairs(active.world) do
      for i = 1, #list - 1 do
        local x1, y1 = at(list[i])
        local x2, y2 = at(list[i + 1])
        local from, to = clip(x1, y1, x2, y2)
        if from then
          used = used + 1
          local l = miniLines[used]
          if not l then l = mini:CreateLine(nil, "ARTWORK") l:SetThickness(3) miniLines[used] = l end
          l:SetColorTexture(1, n > 1 and .8 or .35, n > 1 and .25 or .15, .9)
          l:SetStartPoint("CENTER", Minimap, (x1 + (x2 - x1) * from) * half, (y1 + (y2 - y1) * from) * half)
          l:SetEndPoint("CENTER", Minimap, (x1 + (x2 - x1) * to) * half, (y1 + (y2 - y1) * to) * half)
          l:Show()
        end
      end
    end
  end
  for i = used + 1, #miniLines do miniLines[i]:Hide() end
end
function ns.AttachMinimap()
  mini = CreateFrame("Frame", nil, Minimap)
  mini:SetAllPoints(Minimap)
  mini:SetFrameLevel(Minimap:GetFrameLevel() + 2)
  local wait = 0
  mini:SetScript("OnUpdate", function(_, elapsed)
    wait = wait - elapsed
    if wait > 0 or not active then return end
    wait = .05
    ns.minimapTrail()
  end)
end
