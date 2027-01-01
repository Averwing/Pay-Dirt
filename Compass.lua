-- A small compass: the same arrow as in Pack Rat and Long Overdue, in a smaller box. It leads
-- you to the trail over learned ground, and then along the trail, turn by turn.
local _, ns = ...
local TEX = "Interface\\AddOns\\PayDirt\\Textures\\Compass"
local NEAR, AHEAD, LOST = 28, 45, 260 -- yards: a turn is reached; look this far along the way; picked up again elsewhere
local box, goal, at, closed
local function hidden(v) return issecretvalue and issecretvalue(v) end

-- Green when you face it, amber to the side, red behind you.
local function color(turn)
  local off = math.abs((turn + math.pi) % (2 * math.pi) - math.pi)
  if off < .45 then return .35, .95, .5 end
  if off < 1.75 then return 1, .76, .25 end
  return 1, .36, .28
end
local function point(turn)
  local step = math.floor(turn / (2 * math.pi) * 64 + .5) % 64
  local x, y = step % 8, math.floor(step / 8)
  box.arrow:SetTexCoord(x / 8, (x + 1) / 8, y / 8, (y + 1) / 8)
  box.arrow:SetVertexColor(color(turn))
end

local function yards(p, north, west) return math.sqrt((p[1] - north) ^ 2 + (p[2] - west) ^ 2) end

-- The next turn of the trail: moves on when you reach one, and starts again at the closest
-- one when you went off somewhere.
local function along(list, north, west)
  local n = #list
  local p = at and list[at]
  if not p or yards(p, north, west) > LOST then
    local near
    for i, q in pairs(list) do
      local far = yards(q, north, west)
      if not near or far < near then at, near = i, far end
    end
    if not at then return end
  end
  for _ = 1, n do
    p = list[at]
    if p and yards(p, north, west) > NEAR then return p end
    at = at % n + 1
  end
  return p
end

-- Where to go now: { north, west }, a word for it, and the yards to walk. nil and a word when there is no arrow to show.
function ns.Heading()
  if not goal then return end
  if UnitOnTaxi and ns.True(UnitOnTaxi("player")) then return nil, "Enjoy the flight" end
  local continent, north, west = ns.Standing()
  if not continent or not goal.continent then return nil, goal.zone end
  if continent ~= goal.continent then return nil, "Across the sea: " .. goal.zone end
  if goal.trail then
    local way, known = ns.WayThere()
    if way then
      at = nil
      local last = way[#way]
      if not known then return last, "To the trail", yards(last, north, west) end
      local all = 0
      for i = 1, #way - 1 do all = all + yards(way[i], way[i + 1][1], way[i + 1][2]) end
      for i = 2, #way do if yards(way[i], north, west) >= AHEAD then return way[i], "To the trail", all end end
      return last, "To the trail", all
    end
    local p = along(goal.trail, north, west)
    if not p then return nil, goal.zone end
    return p, "On the trail", yards(p, north, west)
  end
  local far = yards(goal.spot, north, west)
  if far < NEAR then return nil, "You're here. Happy diggin'!" end
  return goal.spot, goal.zone, far
end

local function steer()
  local p, words, far = ns.Heading()
  local facing = GetPlayerFacing and GetPlayerFacing()
  if hidden(facing) then facing = nil end
  box.arrow:SetShown(p ~= nil and facing ~= nil)
  if p and facing then
    local _, north, west = ns.Standing()
    point(math.atan2(p[2] - west, p[1] - north) - facing)
  end
  box.far:SetText(far and ("%d yards  |cffb9a58c%s|r"):format(far + .5, words) or words or "")
end

local function place()
  local p = PayDirtDB.compassAt
  box:ClearAllPoints()
  if p then box:SetPoint("CENTER", UIParent, "BOTTOMLEFT", p[1], p[2]) else box:SetPoint("TOP", UIParent, "TOP", 0, -98) end
end
local function build()
  box = CreateFrame("Frame", "PayDirtCompass", UIParent, "BackdropTemplate")
  box:SetSize(212, 46)
  box:SetFrameStrata("MEDIUM")
  box:SetClampedToScreen(true)
  box:SetMovable(true)
  box:EnableMouse(true)
  box:RegisterForDrag("LeftButton")
  box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  box:SetBackdropColor(.1, .06, .05, .88)
  box:SetBackdropBorderColor(1, .8, .36)
  box:SetScript("OnDragStart", box.StartMoving)
  box:SetScript("OnDragStop", function()
    box:StopMovingOrSizing()
    local x, y = box:GetCenter()
    PayDirtDB.compassAt = { x, y }
    place()
  end)
  box.arrow = box:CreateTexture(nil, "ARTWORK")
  box.arrow:SetTexture(TEX)
  box.arrow:SetSize(40, 40)
  box.arrow:SetPoint("LEFT", 3, 0)
  box.name = ns.Text(box, 14, ns.GOLD, 46, -7, "", true)
  box.name:SetWidth(144)
  box.name:SetWordWrap(false)
  box.far = ns.Text(box, 12, ns.CREAM, 46, -26)
  box.far:SetWidth(160)
  box.far:SetWordWrap(false)
  local x = CreateFrame("Button", nil, box)
  x:SetSize(18, 18)
  x:SetPoint("TOPRIGHT", -3, -3)
  local mark = ns.Text(x, 14, ns.SOFT, nil, nil, "x")
  mark:SetPoint("CENTER", 0, 1)
  x:SetScript("OnEnter", function() mark:SetTextColor(1, .8, .36) end)
  x:SetScript("OnLeave", function() mark:SetTextColor(ns.SOFT[1], ns.SOFT[2], ns.SOFT[3]) end)
  x:SetScript("OnClick", function() closed = true ns.CompassShown() end)
  local wait = 0
  box:SetScript("OnUpdate", function(_, elapsed)
    wait = wait + elapsed
    if wait < .1 then return end
    wait = 0
    steer()
  end)
  place()
end

-- Ear Licker's compass comes first, as it does for Pack Rat's.
function ns.CompassShown()
  local theirs = EarLickerFinder
  local show = goal and not closed and PayDirtDB.compass ~= false and not IsInInstance()
    and not (type(theirs) == "table" and theirs.IsShown and theirs:IsShown())
  if show and not box then build() end
  if not box then return end
  box:SetShown(show and true or false)
  if show then box.name:SetText(goal.name) steer() end
end

-- trail: points { north, west } to follow.  Or one spot on a map, x and y in percent.  nil: put it away.
function ns.Guide(spot, map, trail, x, y)
  goal, at, closed = nil, nil, false
  if spot then
    goal = { name = spot.name, zone = spot.zone }
    if trail then
      goal.continent, goal.trail = map, trail
    else
      local continent, north, west = ns.World(map, x, y)
      goal.continent, goal.spot = continent, { north, west }
    end
  end
  ns.CompassShown()
end
function ns.Guided() return goal end

function ns.CompassSwitch()
  PayDirtDB.compass = PayDirtDB.compass == false
  closed = false
  ns.Print(PayDirtDB.compass and "The compass is on. It shows when you pick a trail or a pin. Drag it where you like." or "The compass is off.")
  ns.CompassShown()
end
C_Timer.NewTicker(.5, function() if goal then ns.CompassShown() end end)
