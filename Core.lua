local addonName, ns = ...
ns.TITLE = "Pay Dirt!"
ns.VERSION = C_AddOns and C_AddOns.GetAddOnMetadata(addonName, "Version") or ""
ns.MIN_SESSION = 600 -- seconds a run must last before it counts
local PROF = { herb = 182, ore = 186, skin = 393 }
ns.KIND = { herb = "Herbalism", ore = "Mining", skin = "Skinning", mob = "Mobs", dungeon = "Dungeon" }

local function secret(v) return issecretvalue and issecretvalue(v) end
function ns.Print(msg) print("|cffffd100" .. ns.TITLE .. "|r " .. msg) end

function ns.Coins(copper)
  copper = math.floor(copper + 0.5)
  local g, s = math.floor(copper / 10000), math.floor(copper / 100) % 100
  if g > 0 then return ("%dg %02ds"):format(g, s) end
  return ("%ds %02dc"):format(s, copper % 100)
end

-- Character ---------------------------------------------------------------
function ns.Skills()
  local out = {}
  if not (GetProfessions and GetProfessionInfo) then return out end
  local a, b = GetProfessions()
  for _, index in pairs({ a or false, b or false }) do
    if index then
      local name, _, rank, _, _, _, line = GetProfessionInfo(index)
      for kind, id in pairs(PROF) do
        if (line == id or name == ns.KIND[kind]) and not secret(rank) then out[kind] = rank or 0 end
      end
    end
  end
  return out
end

