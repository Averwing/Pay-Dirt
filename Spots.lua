-- Where a material can be farmed: every place an ore vein, herb or creature that gives it
-- can appear, from QuestieDB, drawn on the world map and the minimap. The zone with the
-- most places comes first. Pack Rat's What to buy tab opens it too, through PayDirtAPI.
-- Leather, cloth and fish have no fixed places: for those it names the zones where Pack Rat
-- counted the most finds, if you have Pack Rat. That is only read, never changed.
--   /paydirt spots <item link, number or name>   shows one
--   /paydirt spots                                puts it away
local _, ns = ...
local TEX = "Interface\\AddOns\\PayDirt\\Textures\\"
local ICON = { herb = 0, ore = 1, skin = 2, mob = 3 }
local MOST_DOTS, NEAR = 1500, 60 -- dots on the world map; on the minimap
-- Chests, crates and the like also give materials now and then: they are not a farm.
local NOT_A_NODE = { "chest", "crate", "strongbox", "coffer", "treasure", "box", "cache", "grave", "supply", "barrel", "sack", "footlocker", "trunk" }
local ORE_WORDS = { "vein", "deposit", "chunk" }
-- Herbs and ores: the item, then the game objects that give it (from QuestieDB).
-- Bars and stones are farmed as the ore or stone they are made from.
local NODES = {
  [765] = { "herb", 1617,3725,657380,657457 },
  [774] = { "ore", 1731,2055,3763,103713,181248 },
  [785] = { "herb", 1620,3727,657384,657459 },
  [818] = { "ore", 1731,2055,3763,103713,181248 },
  [1206] = { "ore", 1732,2054,3764,103711,181249 },
  [1210] = { "ore", 1732,2054,3764,103711,181249 },
  [1529] = { "ore", 1735,73939 },
  [1705] = { "ore", 1732,2054,3764,103711,181249 },
  [2447] = { "herb", 1618,3724,657382,657456 },
  [2449] = { "herb", 1619,3726,657383,657458 },
  [2450] = { "herb", 1621,3729,657385,657460 },
  [2452] = { "herb", 1620,3727,657384,657459,1621,3729,657385,657460 },
  [2453] = { "herb", 1622,3730,657386,657461 },
  [2770] = { "ore", 1731,2055,3763,103713,181248 },
  [2771] = { "ore", 1732,2054,3764,103711,181249 },
  [2772] = { "ore", 1735,73939 },
  [2775] = { "ore", 1733,105569,73940 },
  [2776] = { "ore", 1734,150080,181109,73941 },
  [2835] = { "ore", 1731,2055,3763,103713,181248 },
  [2836] = { "ore", 1732,2054,3764,103711,181249 },
  [2838] = { "ore", 1735,73939 },
  [2840] = { "ore", 1731,2055,3763,103713,181248 },
  [2841] = { "ore", 1732,2054,3764,103711,181249 }, -- Bronze Bar: tin is the rarer half
  [2842] = { "ore", 1733,105569,73940 },
  [3355] = { "herb", 1623,657387 },
  [3356] = { "herb", 1624,657388 },
  [3357] = { "herb", 2041,657390 },
  [3358] = { "herb", 2043,657392 },
  [3369] = { "herb", 1628,657389 },
  [3470] = { "ore", 1731,2055,3763,103713,181248 },
  [3478] = { "ore", 1732,2054,3764,103711,181249 },
  [3486] = { "ore", 1735,73939 },
  [3575] = { "ore", 1735,73939 },
  [3576] = { "ore", 1732,2054,3764,103711,181249 },
  [3577] = { "ore", 1734,150080,181109,73941 },
  [3818] = { "herb", 2042,657391 },
  [3819] = { "herb", 2044,657393 },
  [3820] = { "herb", 2045,618987,657394 },
  [3821] = { "herb", 2046,657397 },
  [3858] = { "ore", 2040,150079,176645,123310 },
  [3859] = { "ore", 1735,73939 },
  [3860] = { "ore", 2040,150079,176645,123310 },
  [3864] = { "ore", 1735,73939 },
  [4625] = { "herb", 2866,657395 },
  [6037] = { "ore", 2047,150081,181108,123309 },
  [7909] = { "ore", 2040,150079,176645,123310 },
  [7910] = { "ore", 2040,150079,176645,123310 },
  [7911] = { "ore", 2047,150081,181108,123309 },
  [7912] = { "ore", 2040,150079,176645,123310 },
  [7966] = { "ore", 2040,150079,176645,123310 },
  [8153] = { "herb", 142140,180165,657396 },
  [8831] = { "herb", 142140,180165,657396 },
  [8836] = { "herb", 142141,176642,657398,657468 },
  [8838] = { "herb", 142142,176636,180164,657399,657462 },
  [8839] = { "herb", 142143,183046,657400 },
  [8845] = { "herb", 142144,657401 },
  [8846] = { "herb", 142145,176637,657402,657463 },
  [10620] = { "ore", 324,150082,176643,175404,177388 },
  [11370] = { "ore", 165658 },
  [11371] = { "ore", 165658 },
  [12359] = { "ore", 324,150082,176643,175404,177388 },
  [12361] = { "ore", 175404,177388 },
  [12363] = { "ore", 175404,177388 },
  [12364] = { "ore", 175404,177388 },
  [12365] = { "ore", 324,150082,176643,175404,177388 },
  [12404] = { "ore", 324,150082,176643,175404,177388 },
  [12644] = { "ore", 324,150082,176643,175404,177388 },
  [12655] = { "ore", 324,150082,176643,175404,177388 },
  [12799] = { "ore", 175404,177388 },
  [12800] = { "ore", 175404,177388 },
  [13463] = { "herb", 176584,176639,180168,657404,657465 },
  [13464] = { "herb", 176583,176638,180167,657403,657464 },
  [13465] = { "herb", 176586,176640,180166,657405,657466 },
  [13466] = { "herb", 176587,176641,657408,657467 },
  [13467] = { "herb", 176588,619105,657406 },
  [13468] = { "herb", 176589,657409 },
  [248821] = { "herb", 566786,657410 },
  [248823] = { "herb", 566788,657411 },
}

