-- Dusty dresses up for the holidays, goes by your computer's date, and changes back by himself.
-- Dates follow the game's own festivals. from and to are month * 100 + day, both included; a
-- range may run past New Year. The first one that fits wins, so short ones come first.
local _, ns = ...
-- Lunar New Year has no simple rule: month * 100 + day for the years ahead.
local LUNAR = { [2027] = 206, [2028] = 126, [2029] = 213, [2030] = 203, [2031] = 123, [2032] = 211, [2033] = 131, [2034] = 219, [2035] = 208 }

local function easter(y)
  local a, b, c = y % 19, math.floor(y / 100), y % 100
  local h = (19 * a + b - math.floor(b / 4) - math.floor((b - math.floor((b + 8) / 25) + 1) / 3) + 15) % 30
  local l = (32 + 2 * (b % 4) + 2 * math.floor(c / 4) - h - c % 4) % 7
  local m = math.floor((a + 11 * h + 22 * l) / 451)
  local n = h + l - 7 * m + 114
  return math.floor(n / 31) * 100 + n % 31 + 1
end

local DAYS = {
  { id = "newyear", name = "New Year", art = "NewYear", from = 1231, to = 101,
    hello = { "Happy New Year, %s! May yer pan never come up empty.", "New year, %s, same ol' mule. Let's strike it rich!", "I resolve to dig more, %s. And bathe... some." },
    poke = { "Careful! This hat's got a point on it.", "I got confetti in places ya don't wanna know." } },
  { id = "winter", name = "Winter Veil", art = "Winter", from = 1215, to = 102,
    hello = { "Merry Winter Veil, %s! I wrapped ya some gravel.", "Ho ho howdy, %s! Been naughty or nuggets?", "Hung my sock by the mine, %s. Hopin' fer gold!" },
    poke = { "No peekin' at yer present!", "The beard's real. The red hat's borrowed." } },
  { id = "love", name = "Love is in the Air", art = "Love", from = 211, to = 215,
    hello = { "Love's in the air, %s! Or that's the mule.", "Roses're red, %s, gold is yella. Go dig!", "Be my minin' sweetheart, %s? It's just fer the ore." },
    poke = { "Aw shucks, yer makin' me blush!", "My heart belongs to a nugget named Doris." } },
  { id = "lunar", name = "Lunar Festival", art = "Lunar", around = function(y) return LUNAR[y] end, before = 4, after = 10,
    hello = { "Happy Chinese New Year, %s! Luck's with ya.", "Lanterns're lit, %s! Good fortune to ya.", "Say howdy to the elders fer me, %s!", "It's the Year o' the ANIMAL, %s! Lucky fer diggin'." },
    poke = { "These lanterns beat my ol' lamp by a mile!", "Fireworks? I thought that was my dynamite!" } },
  { id = "egg", name = "Noblegarden", art = "Egg", around = easter, before = 1, after = 7,
    hello = { "Happy Noblegarden, %s! Found an egg in my boot.", "Hop to it, %s! Gold don't hide itself.", "Eggs or ore, %s, I'll dig up either one!" },
    poke = { "Mind the ears! They're sensitive.", "I ain't a bunny. I'm a prospector with ears." } },
  { id = "summer", name = "Midsummer", art = "Summer", from = 621, to = 705,
    hello = { "Hot enough to fry an egg on my pan, %s!", "Happy Midsummer, %s! Gold shines best in the sun.", "Got my shades on, %s. All that gold's blindin'!" },
    poke = { "Yer standin' in my sunshine, pardner.", "Sunscreen? I got three layers o' dirt." } },
  { id = "harvest", name = "Harvest Festival", art = "Harvest", from = 927, to = 1004,
    hello = { "Happy harvest, %s! Time to reap some gold.", "Leaves're turnin', %s, and so's my luck!", "Apples, pie and ore, %s. That's the good life." },
    poke = { "Hands off my apples!", "That leaf there's holdin' the hat together." } },
  { id = "hallow", name = "Hallow's End", art = "Hallow", from = 1018, to = 1101,
    hello = { "Boo, %s! Scared the gold right outta the rock.", "Happy Hallow's End, %s! Trick or nugget?", "Somethin's moanin' in the mine, %s. Might be me." },
    poke = { "Boo! Gotcha! ...No? Dang.", "That ain't a ghost. That's my long johns." } },
}
local ANIMALS = { [0] = "Rat", "Ox", "Tiger", "Rabbit", "Dragon", "Snake", "Horse", "Goat", "Monkey", "Rooster", "Dog", "Pig" }
local byId = {}
for _, h in ipairs(DAYS) do byId[h.id] = h end

local function dayOfYear(y, md)
  return math.floor((time({ year = y, month = math.floor(md / 100), day = md % 100, hour = 12 })) / 86400)
end

-- The holiday on a date, or nil on an ordinary day.
function ns.HolidayOn(y, m, d)
  local md = m * 100 + d
  for _, h in ipairs(DAYS) do
    if h.around then
      local day = h.around(y)
      if day then
        if h.id == "lunar" then h.hello[4] = ("It's the Year o' the %s, %%s! Lucky fer diggin'."):format(ANIMALS[(y - 4) % 12]) end
        local off = dayOfYear(y, md) - dayOfYear(y, day)
        if off >= -h.before and off <= h.after then return h end
      end
    elseif h.from <= h.to and md >= h.from and md <= h.to or h.from > h.to and (md >= h.from or md <= h.to) then return h end
  end
end

local try -- a costume being tried on, until you log out
function ns.Holiday()
  if try then return try ~= "plain" and try or nil end
  if PayDirtDB and PayDirtDB.costumes == false then return end
  local now = date("*t")
  if type(now) == "table" then return ns.HolidayOn(now.year, now.month, now.day) end
end

-- /paydirt costume: on or off. With a name it tries one on.
function ns.Costume(name)
  if name:find("^chinese") then name = "lunar" end
  if name == "" then
    try = nil
    PayDirtDB.costumes = PayDirtDB.costumes == false
    ns.Print(PayDirtDB.costumes and "Dusty dresses up for the holidays." or "Dusty keeps his old hat on, holiday or not.")
  elseif name == "plain" or byId[name] then
    try = byId[name] or name
    ns.HolidayOn(tonumber(date("%Y")) or 2027, 1, 20) -- fills in the year's animal
    ns.Print(byId[name] and ("Dusty tries on his %s outfit. It's gone when you log out."):format(byId[name].name) or "Dusty is back in his work clothes until you log out.")
  else
    local names = {}
    for _, h in ipairs(DAYS) do names[#names + 1] = h.id end
    return ns.Print("Costumes: " .. table.concat(names, ", ") .. ", plain.")
  end
  ns.Dress()
  if ns.bubble then ns.Say("hello", ns.Name()) end
end