-- What is still missing: "level 20 and Mining 65". have: also what you have now.
function ns.Missing(spot, level, skills, have)
  local out, skill = {}, spot.skill and (skills[spot.kind] or 0)
  if level < spot.level then out[1] = "level " .. spot.level .. (have and (" (you're %d)"):format(level) or "") end
  if skill and skill < spot.skill then
    out[#out + 1] = ns.KIND[spot.kind] .. " " .. spot.skill .. (have and (skills[spot.kind] and " (you have " .. skill .. ")" or " (you haven't learned it)") or "")
  end
  return out[1] and table.concat(out, " and ") or nil
end

-- nil when the character can farm the spot, otherwise the reason it cannot
function ns.Blocked(spot, level, class, skills)
  if spot.classes and not spot.classes[class] then return "Not suited to your class" end
  if spot.side and level < 35 and spot.side ~= (UnitFactionGroup("player") or ""):sub(1, 1) then
    return spot.side == "A" and "Alliance territory" or "Horde territory"
  end
  local missing = ns.Missing(spot, level, skills)
  if missing then return "needs " .. missing end
  if spot.group then return "Needs a group" end
end

function ns.Own(spot)
  local r = PayDirtCharDB and PayDirtCharDB.runs[spot.id]
  if r and r.seconds > 0 then return r.copper * 3600 / r.seconds, r.seconds end
end

-- Your own result wins. Otherwise use the LOW published figure, so that one
-- lucky video can't top the list. A single timed run counts for half.
function ns.Score(spot)
  local own = ns.Own(spot)
  if own then return own end
  return ns.Pay(spot) * 10000 * (spot.timed and 0.5 or 1)
end

-- This week's picks, best first; the ones you can't farm yet go to the bottom. Picks for a
-- profession you don't have are left out, unless showAll.
ns.GATHER = { herb = true, ore = true, skin = true }
function ns.Week(showAll)
  local level, _, class = UnitLevel("player"), UnitClass("player")
  local skills, list = ns.Skills(), {}
  for _, pick in ipairs(ns.week.picks) do
    local spot = ns.Find(pick.id)
    if spot and (showAll or not (spot.skill and ns.GATHER[spot.kind]) or skills[spot.kind]) then list[#list + 1] = { spot = spot, pick = pick, blocked = ns.Blocked(spot, level, class, skills), score = pick.gold } end
  end
  table.sort(list, function(x, y)
    if (x.blocked == nil) ~= (y.blocked == nil) then return x.blocked == nil end
    if x.score ~= y.score then return x.score > y.score end
    return x.spot.id < y.spot.id
  end)
  return list
end
function ns.WeekDate()
  local d = ns.week.date
  local at = time({ year = d[1], month = d[2], day = d[3], hour = 12 })
  return date("%d %b", at):gsub("^0", ""), math.floor((time() - at) / 86400)
end

-- What was learned while playing. Proven ones also join the big list.
function ns.Finds(sureOnly, kind, showAll)
  local level, _, class = UnitLevel("player"), UnitClass("player")
  local skills, list = ns.Skills(), {}
  for _, spot in ipairs(ns.FoundSpots()) do
    if (not kind or spot.kind == kind) and (not sureOnly or spot.sure and spot.solo) then
      local why = ns.Blocked(spot, level, class, skills)
      if not why or showAll or spot.mine and not sureOnly then list[#list + 1] = { spot = spot, blocked = why, score = ns.Score(spot) } end
    end
  end
  table.sort(list, function(x, y)
    if (x.blocked == nil) ~= (y.blocked == nil) then return x.blocked == nil end
    if x.score ~= y.score then return x.score > y.score end
    return x.spot.id < y.spot.id
  end)
  return list
end

function ns.Rank(kind, showAll)
  local level = UnitLevel("player")
  local _, class = UnitClass("player")
  local skills, list = ns.Skills(), {}
  for _, spot in ipairs(ns.spots) do
    if not kind or spot.kind == kind then
      local why = ns.Blocked(spot, level, class, skills)
      if not why or showAll then
        list[#list + 1] = { spot = spot, blocked = why, score = ns.Score(spot) }
      end
    end
  end
  for _, e in ipairs(ns.Finds(true, kind, showAll)) do list[#list + 1] = e end
  table.sort(list, function(x, y)
    if (x.blocked == nil) ~= (y.blocked == nil) then return x.blocked == nil end
    if x.score ~= y.score then return x.score > y.score end
    return x.spot.id < y.spot.id
  end)
  return list
end

-- What opens up next for this character, nearest first. kind as in Rank, or "week".
function ns.Next(kind)
  local level, _, class = UnitLevel("player"), UnitClass("player")
  local skills, side, list = ns.Skills(), (UnitFactionGroup("player") or ""):sub(1, 1), {}
  local function look(spot)
    if not spot or spot.classes and not spot.classes[class] or ns.GATHER[spot.kind] and spot.skill and not skills[spot.kind] then return end
    if spot.side and spot.side ~= side and spot.level < 35 then return end
    local what = ns.Missing(spot, level, skills)
    if what then list[#list + 1] = { spot = spot, what = what, level = math.max(level, spot.level), skill = spot.skill or 0 } end
  end
  if kind == "week" then for _, pick in ipairs(ns.week.picks) do look(ns.Find(pick.id)) end
  else for _, spot in ipairs(ns.spots) do if not kind or spot.kind == kind then look(spot) end end end
  table.sort(list, function(x, y)
    if x.level ~= y.level then return x.level < y.level end
    if x.skill ~= y.skill then return x.skill < y.skill end
    return x.spot.id < y.spot.id
  end)
  return list, level, skills
end

-- Map ---------------------------------------------------------------------
local maps
function ns.MapID(zone)
  if not maps then
    maps = {}
    local kind = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
    for _, info in ipairs(C_Map.GetMapChildrenInfo(947, kind, true) or {}) do
      maps[info.name] = maps[info.name] or info.mapID
    end
    for id = 1, 3000 do -- anything the Azeroth tree didn't list
      local info = C_Map.GetMapInfo(id)
      if info and info.mapType == kind and not maps[info.name] then maps[info.name] = id end
    end
  end
  return maps[zone] or maps["The " .. zone] or maps[(zone:gsub("^The ", ""))]
end

local nextPin = {}
function ns.Pin(spot)
  if ns.ShowTrail(spot) then return end
  local id = ns.MapID(spot.zone)
  if not id then return ns.Print("Couldn't find the map for " .. spot.zone .. ".") end
  if not spot.pts then
    ns.Say("noPin", nil, "shrug")
    ns.Print(("%s, %s: no exact coordinates published, so this opens the zone map."):format(spot.name, spot.zone))
    if InCombatLockdown() then return ns.Print("Try again after combat.") end
    return C_Map.OpenWorldMap(id)
  end
  local n = nextPin[spot.id] or 1
  local p = spot.pts[n]
  local ok
  if TomTom and TomTom.AddWaypoint then
    ok = TomTom:AddWaypoint(id, p[1] / 100, p[2] / 100, { title = spot.name, from = ns.TITLE })
  elseif C_Map.CanSetUserWaypointOnMap(id) then
    local pos = CreateVector2D and CreateVector2D(p[1] / 100, p[2] / 100) or { x = p[1] / 100, y = p[2] / 100 }
    ok = C_Map.SetUserWaypoint({ uiMapID = id, position = pos })
  end
  local where = ("%s, %s at %.1f, %.1f"):format(spot.name, spot.zone, p[1], p[2])
  if not ok then return ns.Print("Couldn't place a pin. Go to " .. where .. ".") end
  local more = #spot.pts > 1 and (" (%d of %d, click Pin again for the next)"):format(n, #spot.pts) or ""
  ns.Say("pin", nil, "map")
  ns.Print("Pinned " .. where .. more .. ".")
  nextPin[spot.id] = n % #spot.pts + 1
  ns.Guide(spot, id, nil, p[1], p[2])
end

-- Sessions ----------------------------------------------------------------
local since -- GetTime() of the running stretch
function ns.Session() return PayDirtCharDB and PayDirtCharDB.session end
function ns.Elapsed()
  local s = ns.Session()
  return s and s.seconds + (since and GetTime() - since or 0) or 0
end
function ns.Find(id)
  for _, spot in ipairs(ns.spots) do if spot.id == id then return spot end end
  return ns.FoundSpot(id)
end

function ns.Start(spot)
  if ns.Session() then ns.Stop() end
  PayDirtCharDB.session = { id = spot.id, seconds = 0, copper = 0 }
  since = GetTime()
  ns.Say("start", nil, "dig")
  ns.Print("Timing " .. spot.name .. ", " .. spot.zone .. ".")
end

function ns.Stop()
  local s = ns.Session()
  if not s then return end
  local seconds = ns.Elapsed()
  PayDirtCharDB.session, since = nil, nil
  local spot = ns.Find(s.id)
  if not spot then return end
  if seconds < ns.MIN_SESSION then
    ns.Say("short", nil, "shrug")
    return ns.Print(("%s looted. Not saved: runs count from %d minutes."):format(ns.Coins(s.copper), ns.MIN_SESSION / 60))
  end
  local r = PayDirtCharDB.runs[s.id] or { seconds = 0, copper = 0 }
  r.seconds, r.copper, r.at = r.seconds + seconds, r.copper + s.copper, time()
  PayDirtCharDB.runs[s.id] = r
  ns.RunSaved(s, seconds)
  ns.Say("saved", ns.Coins(s.copper * 3600 / seconds), "cheer")
  ns.Print(("%s: %s an hour this run. Saved to your ranking."):format(spot.name, ns.Coins(s.copper * 3600 / seconds)))
end

-- Turns a Blizzard format string into a pattern: "You loot %s" -> "You loot (.+)"
local function pattern(fmt)
  fmt = fmt:gsub("%%%d?%$?s", "\1"):gsub("%%%d?%$?d", "\2")
  fmt = fmt:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return (fmt:gsub("\1", "(.+)"):gsub("\2", "(%%d+)"))
end

-- Auction prices: from Pack Rat's own scan or from Auctionator, whichever is newer.
-- Pack Rat keeps a list for each auction house, item = price * 1000 + day, and "usual", a
-- running average with the number of days in place of the day. Only read, never changed.
local OLDEST, ROUGH = 60, 7 -- days: too old to use; old enough to trust the usual price more
local function market()
  local rules, place = C_GameRules and C_GameRules.IsGameRuleActive, UnitFactionGroup("player") or "?"
  if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() and rules and Enum.GameRule then
    for _, rule in ipairs({ "PvPRuleset", "RPRuleset", "HardcoreRuleset" }) do
      if Enum.GameRule[rule] and rules(Enum.GameRule[rule]) then place = place .. " " .. rule end
    end
    return place
  end
  return (GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName and GetRealmName() or "") .. " " .. place
end
local function packRat(id)
  local all = type(PackRatDB) == "table" and PackRatDB.auctions
  local mine = type(all) == "table" and all[market()]
  local packed = type(mine) == "table" and type(mine.list) == "table" and mine.list[id]
  if type(packed) ~= "number" or packed < 1000 then return end
  local price, age = math.floor(packed / 1000), (math.floor(time() / 86400) - packed) % 1000
  local usual = type(mine.usual) == "table" and mine.usual[id]
  if type(usual) == "number" and usual >= 1000 then
    local often, days = math.floor(usual / 1000), usual % 1000
    if days >= 3 and price > often * 2 or age > ROUGH then price = often end -- one silly price, or an old one
  end
  if age <= OLDEST then return price, age end
end
local function auctionator(id)
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  if not api or not api.GetAuctionPriceByItemID then return end
  local ok, price = pcall(api.GetAuctionPriceByItemID, addonName, id)
  if not ok or type(price) ~= "number" or price <= 0 then return end
  local known, age
  if api.GetAuctionAgeByItemID then known, age = pcall(api.GetAuctionAgeByItemID, addonName, id) end
  return price, known and type(age) == "number" and age or nil
end

-- What one sells for, and how many days old that price is (nil when nobody knows).
function ns.AuctionPrice(id)
  local said = type(PackRatDB) == "table" and PackRatDB.canAuction
  if type(said) == "table" and said[id] == false then return end -- the auction house doesn't take it
  local mine, day = packRat(id)
  local theirs, age = auctionator(id)
  if theirs and (not mine or age and age < day) then return theirs, age end
  return mine, day
end

function ns.ItemValue(id)
  local _, _, _, _, _, _, _, _, _, _, vendor = C_Item.GetItemInfo(id)
  return math.max(vendor or 0, (ns.AuctionPrice(id) or 0) * 0.95) -- 5% house cut
end

local function add(copper, id)
  local s = ns.Session()
  if s then s.copper = s.copper + copper elseif copper > 0 then ns.Learned(copper, id) end
end

local events = {}
function events.ADDON_LOADED(name)
  if name == "Blizzard_WorldMap" and PayDirtDB then ns.AttachMap() ns.AttachSpots() end
  if name ~= addonName then return end
  PayDirtDB = PayDirtDB or {}
  PayDirtDB.angle = PayDirtDB.angle or 200
  for _, k in ipairs({ "finds", "paths", "shared", "others", "found", "foundBy" }) do PayDirtDB[k] = PayDirtDB[k] or {} end
  PayDirtCharDB = PayDirtCharDB or {}
  PayDirtCharDB.runs = PayDirtCharDB.runs or {}
  if ns.Session() then since = GetTime() end
end
function events.LOOT_READY() ns.Gathered() end
function events.PLAYER_LOGIN()
  ns.AttachMap()
  ns.AttachMinimap()
  ns.AttachSpots()
  ns.AttachMinimapSpots()
  ns.StartSharing()
  ns.StartLearning()
  ns.CreateMinimapButton()
  if ns.Session() then ns.Print("Still timing your last farm. /paydirt stop to end it.") end
end
function events.PLAYER_LOGOUT()
  ns.StopLearning()
  local s = ns.Session()
  if s then s.seconds = ns.Elapsed(); since = GetTime() end
end
function events.CHAT_MSG_MONEY(text)
  if secret(text) then return end
  local total = 0
  for fmt, worth in pairs({ [GOLD_AMOUNT or "%d Gold"] = 10000, [SILVER_AMOUNT or "%d Silver"] = 100, [COPPER_AMOUNT or "%d Copper"] = 1 }) do
    total = total + (tonumber(text:match(pattern(fmt))) or 0) * worth
  end
  add(total)
end
function events.CHAT_MSG_LOOT(text)
  if secret(text) then return end
  local many, one = LOOT_ITEM_SELF_MULTIPLE or "You receive loot: %sx%d.", LOOT_ITEM_SELF or "You receive loot: %s."
  local link, count = text:match("^" .. pattern(many))
  link = link or text:match("^" .. pattern(one))
  local id = link and tonumber(link:match("item:(%d+)"))
  if not id then return end
  count = tonumber(count) or 1
  if C_Item.GetItemInfo(id) then return add(ns.ItemValue(id) * count, id) end
  C_Item.RequestLoadItemDataByID(id) -- not cached yet: try once more shortly
  local session = ns.Session()
  C_Timer.After(2, function()
    if ns.Session() == session then add(ns.ItemValue(id) * count, id) end
  end)
end
function events.PLAYER_LEVEL_UP(level)
  ns.Refresh()
  ns.Say("level", level, "cheer")
end
function events.SKILL_LINES_CHANGED() ns.Refresh() end

local frame = CreateFrame("Frame")
for e in pairs(events) do frame:RegisterEvent(e) end
frame:SetScript("OnEvent", function(_, e, ...) events[e](...) end)

SLASH_PAYDIRT1 = "/paydirt"
SlashCmdList.PAYDIRT = function(msg)
  local raw = msg or ""
  msg = raw:lower():match("^%s*(.-)%s*$")
  if msg:match("^spots") then
    local item = raw:match("^%s*%S+%s*(.-)%s*$")
    if item == "" then ns.HideSpots() ns.Print("Farm spots put away.") else ns.ShowSpots(item) end
  elseif msg == "" then ns.Toggle()
  elseif msg == "tour" then ns.Tour()
  elseif msg == "best" then ns.TakeMe()
  elseif msg == "stop" then ns.Stop() ns.Refresh()
  elseif msg == "hide" then
    ns.HideTrail()
    ns.HideSpots()
    ns.Guide()
    ns.Refresh()
    ns.Print("Your map is clear: no trail and no farm spots.")
  elseif msg == "share" then
    PayDirtDB.share = PayDirtDB.share == false
    ns.Print(PayDirtDB.share and "Sharing with other miners is on." or "Sharing with other miners is off.")
  elseif msg == "compass" then ns.CompassSwitch()
  elseif msg:find("^costume") then ns.Costume(msg:match("^costume%s*(.-)$"))
  elseif msg == "learn" then
    PayDirtDB.learn = PayDirtDB.learn == false
    ns.Print(PayDirtDB.learn and "Learning while you play is on." or "Learning while you play is off. What was learned stays.")
  elseif msg == "reset" then
    PayDirtCharDB.runs = {}
    ns.Print("Your saved results are cleared.")
    ns.Refresh()
    ns.Say("reset")
  else ns.Print("/paydirt opens the list. Also: best, stop, hide (the trail and farm spots), spots (and an item: where to farm it), share (on or off), learn (on or off), compass (on or off), costume (on or off), reset, tour.") end
end
