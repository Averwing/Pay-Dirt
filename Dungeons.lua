-- Counts your dungeon runs: the game lets you reset and enter each dungeon five times an hour.
-- Going back in after a break or a death is the same run; a run is new after a reset.
local _, ns = ...
local MOST, HOUR = 5, 3600
local inside -- the dungeon you are in

local function hidden(v) return issecretvalue and issecretvalue(v) end
local function runs(id)
  local all = PayDirtCharDB.dungeons or {}
  PayDirtCharDB.dungeons = all
  local d = all[id] or { at = {} }
  all[id] = d
  for i = #d.at, 1, -1 do if time() - d.at[i] >= HOUR then table.remove(d.at, i) end end
  return d
end
local function wait(d) return math.max(1, math.ceil((d.at[1] + HOUR - time()) / 60)) end

-- Runs in the last hour, and the minutes until the oldest one stops counting.
function ns.DungeonRuns(id)
  local d = runs(id)
  return #d.at, d.at[1] and wait(d)
end

local function look()
  local isIn, where = IsInInstance()
  local id, name
  if isIn and where == "party" then
    local n, _, _, _, _, _, _, inst = GetInstanceInfo()
    if not hidden(inst) and not hidden(n) then id, name = inst, n end
  end
  if id == inside then return end
  inside = id
  if not id then return end
  local d = runs(id)
  d.name = name
  -- Still the same copy: nothing was reset since you were last in here.
  if d.open and time() - d.open < HOUR then d.open = time() return end
  d.open = time()
  d.at[#d.at + 1] = time()
  local n = #d.at
  if n >= 2 then
    ns.Print(("%s, run %d of %d this hour.%s"):format(name, math.min(n, MOST), MOST,
      n >= MOST and (" The next one opens up in %d min."):format(wait(d)) or ""))
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("CHAT_MSG_SYSTEM")
f:SetScript("OnEvent", function(_, event, text)
  if not PayDirtCharDB then return end
  if event ~= "CHAT_MSG_SYSTEM" then return look() end
  if hidden(text) or not text then return end
  for _, d in pairs(PayDirtCharDB.dungeons or {}) do
    if d.name and text == (INSTANCE_RESET_SUCCESS or "%s has been reset."):format(d.name) then d.open = nil end
  end
end)