local shown -- { id, name, kind, zones = { { area, name, map, n, points } }, world = { { continent, north, west } } }
            -- kind "found": zones only, with Pack Rat's finds as n
local dirty = true

local function hidden(v) return issecretvalue and issecretvalue(v) end
local function questie()
  local lib = GetLibQuestieDB and GetLibQuestieDB(6, "PayDirt")
  return lib or rawget(_G, "LibQuestieDB")
end

-- QuestieDB numbers zones its own way. It keeps a list of which map each one is, so the names
-- don't have to match; the name is only tried when that list has nothing.
local areaMaps
local function mapFor(area, name, db)
  if not areaMaps then
    areaMaps = {}
    local ok, zone = pcall(function() return db.Support.Get("ZoneDB").private end)
    for _, field in ipairs({ "areaIdToUiMapIdOverride", "areaIdToUiMapId" }) do
      local list = ok and type(zone) == "table" and zone[field]
      if type(list) == "string" then
        local read = loadstring(list)
        local fine, value = pcall(read or error)
        list = fine and value
      end
      for id, map in pairs(type(list) == "table" and list or {}) do
        -- The first list also has stand-ins for dungeons, which aren't maps of this game.
        if field == "areaIdToUiMapId" or map == 1414 or map == 1415 then areaMaps[id] = map end
      end
    end
  end
  local map = areaMaps[area]
  if map and C_Map.GetMapInfo(map) then return map end
  return name and ns.MapID(name)
end

local function has(name, words)
  name = name:lower()
  for _, word in ipairs(words) do if name:find(word, 1, true) then return true end end
  return false
end

