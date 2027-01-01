-- The first-time tour: Dusty points at the real buttons and says what each one does.
local _, ns = ...
local RED, YELLOW, TEAL = "|cffff6a3d", "|cffffcc40", "|cff4df2cc"
-- at: x, y, width and height of what to light up, from the window's top left corner.
local STEPS = {
  { pose = 0, title = "Howdy, pardner!",
    text = "Name's Dusty. I had me a good look at ya, and I know right where yer gold is! Lemme show ya round. Won't take but a minute." },
  { pose = 1, at = { 20, 202, 562, 50 }, title = "Yer best spot",
    text = "The best farm fer yer level, class and professions sits right up top. Point at any spot to see what it drops." },
  { pose = 3, at = { 457, 209, 64, 38 }, title = "Trail",
    text = "Press it and I'll draw the way on yer map. " .. RED .. "Red|r is the main trail, " .. YELLOW .. "yellow|r is a bonus loop, and " .. TEAL .. "teal|r leads ya there. Or just follow the little compass!" },
  { pose = 2, at = { 515, 209, 72, 38 }, title = "Start",
    text = "Press it when ya start farmin', and again when yer done. After ten minutes, yer own gold an hour goes in the ledger." },
  { pose = 0, at = { 210, 527, 200, 38 }, title = "In a hurry?",
    text = "This here button goes straight to yer number one. And the This week tab up top has the best farms right now.", low = true },
  { pose = 3, title = "Share and share alike?", ask = true,
    text = "Miners with Pay Dirt! can swap ore and herb spots, gold an hour, good trails and new finds. No names are saved, and nothin' shows in chat. Want in?" },
}
local tour, step

local function finish(share)
  PayDirtDB.toured = true
  if share ~= nil then PayDirtDB.share = share end
  tour:Hide()
  ns.Say("toured", nil, "cheer")
end

local function show(n)
  step = n
  local s, card = STEPS[n], tour.card
  -- With an empty list there is no first row to point at.
  local at = s.at
  if at and not s.low and #ns.Rank() == 0 then at = nil end
  local x, y, w, h = 0, 0, 0, 0
  if at then x, y, w, h = at[1], at[2], at[3], at[4] end
  local function dim(i, left, top, width, height)
    local t = tour.dim[i]
    t:SetShown(width > 0 and height > 0)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", left, -top)
    t:SetSize(math.max(1, width), math.max(1, height))
  end
  if at then
    dim(1, 0, 0, 620, y) dim(2, 0, y + h, 620, 580 - y - h)
    dim(3, 0, y, x, h) dim(4, x + w, y, 620 - x - w, h)
  else
    dim(1, 0, 0, 620, 580) dim(2, 0, 0, 0, 0) dim(3, 0, 0, 0, 0) dim(4, 0, 0, 0, 0)
  end
  for i, e in ipairs({ { x - 3, y - 3, w + 6, 3 }, { x - 3, y + h, w + 6, 3 }, { x - 3, y, 3, h }, { x + w, y, 3, h } }) do
    local t = tour.edge[i]
    t:SetShown(at ~= nil)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", e[1], -e[2])
    t:SetSize(math.max(1, e[3]), math.max(1, e[4]))
  end
  card:ClearAllPoints()
  card:SetPoint("TOPLEFT", 90, at and (s.low and -300 or -275) or -195)
  card.face:SetTexCoord(s.pose % 4 / 4, (s.pose % 4 + 1) / 4, math.floor(s.pose / 4) / 2, (math.floor(s.pose / 4) + 1) / 2)
  card.title:SetText(s.title)
  card.text:SetText(s.text)
  card.count:SetText(n .. " of " .. #STEPS)
  card.skip:Label(s.ask and "No thanks" or "Skip")
  card.next:Label(s.ask and "Count me in" or n == 1 and "Show me" or "Next")
end

local function build(win)
  tour = CreateFrame("Frame", "PayDirtTour", win)
  tour:SetAllPoints(win)
  tour:SetFrameLevel(win:GetFrameLevel() + 30)
  tour:EnableMouse(true) -- the window waits until the tour is over
  tour:EnableMouseWheel(true)
  tour:SetScript("OnMouseWheel", function() end)
  tour.dim, tour.edge = {}, {}
  for i = 1, 4 do
    tour.dim[i] = tour:CreateTexture(nil, "BACKGROUND")
    tour.dim[i]:SetColorTexture(.03, .02, .02, .78)
    tour.edge[i] = tour:CreateTexture(nil, "ARTWORK")
    tour.edge[i]:SetColorTexture(1, .84, .42)
  end
  local card = CreateFrame("Frame", nil, tour, "BackdropTemplate")
  card:SetSize(440, 196)
  card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  card:SetBackdropColor(.12, .07, .06, .98)
  card:SetBackdropBorderColor(1, .8, .36)
  card.face = ns.Texture(card:CreateTexture(nil, "ARTWORK"), "Dusty")
  card.face:SetSize(130, 130)
  card.face:SetPoint("TOPLEFT", 8, -12)
  card.title = ns.Text(card, 25, ns.GOLD, 146, -14, "", true)
  card.text = ns.Text(card, 16, ns.CREAM, 146, -46)
  card.text:SetSize(278, 100)
  card.text:SetJustifyV("TOP")
  card.count = ns.Text(card, 14, ns.SOFT, 50, -160)
  card.skip = ns.Button(card, 100, 190, -154, "Skip", function()
    if STEPS[step].ask then finish(false)
    elseif PayDirtDB.share == nil then show(#STEPS) -- sharing is always asked once
    else finish() end
  end)
  card.next = ns.Button(card, 124, 300, -154, "Next", function()
    if STEPS[step].ask then finish(true) else show(step + 1) end
  end, true)
  tour.card = card
end

function ns.StartTour(win)
  if not tour then build(win) end
  ns.ShowAll()
  tour:Show()
  show(1)
end
