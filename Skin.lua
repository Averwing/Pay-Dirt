-- The look: painted mineshaft, timber buttons and lettering.
local _, ns = ...
local PATH = "Interface\\AddOns\\PayDirt\\"
ns.GOLD, ns.CREAM, ns.SOFT, ns.INK = { 1, .84, .42 }, { 1, .96, .88 }, { .8, .7, .58 }, { .2, .11, .04 }
-- Our lettering covers western alphabets. Other languages get the game's own font.
local OURS = not ({ ruRU = true, koKR = true, zhCN = true, zhTW = true })[GetLocale()]

function ns.Texture(texture, file) texture:SetTexture(PATH .. "Textures\\" .. file) return texture end

function ns.Text(parent, size, color, x, y, words, heading)
  local t = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if OURS then t:SetFont(PATH .. "Fonts\\" .. (heading and "Heading.ttf" or "Body.ttf"), size, "") end
  t:SetTextColor(color[1], color[2], color[3])
  t:SetShadowColor(0, 0, 0, .8)
  t:SetShadowOffset(1, -1)
  if x then t:SetPoint("TOPLEFT", x, y) end
  t:SetJustifyH("LEFT")
  t:SetText(words or "")
  return t
end

-- Rows in Buttons.tga: 0 resting, 1 under the mouse, 2 chosen, 3 the main button.
local CAP = 32 / 256
function ns.Button(parent, width, x, y, words, click, main)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width, 28)
  b:SetPoint("TOPLEFT", x, y)
  local parts = {}
  for i = 1, 3 do
    parts[i] = ns.Texture(b:CreateTexture(nil, "BACKGROUND"), "Buttons")
    parts[i]:SetHeight(28)
  end
  parts[1]:SetWidth(14) parts[1]:SetPoint("LEFT")
  parts[3]:SetWidth(14) parts[3]:SetPoint("RIGHT")
  parts[2]:SetPoint("LEFT", 14, 0) parts[2]:SetPoint("RIGHT", -14, 0)
  local label = ns.Text(b, 16, ns.CREAM, nil, nil, words)
  label:SetPoint("CENTER", 0, 1)
  label:SetJustifyH("CENTER")
  local over
  local function paint()
    local row = b.chosen and 2 or main and 3 or over and 1 or 0
    local top, bottom = row / 4, (row + 1) / 4
    parts[1]:SetTexCoord(0, CAP, top, bottom)
    parts[2]:SetTexCoord(CAP, 1 - CAP, top, bottom)
    parts[3]:SetTexCoord(1 - CAP, 1, top, bottom)
    local c = b.chosen and ns.INK or over and ns.GOLD or ns.CREAM
    label:SetTextColor(c[1], c[2], c[3])
    label:SetShadowColor(0, 0, 0, b.chosen and 0 or .8)
  end
  function b:Label(what) label:SetText(what) end
  function b:Choose(yes) b.chosen = yes and true or false paint() end
  b:SetScript("OnClick", click)
  b:SetScript("OnEnter", function() over = true paint() end)
  b:SetScript("OnLeave", function() over = nil paint() end)
  paint()
  return b
end

function ns.Check(parent, width, x, y, words, click, tip)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width, 22)
  b:SetPoint("TOPLEFT", x, y)
  local function square(layer, size, r, g, blue)
    local t = b:CreateTexture(nil, layer)
    t:SetColorTexture(r, g, blue)
    t:SetSize(size, size)
    t:SetPoint("LEFT", (20 - size) / 2, 0)
  end
  square("BACKGROUND", 20, .85, .63, .24)
  square("BORDER", 16, .08, .04, .03)
  local tick = b:CreateTexture(nil, "OVERLAY")
  tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  tick:SetSize(28, 28)
  tick:SetPoint("LEFT", -4, 1)
  tick:Hide()
  ns.Text(b, 16, ns.CREAM, nil, nil, words):SetPoint("LEFT", 27, 0)
  b:SetScript("OnClick", function()
    b.ticked = not b.ticked
    tick:SetShown(b.ticked)
    click(b.ticked)
  end)
  b:SetScript("OnEnter", function()
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:SetText(words)
    GameTooltip:AddLine(tip, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end
