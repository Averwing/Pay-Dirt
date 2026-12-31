local _, ns = ...
-- Built like the usual add-on button (the game's own ring and backing), so it matches the others.
function ns.CreateMinimapButton()
  local b = CreateFrame("Button", "PayDirtMinimapButton", Minimap)
  b:SetSize(31, 31)
  b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  local function part(layer, file, size, x, y)
    local t = b:CreateTexture(nil, layer)
    t:SetTexture(file)
    t:SetSize(size, size)
    t:SetPoint("TOPLEFT", x, y)
    return t
  end
  part("BACKGROUND", "Interface\\Minimap\\UI-Minimap-Background", 20, 7, -5)
  part("ARTWORK", "Interface\\AddOns\\PayDirt\\Textures\\Button", 20, 6, -5)
  part("OVERLAY", "Interface\\Minimap\\MiniMap-TrackingBorder", 53, 0, 0)
  part("HIGHLIGHT", "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", 31, 0, 0):SetBlendMode("ADD")
  local function place()
    local a, reach = math.rad(PayDirtDB.angle), Minimap:GetWidth() / 2 + 8
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * reach, math.sin(a) * reach)
  end
  b:SetScript("OnDragStart", function()
    b:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local x, y = GetCursorPosition()
      local scale = Minimap:GetEffectiveScale()
      PayDirtDB.angle = math.deg(math.atan2(y / scale - my, x / scale - mx)) % 360
      place()
    end)
  end)
  b:SetScript("OnDragStop", function() b:SetScript("OnUpdate", nil) end)
  b:SetScript("OnClick", function(_, which) PayDirt_OnCompartmentClick(nil, which) end)
  b:SetScript("OnEnter", function()
    GameTooltip:SetOwner(b, "ANCHOR_LEFT")
    GameTooltip:SetText(ns.TITLE, 1, .82, 0)
    local top = ns.Rank()[1]
    if top then GameTooltip:AddLine("Best for you: " .. top.spot.name .. ", " .. top.spot.zone, 1, 1, 1) end
    GameTooltip:AddLine("Click: open   Right-click: trail to the best   Drag: move", .4, .9, .4)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  place()
end

function PayDirt_OnCompartmentClick(_, which)
  if which == "RightButton" then ns.TakeMe() else ns.Toggle() end
end
