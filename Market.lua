-- Gold an hour at your own realm's prices. The published figures go with the prices of DATA_DATE;
-- when the auction house near you pays more or less for what a spot drops, its figure moves along.
local _, ns = ...
-- What one sold for when the figures were made, in copper: between the US and EU market value of 29 Dec 2026
-- (goldroute.net). Update these together with the figures in Data.lua.
--   name in the loot list = { item number, price }.  No number yet: the game is asked by name.
ns.goods = {
  ["Living Essence"] = { 12803, 50596 },
  ["Essence of Earth"] = { 7076, 15876 },
  ["Elemental Air"] = { 7069, 13859 },
  ["Basilisk Brain"] = { 8394, 8501 },
  ["Elemental Earth"] = { 7067, 8566 },
  ["Felcloth"] = { 14256, 8066 },
  ["Devilsaur Leather"] = { 15417, 7982 },
  ["Essence of Air"] = { 7082, 5530 },
  ["Dark Iron Ore"] = { 11370, 4585 },
  ["Dreamfoil"] = { 13463, 3585 },
  ["Gromsblood"] = { 8846, 3210 },
  ["Warbear Leather"] = { 15419, 3090 },
  ["Truesilver Ore"] = { 7911, 2342 },
  ["Thorium Ore"] = { 10620, 2109 },
  ["Arcane Crystal"] = { 12363, 100688 },
  ["Blindweed"] = { 8839, 1997 },
  ["Gold Ore"] = { 2776, 1512 },
  ["Golden Sansam"] = { 13464, 1398 },
  ["Rugged Leather"] = { 8170, 1428 },
  ["Frostsaber Leather"] = { 15422, 1377 },
  ["Plaguebloom"] = { 13466, 1166 },
  ["Mithril Ore"] = { 3858, 1114 },
  ["Vibrant Plume"] = { 5117, 977 },
  ["Runecloth"] = { 14047, 519 },
  ["Iron Ore"] = { 2772, 413 },
  ["Silk Cloth"] = { 4306, 201 },
  ["Wool Cloth"] = { 2592, 158 },
  ["Black Lotus"] = { 13468, 53053 },
  ["Marefoil"] = { nil, 13208 },
  ["Demonsage"] = { nil, 16288 },
}
local FRESH = 21               -- days: older prices of yours change nothing
local LEAST, MOST = .2, 5      -- one odd price can't turn the list upside down
-- How much of the pay comes from what is listed; the rest is coins and things for the vendor.
local PART = { herb = 1, ore = 1, skin = .8, mob = .6, dungeon = 0 }

local function ratio(name)
  local g = ns.goods[name]
  if not g then return end
  g[1] = g[1] or tonumber((C_Item.GetItemInfoInstant(name)))
  local price, age = nil, nil
  if g[1] then price, age = ns.AuctionPrice(g[1]) end
  if not price or age and age > FRESH then return end
  return math.max(LEAST, math.min(MOST, price / g[2]))
end

-- 1.2: pays a fifth more at your prices than published. nil when your prices say nothing about it.
-- What is listed first counts most.
function ns.Market(spot)
  if spot.found or (PART[spot.kind] or 0) == 0 then return end
  local weight, all, sum, known = 1, 0, 0, false
  for name in spot.loot:gmatch("[^,]+") do
    local r = ratio(name:match("^%s*(.-)%s*$"))
    known = known or r ~= nil
    all, sum, weight = all + weight, sum + weight * (r or 1), weight / 2
  end
  if known then return 1 + PART[spot.kind] * (sum / all - 1) end
end

-- The low and high figure in gold, at your prices when they are known.
function ns.Pay(spot)
  local m = ns.Market(spot) or 1
  return spot.lo * m, spot.hi and spot.hi * m, m ~= 1
end
