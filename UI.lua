local _, ns = ...
local ROW, SEEN = 50, 6
local ICON = { herb = 0, ore = 1, skin = 2, mob = 3, dungeon = 4 }
local TABS = { { nil, "All", 38 }, { "week", "This week", 82 }, { "finds", "Finds", 52 }, { "mob", "Mobs", 52 }, { "herb", "Herbs", 54 }, { "ore", "Ore", 42 }, { "skin", "Skins", 50 }, { "dungeon", "Dungeons", 80 } }
local win, rows, tabs, list, offset = nil, {}, {}, {}, 0
local kind, showAll

local function gold(n) return n < 1 and ("%ds"):format(n * 100 + .5) or (n % 1 == 0 and "%d" or "%.1f"):format(n) end
local function range(lo, hi)
  if (hi or lo) < 1 then return gold(hi or lo) end
  if hi and hi ~= lo then return gold(lo) .. "-" .. gold(hi) .. "g" end
  return gold(lo) .. "g"
end
local function round(n) return n and (n >= 10 and math.floor(n + .5) or math.floor(n * 10 + .5) / 10) end
local function published(s) return range(s.lo, s.hi) end
local function yours(s) -- at your realm's prices, when they are known
  local lo, hi, moved = ns.Pay(s)
  if not moved then return published(s) end
  if (hi or lo) < 1 then return gold(hi or lo), true end
  return range(round(lo), round(hi)), true
end

local function tip(row)
  local s = row.spot
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:SetText(s.name .. ", " .. s.zone)
  if row.why then GameTooltip:AddLine("This week: " .. row.why, 1, .82, 0, true) end
  GameTooltip:AddLine("Loot: " .. s.loot, 1, 1, 1, true)
  if s.found then
    if s.mine then GameTooltip:AddLine(("You found this: %s an hour over %d min of just playing"):format(ns.Coins(s.mine.silver * 100), s.mine.minutes), .4, 1, .4, true) end
    if s.miners > 0 then GameTooltip:AddLine(("%d other %s found it too"):format(s.miners, s.miners == 1 and "miner" or "miners"), .5, .85, 1) end
    if not s.sure then GameTooltip:AddLine(s.mine and "Only one short run so far. Farm it again to prove it." or "Not proven yet: fewer than three miners.", 1, .6, .2, true) end
  else GameTooltip:AddLine("Published: " .. published(s) .. " an hour, " .. ns.DATA_DATE, 1, 1, 1, true)
    local pay, moved = yours(s)
    if moved then GameTooltip:AddLine("At your auction house: about " .. pay .. " an hour", .4, 1, .4, true) end
  end
  if s.timed and not s.found then GameTooltip:AddLine("One player's timed run, so it ranks at half value.", 1, .6, .2, true) end
  local own, seconds = ns.Own(s)
  if own then GameTooltip:AddLine(("Yours: %s an hour over %d min"):format(ns.Coins(own), seconds / 60), .4, 1, .4) end
  local others, miners = ns.Others(s)
  if others then GameTooltip:AddLine(("Other miners: %s an hour (%d %s)"):format(ns.Coins(others), miners, miners == 1 and "miner" or "miners"), .5, .85, 1) end
  if s.note then GameTooltip:AddLine(s.note, 1, .82, 0, true) end
  if row.blocked then
    local missing = ns.Missing(s, UnitLevel("player"), ns.Skills(), true)
    GameTooltip:AddLine(missing and "Needs " .. missing or row.blocked, 1, .4, .35, true)
  end
  GameTooltip:Show()
end