-- The places, zone by zone, best first. db is QuestieDB's library; areaName turns its zone
-- numbers into names (the game's C_Map.GetAreaInfo).
function ns.SpotsFor(id, db, areaName)
  if not (db and db.Item and id) then return nil end
  local zones, order, kind = {}, {}, nil
  local function add(area, spots)
    local z = zones[area]
    if not z then
      local name = areaName(area)
      if not name or name == "" then name = "zone " .. area end
      z = { area = area, name = name, n = 0, points = {}, seen = {} }
      zones[area] = z
      order[#order + 1] = z
    end
    for _, p in ipairs(spots) do
      local x, y = tonumber(p[1]), tonumber(p[2])
      if x and y and x >= 0 and x <= 100 and y >= 0 and y <= 100 then
        -- Spots right beside each other count once.
        local cell = math.floor(x / 2) * 100 + math.floor(y / 2)
        if not z.seen[cell] then z.seen[cell], z.n = true, z.n + 1 end
        z.points[#z.points + 1] = { x, y }
      end
    end
  end
  local node = NODES[id]
  if node and db.Object and db.Object.spawns then
    kind = node[1]
    for i = 2, #node do
      for area, spots in pairs(db.Object.spawns(node[i]) or {}) do add(area, spots) end
    end
  end
  -- Other ores the database knows: veins only, never chests.
  if #order == 0 then
    for _, object in ipairs(db.Item.objectDrops and db.Item.objectDrops(id) or {}) do
      local name = db.Object.name(object)
      if name and not has(name, NOT_A_NODE) and has(name, ORE_WORDS) then
        kind = "ore"
        for area, spots in pairs(db.Object.spawns(object) or {}) do add(area, spots) end
      end
    end
  end
  if #order == 0 then
    for _, npc in ipairs(db.Item.npcDrops and db.Item.npcDrops(id) or {}) do
      for area, spots in pairs(db.Npc.spawns and db.Npc.spawns(npc) or {}) do add(area, spots) end
    end
    kind = #order > 0 and "mob" or nil
  end
  if #order == 0 then return nil end
  table.sort(order, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.area < b.area end)
  for _, z in ipairs(order) do z.seen = nil end
  return order, kind
end

-- Pack Rat's count of where an item was found: zones, best first, and all finds together.
local function grounds(id)
  local all = type(PackRatDB) == "table" and type(PackRatDB.grounds) == "table" and PackRatDB.grounds
  local zones, finds = {}, 0
  for map, n in pairs(all and type(all[id]) == "table" and all[id] or {}) do
    local info = type(map) == "number" and type(n) == "number" and n > 0 and C_Map.GetMapInfo(map)
    if info and info.name then
      zones[#zones + 1] = { map = map, name = info.name, n = n, points = {} }
      finds = finds + n
    end
  end
  table.sort(zones, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
  return zones[1] and zones, finds
end

local function nameOf(id, db)
  return C_Item.GetItemInfo(id) or db and db.Item and db.Item.name and db.Item.name(id)
end

-- A typed name, in any case. The game only knows the names of items you have seen, so the
-- materials we know and then all of QuestieDB's items are looked through as well.
local function byName(text, db)
  text = text:lower():gsub("^[%s%[\"]+", ""):gsub("[%s%]\"]+$", "")
  if text == "" then return end
  local part, short
  local function try(id)
    local name = type(id) == "number" and nameOf(id, db)
    name = name and name:lower()
    if name == text then return true end
    if name and #text >= 3 and name:find(text, 1, true)
      and (not short or #name < #short or #name == #short and id < part) then part, short = id, name end
  end
  for id in pairs(NODES) do if try(id) then return id end end
  local found = type(PackRatDB) == "table" and type(PackRatDB.grounds) == "table" and PackRatDB.grounds
  for id in pairs(found or {}) do if try(id) then return id end end
  local id = C_Item.GetItemInfoInstant and C_Item.GetItemInfoInstant(text)
  if id then return id end
  -- Thousands of names: a moment's work, so never in a fight.
  if db and db.Item and db.Item.GetAllIds and not InCombatLockdown() then
    local first
    for _, item in ipairs(db.Item.GetAllIds() or {}) do
      local name = db.Item.name(item)
      if name and name:lower() == text then
        first = first or item
        -- Some names are on more than one item: take the one that drops somewhere.
        local drops = db.Item.npcDrops and db.Item.npcDrops(item)
        if drops and drops[1] then return item end
      end
    end
    if first then return first end
  end
  return part
end

function ns.HideSpots()
  shown, dirty = nil, true
  if ns.minimapSpots then ns.minimapSpots() end
end
function ns.ActiveSpots() return shown and shown.id end

-- The best zones in words: "Durotar (62 places), then Mulgore, Westfall".
local function bestOf(zones, what)
  local others = {}
  for i = 2, math.min(3, #zones) do others[#others + 1] = zones[i].name end
  return ("%s (%d %s%s)%s"):format(zones[1].name, zones[1].n, what, zones[1].n == 1 and "" or "s",
    #others > 0 and ", then " .. table.concat(others, ", ") or "")
end

-- Shows the places for an item: its link, number or name. Returns true when there were any.
function ns.ShowSpots(item)
  local text = tostring(item or "")
  local db = questie()
  local id = tonumber(text:match("item:(%d+)")) or tonumber(text:match("^%s*(%d+)%s*$"))
  if not id and not text:match("%S") then ns.Print("Which item? Type /paydirt spots and its name, or shift-click it.") return false end
  id = id or byName(text, db)
  if not id then
    ns.Print(not db and "Finding an item by name needs QuestieDB (it comes with Questie)."
      or InCombatLockdown() and ('Can\'t look up "%s" in a fight. Try again after it, or shift-click the item.'):format(text)
      or ('No item called "%s" that Pay Dirt knows. Check the spelling, or shift-click the item.'):format(text))
    return false
  end
  local name = nameOf(id, db) or ("item " .. id)

  local all, kind = ns.SpotsFor(id, db, function(area) return C_Map.GetAreaInfo and C_Map.GetAreaInfo(area) end)
  -- Zones to draw; dungeons, which have no positions; and any we couldn't match to a map.
  local zones, dungeons, lost = {}, {}, {}
  for _, z in ipairs(all or {}) do
    z.map = z.n > 0 and mapFor(z.area, z.name, db) or nil
    if z.map and z.name:match("^zone %d+$") then z.name = C_Map.GetMapInfo(z.map).name or z.name end
    if z.n > 0 or not z.name:match("^zone %d+$") then
      table.insert(z.n == 0 and dungeons or z.map and zones or lost, z)
    end
  end
  local function names(list)
    local out = {}
    for i = 1, math.min(4, #list) do out[i] = list[i].name end
    return table.concat(out, ", ") .. (#list > 4 and (" and %d more"):format(#list - 4) or "")
  end
  if #lost > 0 then ns.Print(("%s: couldn't find the map for %s, so those places aren't drawn."):format(name, names(lost))) end

  if #zones == 0 then
    local found, finds = grounds(id)
    if found then
      zones, kind = found, "found"
      ns.Print(("%s: best in %s. Pack Rat counted %d in all; exact places aren't known."):format(name, bestOf(found, "find"), finds))
    elseif #dungeons > 0 then
      ns.Print(("%s: only inside dungeons that Pay Dirt knows of: %s."):format(name, names(dungeons)))
      return false
    elseif #lost > 0 then return false
    elseif not db then ns.Print("Showing farm spots needs QuestieDB (it comes with Questie).") return false
    else
      ns.Print(("Pay Dirt doesn't know where %s comes from.%s"):format(name,
        type(PackRatDB) == "table" and " For leather, cloth and fish, Pack Rat learns the zones as you loot them." or ""))
      return false
    end
  else
    ns.Print(("%s: best in %s.%s /paydirt spots puts it away."):format(name, bestOf(zones, "place"),
      #dungeons > 0 and " Also inside " .. names(dungeons) .. "." or ""))
  end

  local price, age = ns.AuctionPrice(id)
  if price then
    ns.Print(("%s sells for about %s each at the auction house%s."):format(name, ns.Coins(price),
      age and age > 1 and (", going by a price from %d days ago"):format(age) or ""))
  end

  shown = { id = id, name = name, kind = kind, zones = zones, world = {} }
  for _, z in ipairs(zones) do
    for _, p in ipairs(z.points) do
      local continent, north, west = ns.World(z.map, p[1], p[2])
      if continent then shown.world[#shown.world + 1] = { continent, north, west } end
    end
  end
  dirty = true
  -- One thing on the map at a time.
  if ns.ActiveTrail() then ns.HideTrail() ns.Refresh() end
  ns.Say("pin", nil, "map")
  if not InCombatLockdown() then C_Map.OpenWorldMap(zones[1].map) end
  return true
end

-- For other add-ons (Pack Rat).
PayDirtAPI = PayDirtAPI or {}
PayDirtAPI.ShowSpots = function(id) return ns.ShowSpots(id) end
PayDirtAPI.HideSpots = function() ns.HideSpots() end

-- World map ------------------------------------------------------------------
local layer, pics, used = nil, {}, 0
local shownMap, shownScale, shownArt
-- OpenMap's stitched map shows every zone at once and has its own way to place things, the
-- same as in Trail.lua. This is how high its art reaches, or nil without it.
local function stitched()
  return OpenMapAPI and OpenMapAPI.CanvasFromWorldPos and OpenMapAPI.IsStitched and OpenMapAPI.IsStitched()
    and (OpenMapAPI.ArtTopLevel and OpenMapAPI.ArtTopLevel() or 0) or nil
end
local function pic(canvas, scale, x, y)
  used = used + 1
  local t = pics[used]
  if not t then t = layer:CreateTexture(nil, "OVERLAY") t:SetTexture(TEX .. "Icons") pics[used] = t end
  local c = ICON[shown.kind] or 3
  t:SetTexCoord(c / 4, (c + 1) / 4, 0, .5)
  t:SetSize(13 / scale, 13 / scale)
  t:ClearAllPoints()
  t:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
  t:Show()
end

local function draw()
  used = 0
  local map, scale, canvas = WorldMapFrame:GetMapID(), WorldMapFrame:GetCanvasScale(), WorldMapFrame:GetCanvas()
  if shown and map and scale and scale > 0 then
    local art = stitched()
    layer:SetFrameLevel(math.max(8000, (art or 0) + 3))
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    local direct = false
    for _, z in ipairs(art and {} or shown.zones) do
      if z.map == map then
        direct = true
        for _, p in ipairs(z.points) do
          if used >= MOST_DOTS then break end
          pic(canvas, scale, p[1] / 100 * w, p[2] / 100 * h)
        end
      end
    end
    -- A continent, another map or the stitched one: through the world positions. With too many
    -- to draw, every second or third one, so that no zone is left out.
    if not direct then
      for i = 1, #shown.world, math.max(1, math.ceil(#shown.world / MOST_DOTS)) do
        local p = shown.world[i]
        local x, y
        if art then x, y = OpenMapAPI.CanvasFromWorldPos(p[1], p[2], p[3])
        else
          local found, pos = C_Map.GetMapPosFromWorldPos(p[1], CreateVector2D(p[2], p[3]), map)
          if found == map and pos then x, y = pos:GetXY() end
        end
        if x and y and (art or x >= 0 and x <= 1 and y >= 0 and y <= 1) then pic(canvas, scale, x * w, y * h) end
      end
    end
  end
  for i = used + 1, #pics do pics[i]:Hide() end
end

-- The note on the map: what is shown, and the best zones.
local key
local function showKey()
  if not shown then if key then key:Hide() end return end
  if not key then
    key = CreateFrame("Frame", "PayDirtSpotsKey", WorldMapFrame, "BackdropTemplate")
    key:SetSize(236, 96)
    key:SetFrameStrata("HIGH")
    key:SetFrameLevel(9500)
    key:SetClampedToScreen(true)
    key:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    key:SetBackdropColor(.1, .06, .05, .94)
    key:SetBackdropBorderColor(1, .8, .36)
    key:SetPoint("BOTTOMLEFT", WorldMapFrame.ScrollContainer or WorldMapFrame, "BOTTOMLEFT", 56, 14)
    key.title = ns.Text(key, 17, ns.GOLD, 12, -8, "", true)
    key.title:SetWidth(212)
    key.title:SetWordWrap(false)
    key.mark = key:CreateTexture(nil, "ARTWORK")
    key.mark:SetTexture(TEX .. "Icons")
    key.mark:SetSize(18, 18)
    key.mark:SetPoint("TOPLEFT", 12, -34)
    key.what = ns.Text(key, 14, ns.CREAM, 36, -35)
    key.zones = ns.Text(key, 13, ns.SOFT, 12, -58)
    key.zones:SetWidth(212)
    key.close = CreateFrame("Button", nil, key, "UIPanelCloseButton")
    key.close:SetPoint("TOPRIGHT", 2, 2)
    key.close:SetScript("OnClick", function() ns.HideSpots() end)
  end
  local c = ICON[shown.kind] or 3
  key.mark:SetTexCoord(c / 4, (c + 1) / 4, 0, .5)
  key.mark:SetShown(shown.kind ~= "found")
  key.what:SetPoint("TOPLEFT", shown.kind == "found" and 12 or 36, -35)
  key.title:SetText(shown.name)
  key.what:SetText(shown.kind == "ore" and "Where veins can appear" or shown.kind == "herb" and "Where it can grow"
    or shown.kind == "found" and "Finds counted by Pack Rat" or "Creatures that drop it")
  local names = {}
  for i = 1, math.min(3, #shown.zones) do names[i] = ("%d. %s (%d)"):format(i, shown.zones[i].name, shown.zones[i].n) end
  key.zones:SetText(table.concat(names, "\n"))
  key:SetHeight(66 + #names * 15)
  key:Show()
end

function ns.AttachSpots()
  if layer or not WorldMapFrame or not WorldMapFrame.GetCanvas then return end
  local canvas = WorldMapFrame:GetCanvas()
  layer = CreateFrame("Frame", nil, canvas)
  layer:SetAllPoints(canvas)
  local since = 0
  layer:SetScript("OnUpdate", function(_, elapsed)
    since = since + elapsed
    local map, scale, art = WorldMapFrame:GetMapID(), WorldMapFrame:GetCanvasScale(), stitched()
    -- The stitched map may still be getting ready: look again until there is something to see.
    local again = art and shown and used == 0 and #shown.world > 0 and since > 1
    if dirty or map ~= shownMap or scale ~= shownScale or art ~= shownArt or again then
      if dirty then showKey() end
      shownMap, shownScale, shownArt, dirty, since = map, scale, art, false, 0
      draw()
    end
  end)
  if hooksecurefunc and WorldMapFrame.OnCanvasScaleChanged then
    hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function() if shown and layer:IsVisible() then draw() end end)
  end
end

-- Minimap -------------------------------------------------------------------
local mini, dots = nil, {}
function ns.minimapSpots()
  if not mini then return end
  local n = 0
  local north, west, _, continent = UnitPosition("player")
  local radius = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
  local facing = GetCVarBool("rotateMinimap") and GetPlayerFacing() or nil
  if shown and north and not hidden(north) and not hidden(west) and radius and radius > 0 and not hidden(facing) then
    local cos, sin = facing and math.cos(facing) or 1, facing and math.sin(facing) or 0
    local half = Minimap:GetWidth() / 2
    local c = ICON[shown.kind] or 3
    for _, p in ipairs(shown.world) do
      if n >= NEAR then break end
      if p[1] == continent then
        local up, right = (p[2] - north) / radius, (west - p[3]) / radius
        if up * up + right * right < .8 then
          n = n + 1
          local t = dots[n]
          if not t then t = mini:CreateTexture(nil, "OVERLAY") t:SetTexture(TEX .. "Icons") t:SetSize(12, 12) dots[n] = t end
          t:SetTexCoord(c / 4, (c + 1) / 4, 0, .5)
          t:ClearAllPoints()
          t:SetPoint("CENTER", Minimap, "CENTER", (right * cos + up * sin) * half, (up * cos - right * sin) * half)
          t:Show()
        end
      end
    end
  end
  for i = n + 1, #dots do dots[i]:Hide() end
end
function ns.AttachMinimapSpots()
  mini = CreateFrame("Frame", nil, Minimap)
  mini:SetAllPoints(Minimap)
  mini:SetFrameLevel(Minimap:GetFrameLevel() + 3)
  local wait = 0
  mini:SetScript("OnUpdate", function(_, elapsed)
    wait = wait - elapsed
    if wait > 0 or not shown then return end
    wait = .1
    ns.minimapSpots()
  end)
end
