-- Dusty the prospector. He shows what the add-on is doing and says it his own way.
local _, ns = ...
local POSE = { stand = 0, dig = 1, cheer = 2, map = 3, shrug = 4, sleep = 5 }
local LINES = {
  hello = { "Howdy, %s! Reckon there's gold in them hills.", "Well, butter my biscuit, it's %s! Grab a pick.",
    "Mornin', noon or night, %s, the mine don't close.", "There ya are, %s! I been talkin' to the mule." },
  best = { "I'd stake my claim at %s, pardner.", "My whiskers say %s. They ain't wrong often.",
    "If'n it were me, I'd mosey on over to %s." },
  pin = { "X marks the spot, pardner!", "Marked 'er on yer map. Watch yer step!", "Follow that there pin. Mule not included." },
  trail = { "Follow my boot prints, pardner!", "I walked this one myself. Well, the mule did.", "Drew ya a map! Only spilled beans on it once." },
  week = { "Word 'round camp is, %s's payin' best this week!", "Fresh off the wire! It's %s this week.", "All the boys're headin' to %s this week." },
  toured = { "That's the tour! Now git diggin'!", "Ya know all I know. Well, most of it." },
  noPin = { "Somewheres in this here zone. Follow yer nose!", "Never did draw a map for that'n. Have a look round." },
  start = { "Pick's a-swingin'! I'll keep the tally.", "Let's see what this here dirt is hidin'!", "Dig in! I'm countin' every last copper." },
  saved = { "Yeehaw! %s an hour! That goes in the ledger.", "%s an hour! Drinks are on you, pardner!" },
  short = { "That weren't but a scratch in the dirt. Give 'er ten minutes.", "Hold yer horses! I need ten minutes to call it fair." },
  empty = { "Nothin' but gravel here fer you yet, pardner.", "This vein's dry. Try another tunnel!" },
  soon = { "Git to level %d, pardner, and I'll show ya some gold!", "Yer a mite green yet. Come see me at level %d!" },
  locked = { "Them's the claims ya ain't ready fer. Yet!", "Look, but don't lick. Ya can't work them ones yet." },
  level = { "Level %d! Yer gettin' to be a real sourdough!", "%d! Fresh tunnels just opened up fer ya." },
  herb = { "Pickin' posies? Pays better'n it looks!", "Mind the thorns. I got one in me since spring." },
  ore = { "Now yer speakin' my language! Ore!", "Hear that? That's the sweet sound o' rock." },
  skin = { "Critters and hides. Hold yer nose, pardner.", "Don't you be eyein' my mule, now." },
  mob = { "Varmints with pockets! My favorite kind.", "Whack 'em, then check their britches." },
  dungeon = { "Dark, deep and full o' trouble. Homey!", "Five trips an hour, mind. Them's the rules." },
  finds = { "Folks been talkin'. Here's where the gold's hidin'!", "Keep yer eyes open and I'll do the scribblin'." },
  found = { "Well I'll be! Ya struck somethin' good. Wrote it down!", "Now that there's a find! It's in the book." },
  reset = { "Tore them pages clean outta the ledger.", "Fresh ledger! Smells like opportunity." },
  poke = { "Hey now! Mind the beard.", "That tickles worse'n a gopher in yer long johns!", "I once found a nugget big as my head. Dropped it.",
    "Ain't lost. Been happily misplaced since '49.", "This lamp? Never goes out. Don't rightly know why.", "Consarn it, I was countin'!" },
}
local face, last, feelTill = nil, {}, 0
local QUIET, spoke, greeted = 12, 0, false -- seconds before he brings up the holiday again

-- One line for the moment, never the same one twice in a row.
function ns.Line(what, value)
  local day = ns.Holiday()
  local set = day and day[what] or LINES[what]
  local i = math.random(#set)
  if i == last[what] and #set > 1 then i = i % #set + 1 end
  last[what] = i
  return value and set[i]:format(value) or set[i]
end

local function pose(name)
  local p = POSE[name]
  local col, row = p % 4, math.floor(p / 4)
  face:SetTexCoord(col / 4, (col + 1) / 4, row / 2, (row + 1) / 2)
end

function ns.Say(what, value, mood)
  if not ns.bubble then return end
  ns.bubble:SetText(ns.Line(what, value))
  spoke = GetTime()
  if mood then feelTill = GetTime() + 6 pose(mood) end
end

function ns.Name()
  local name = UnitName("player")
  if not name or issecretvalue and issecretvalue(name) then return "pardner" end
  return name
end

-- His work clothes, or his holiday outfit.
local worn
function ns.Dress()
  local day = ns.Holiday()
  local art = "Dusty" .. (day and day.art or "")
  if face and art ~= worn then
    worn = art
    ns.Texture(face, art)
  end
end

-- Between big moments he digs while you farm, and nods off if you're away.
function ns.Mood()
  ns.Dress() -- midnight may pass while the window is open
  if not face or GetTime() < feelTill then return end
  local away = UnitIsAFK and ns.True(UnitIsAFK("player"))
  if ns.Holiday() and not away and not ns.Session() and GetTime() - spoke >= QUIET then
    greeted = not greeted
    if greeted then return ns.Say("hello", ns.Name(), "cheer") end
    return ns.Say("poke", nil, "stand")
  end
  pose(away and "sleep" or ns.Session() and "dig" or "stand")
end
function ns.True(v) return not (issecretvalue and issecretvalue(v)) and v end

function ns.CreateDusty(win)
  local b = CreateFrame("Button", nil, win)
  b:SetSize(132, 132)
  b:SetPoint("TOPLEFT", 26, -22)
  face = b:CreateTexture(nil, "ARTWORK")
  ns.Dress()
  face:SetAllPoints()
  b:SetScript("OnClick", function() ns.Say("poke", nil, "shrug") end)
  local box = CreateFrame("Frame", nil, win, "BackdropTemplate")
  box:SetSize(260, 64)
  box:SetPoint("TOPLEFT", 172, -80)
  box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  box:SetBackdropColor(.1, .06, .05, .94)
  box:SetBackdropBorderColor(1, .8, .36)
  ns.bubble = ns.Text(box, 16, ns.CREAM)
  ns.bubble:SetPoint("TOPLEFT", 12, -6)
  ns.bubble:SetPoint("BOTTOMRIGHT", -12, 6)
  ns.bubble:SetJustifyV("MIDDLE")
  pose("stand")
end
