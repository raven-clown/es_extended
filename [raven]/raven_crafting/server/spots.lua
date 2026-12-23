CraftSpots = {}

--@ Which points of a table are there right now. A table with roam moves between its points, one with hide.closed is gone while it
--@ is closed. Every other table always has all of them. Players read it from one state, so it costs nothing per player

local Spots = CraftSpots
local Rules = CraftRules
local STATE <const> = "raven_crafting"
local EVERY <const> = 5000

--@ [table index] = { list = { point, ... }, ends = unix time }
local now = {}
local tables = {}

local function hides(entry)
    return entry.open ~= nil and entry.hide.closed == true
end

--@ Points that were there last come again only when there are too few others
local function pick(entry, last)
    local fresh, old, out = {}, {}, {}
    local was = {}
    for i = 1, #last do
        was[last[i]] = true
    end
    for i = 1, #entry.points do
        local list = was[i] and old or fresh
        list[#list + 1] = i
    end
    for _ = 1, entry.roam.show do
        local list = #fresh > 0 and fresh or old
        out[#out + 1] = table.remove(list, math.random(#list))
    end
    table.sort(out)
    return out
end

local function publish()
    local state = {}
    for index, spot in pairs(now) do
        state[tostring(index)] = spot.shut and {} or spot.list
    end
    GlobalState:set(STATE, state, true)
end

---@param force boolean|nil Moves the table although its time is not over
local function turn(entry, force)
    local time, spot = os.time(), now[entry.index]
    local first = spot == nil
    spot = spot or { list = {} }
    now[entry.index] = spot
    local shut = hides(entry) and not Rules.open(entry.open, time)
    local changed = first or spot.shut ~= shut
    spot.shut = shut
    if entry.roam and (first or force or time >= spot.ends) then
        spot.list, spot.ends = pick(entry, spot.list), time + entry.roam.seconds
        changed = true
        if not first and not shut then
            spot.moved = true
        end
    elseif first then
        for i = 1, #entry.points do
            spot.list[i] = i
        end
    end
    return changed
end

local function look()
    local changed, moved = false, {}
    for i = 1, #tables do
        changed = turn(tables[i]) or changed
        local spot = now[tables[i].index]
        if spot.moved then
            spot.moved = nil
            moved[#moved + 1] = tables[i]
        end
    end
    if changed then
        publish()
    end
    for i = 1, #moved do
        RavenHooks.run("Moved", moved[i].name, now[moved[i].index].list)
    end
end

---@return boolean there Whether this point of the table can be used
function Spots.at(entry, point)
    local spot = now[entry.index]
    if not spot then
        return true
    end
    if spot.shut then
        return false
    end
    for i = 1, #spot.list do
        if spot.list[i] == point.index then
            return true
        end
    end
    return false
end

---@return table points The numbers of the points that are there
function Spots.list(entry)
    local spot, out = now[entry.index], {}
    for i = 1, #entry.points do
        if not spot or Spots.at(entry, entry.points[i]) then
            out[#out + 1] = i
        end
    end
    return out
end

---@return boolean moved false for a table without roam
function Spots.move(entry)
    if not entry.roam then
        return false
    end
    turn(entry, true)
    now[entry.index].moved = nil
    publish()
    RavenHooks.run("Moved", entry.name, now[entry.index].list)
    return true
end

function Spots.start(all)
    for i = 1, #all do
        if all[i].roam or hides(all[i]) then
            tables[#tables + 1] = all[i]
        end
    end
    look()
    publish()
    if #tables == 0 then
        return
    end
    CreateThread(function()
        while true do
            Wait(EVERY)
            look()
        end
    end)
end