local function makeRow(i)
  local r = CreateFrame("Frame", nil, win)
  r:SetSize(562, ROW - 2)
  r:SetPoint("TOPLEFT", 22, -204 - (i - 1) * ROW)
  r:EnableMouse(true)
  local bg = r:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(1, .8, .5, i % 2 == 0 and .04 or .1)
  r.num = ns.Text(r, 18, ns.GOLD, nil, nil, nil, true)
  r.num:SetPoint("CENTER", r, "LEFT", 18, 0)
  r.icon = ns.Texture(r:CreateTexture(nil, "ARTWORK"), "Icons")
  r.icon:SetSize(36, 36)
  r.icon:SetPoint("LEFT", 36, 0)
  r.name = ns.Text(r, 18, ns.CREAM, 82, -5, nil, true)
  r.sub = ns.Text(r, 14, ns.SOFT, 82, -27)
  for _, t in ipairs({ r.name, r.sub }) do t:SetWidth(262) t:SetWordWrap(false) end
  r.pay = ns.Text(r, 18, ns.GOLD, 352, -5, nil, true)
  r.src = ns.Text(r, 14, ns.SOFT, 352, -27)
  r.pin = ns.Button(r, 54, 440, -10, "Pin", function() ns.Pin(r.spot) end)
  r.go = ns.Button(r, 62, 498, -10, "Start", function()
    local s = ns.Session()
    if s and s.id == r.spot.id then ns.Stop() else ns.Start(r.spot) end
    ns.Refresh()
  end)
  r:SetScript("OnEnter", tip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

local function status()
  ns.Mood()
  local s = ns.Session()
  local spot = s and ns.Find(s.id)
  if not spot and kind == "week" then
    local day, old = ns.WeekDate()
    return win.status:SetText(old > 10 and "|cffffa060These picks are from " .. day .. ". Update Pay Dirt! for this week's.|r"
      or "Picks for the week of " .. day .. ", from current prices. New ones come with each update.")
  end
  if not spot and kind == "finds" then
    return win.status:SetText(PayDirtDB.learn == false and "Learning is off. /paydirt learn turns it on." or "Good spots learned while you and other miners play. No need to press Start.")
  end
  if not spot then return win.status:SetText("Press Start to time a spot. Your own results replace the published ones.") end
  local t = ns.Elapsed()
  win.status:SetText(("%s  |cffffffff%d:%02d|r   looted |cffffd76b%s|r   %s an hour"):format(
    spot.name, t / 60, t % 60, ns.Coins(s.copper), ns.Coins(t >= 60 and s.copper * 3600 / t or 0)))
end

-- Instead of an empty list, or under a short one: where you stand and what opens next.
local function soon()
  if kind == "finds" then return #list == 0 and "Nothing found yet. Just play: good spots show up here by themselves." or nil end
  if showAll and #list > 0 then return end
  local next, level, skills = ns.Next(kind)
  if not next[1] then return #list == 0 and "Nothing here for your character. Tick Show locked to see the rest." or nil end
  local out = {}
  if #list == 0 then
    local know = {}
    for _, k in ipairs({ "herb", "ore", "skin" }) do
      if skills[k] and (k == kind or not ns.GATHER[kind or ""]) then know[#know + 1] = ns.KIND[k] .. " " .. skills[k] end
    end
    out[1] = ("You're level %d%s."):format(level, know[1] and " with " .. table.concat(know, " and ") or "")
    out[2] = ("The first spot %s opens at |cffffd76b%s|r."):format(kind and "on this tab" or "for you", next[1].what)
    out[3] = ""
  end
  out[#out + 1] = "|cffffd76bOpening up next|r"
  for i = 1, math.min(#list == 0 and 4 or 3, #next) do
    local s = next[i].spot
    out[#out + 1] = ("|cffffd76b%s:|r %s, %s"):format(next[i].what:gsub("^l", "L"), s.name, s.zone)
  end
  if #list == 0 and PayDirtDB.learn ~= false then
    out[#out + 1] = ""
    out[#out + 1] = "Until then, just play. Good places you come across go under Finds."
  end
  return table.concat(out, "\n")
end

-- Nothing to show: Dusty names the level to aim for, if it's the level that is missing.
local function dry()
  local next, level = ns.Next(kind ~= "finds" and kind or nil)
  if next[1] and next[1].level > level then return "soon", next[1].level end
  return "empty"
end

local function draw()
  local range, session = math.max(0, #list - SEEN), ns.Session()
  offset = math.max(0, math.min(offset, range))
  for i = 1, SEEN do
    local e, r = list[i + offset], rows[i]
    r:SetShown(e ~= nil)
    if e then
      local s, own = e.spot, ns.Own(e.spot)
      r.spot, r.blocked = s, e.blocked
      r.num:SetText(e.blocked and "" or i + offset)
      local c = ICON[s.kind]
      r.icon:SetTexCoord(c % 4 / 4, (c % 4 + 1) / 4, math.floor(c / 4) / 2, (math.floor(c / 4) + 1) / 2)
      r.name:SetText(s.name)
      r.sub:SetText(e.blocked and "|cffff8070" .. s.zone .. ": " .. e.blocked:gsub("^needs ", ""):gsub(" and ", ", ") .. "|r" or "|cffffd76b" .. s.zone .. "|r  " .. s.loot)
      if e.pick then
        if not e.blocked then r.sub:SetText("|cffffd76b" .. s.zone .. "|r  " .. e.pick.why) end
        r.pay:SetText(gold(e.pick.gold) .. "g")
        r.src:SetText("an hour")
      else
        local pay, moved = yours(s)
        r.pay:SetText(own and ns.Coins(own) or pay)
        r.src:SetText(own and "your average" or moved and "at your prices" or s.found and (s.mine and "you, an hour" or s.miners == 1 and "1 miner" or s.miners .. " miners") or "an hour")
      end
      r.why = e.pick and e.pick.why
      -- the week's reasons need more room; the numbers move over a little
      local room = e.pick and 286 or 262
      r.sub:SetWidth(room)
      r.pay:SetPoint("TOPLEFT", room + 90, -5)
      r.src:SetPoint("TOPLEFT", room + 90, -27)
      local onId, last = ns.ActiveTrail()
      r.pin:Label(onId == s.id and (last and "Hide" or "Next") or ns.HasTrail(s) and "Trail" or s.pts and "Pin" or "Map")
      r.pin:Choose(onId == s.id)
      r.go:Label(session and session.id == s.id and "Stop" or "Start")
      r.go:Choose(session and session.id == s.id)
      r:SetAlpha(e.blocked and .6 or 1)
    end
  end
  win.thumb:SetShown(range > 0)
  if range > 0 then win.thumb:SetPoint("TOPLEFT", 588, -206 - 252 * offset / range) end
  local words = #list <= 3 and soon() or nil
  win.empty:SetShown(words ~= nil)
  win.empty:SetText(words or "")
  win.empty:SetJustifyH(words and words:find("\n") and "LEFT" or "CENTER")
  win.empty:SetPoint("CENTER", 0, -64 - #list * ROW / 2)
  for _, t in ipairs(tabs) do t:Choose(t.kind == kind) end
  status()
end

-- Herbs, Ore and Skins only show for a character with that profession, or with Show locked on.
local function layTabs()
  local skills, x = ns.Skills(), 20
  for i, b in ipairs(tabs) do
    local show = showAll or not ns.GATHER[b.kind] or skills[b.kind] ~= nil
    b:SetShown(show and true or false)
    if show then
      b:SetPoint("TOPLEFT", x, -168)
      x = x + TABS[i][3] + 1
    elseif kind == b.kind then kind, offset = nil, 0 end
  end
end

function ns.Refresh()
  if not win or not win:IsShown() then return end
  layTabs()
  if kind == "week" then list = ns.Week(showAll) elseif kind == "finds" then list = ns.Finds(false, nil, showAll) else list = ns.Rank(kind, showAll) end
  draw()
end

function ns.ShowAll()
  kind, offset = nil, 0
  ns.Refresh()
end

function ns.TakeMe()
  local top = (kind == "week" and ns.Week() or kind == "finds" and ns.Finds() or ns.Rank(kind))[1]
  if top and not top.blocked then
    if ns.ActiveTrail() ~= top.spot.id then return ns.Pin(top.spot) end
    return C_Map.OpenWorldMap(ns.MapID(top.spot.zone))
  end
  local what, level = dry()
  ns.Print(ns.Line(what, level))
  ns.Say(what, level, "shrug")
end

local function build()
  win = CreateFrame("Frame", "PayDirtWindow", UIParent)
  win:SetSize(620, 580)
  win:SetPoint("CENTER")
  win:SetFrameStrata("HIGH")
  win:SetClampedToScreen(true)
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win:Hide()
  table.insert(UISpecialFrames, "PayDirtWindow")
  local back = ns.Texture(win:CreateTexture(nil, "BACKGROUND"), "Window")
  back:SetTexCoord(0, 1, 0, 580 / 620)
  back:SetAllPoints()
  local close = ns.Button(win, 30, 558, -20, "x", function() win:Hide() end)
  close:SetFrameLevel(win:GetFrameLevel() + 5)
  ns.CreateDusty(win)

  for _, t in ipairs(TABS) do
    local b = ns.Button(win, t[3], 20, -168, t[2], function()
      kind, offset = t[1], 0
      ns.Refresh()
      if #list == 0 then local what, level = dry() ns.Say(what, level, "shrug") elseif kind == "week" then ns.Say("week", list[1].spot.zone) elseif kind then ns.Say(kind) elseif not list[1].blocked then ns.Say("best", list[1].spot.zone) end
    end)
    b.kind = t[1]
    tabs[#tabs + 1] = b
  end
  ns.Check(win, 118, 482, -171, "Show locked", function(yes)
    showAll, offset = yes, 0
    ns.Refresh()
    if yes then ns.Say("locked") end
  end, "Also lists spots you can't farm yet, and what you need: a higher level, a profession, another class, a group or the other faction.")

  for i = 1, SEEN do rows[i] = makeRow(i) end
  win:EnableMouseWheel(true)
  win:SetScript("OnMouseWheel", function(_, delta) offset = offset - delta * 2 draw() end)
  win.thumb = CreateFrame("Button", nil, win)
  win.thumb:SetSize(10, 44)
  local brass = win.thumb:CreateTexture(nil, "ARTWORK")
  brass:SetColorTexture(.9, .66, .26)
  brass:SetAllPoints()
  win.thumb:SetScript("OnMouseDown", function(self)
    self:SetScript("OnUpdate", function()
      local _, y = GetCursorPosition()
      local top = win:GetTop() - 228 - y / win:GetEffectiveScale()
      offset = math.floor(top / 252 * math.max(0, #list - SEEN) + .5)
      draw()
    end)
  end)
  local function drop(self) self:SetScript("OnUpdate", nil) end
  win.thumb:SetScript("OnMouseUp", drop)
  win.thumb:SetScript("OnHide", drop)
  win.empty = ns.Text(win, 18, ns.CREAM, 0, 0)
  win.empty:SetWidth(540)
  win.empty:SetJustifyH("CENTER")
  win.empty:SetSpacing(4)
  win.empty:ClearAllPoints()
  win.empty:SetPoint("CENTER", 0, -64)

  win.status = ns.Text(win, 15, ns.CREAM, 38, -512)
  win.status:SetWidth(544)
  win.status:SetWordWrap(false)
  ns.Button(win, 190, 215, -532, "Show me the best spot", ns.TakeMe, true)
  ns.Text(win, 13, ns.SOFT, 546, -540, "v" .. ns.VERSION)
  local wait = 0
  win:SetScript("OnUpdate", function(_, dt)
    wait = wait + dt
    if wait >= 1 then wait = 0 status() end
  end)
  win:SetScript("OnShow", function()
    ns.Refresh()
    if not ns.Holiday() and math.random(2) == 1 and list[1] and not list[1].blocked then ns.Say("best", list[1].spot.zone) else ns.Say("hello", ns.Name()) end
    if not PayDirtDB.toured then ns.StartTour(win) end
  end)
end

function ns.Tour()
  if not win then build() end
  PayDirtDB.toured = nil
  if win:IsShown() then ns.StartTour(win) else win:Show() end
end

function ns.Toggle()
  if not win then build() end
  win:SetShown(not win:IsShown())
end
