StealCooldowns = {}

--@ When a place, a player or the whole server can be used again. Everything is in memory, the long ones are written together
--@ every now and then and come back after a restart

local Cooldowns = StealCooldowns
local Rules = StealRules
local BATCH <const> = 200
local CLEAN_MS <const> = 60000
local NAME_MOST <const> = 160

--@ [name] = unix time. A name is "server|group", "player|group|identifier" or "point|group|x:y:z"
local ends = {}
--@ Names that have to be written, and names that have to go
local changed, gone = {}, {}
--@ What is on its way to the database: [name] = ends, and names that are on their way out
local saving, dropping = {}, {}
--@ Names the database has
local stored = {}
--@ Places somebody is at right now
local busy = {}
--@ Where the points of a group are: { [group] = atlas }
local atlases = {}
local ready = false

local function atlasOf(group)
    atlases[group] = atlases[group] or Rules.atlas(tonumber(Config.SameProp) or 0.7)
    return atlases[group]
end

local function pointOf(name)
    local group, place = name:match("^point|([^|]+)|(.+)$")
    return group, place and Rules.coordsOf(place)
end

local function forget(name)
    ends[name] = nil
    local group, coords = pointOf(name)
    if coords and not busy[name] then
        atlasOf(group).drop(name, coords)
    end
end

--@ The name of the place at these coords, the one that is known there when there is one
function Cooldowns.place(group, coords)
    return atlasOf(group).find(coords) or ("point|%s|%s"):format(group, Rules.nameOf(coords))
end

--@ While somebody is at a place everybody else finds the same one
---@return boolean taken false when somebody else is there
function Cooldowns.take(name)
    if busy[name] then
        return false
    end
    busy[name] = true
    local group, coords = pointOf(name)
    atlasOf(group).add(name, coords)
    return true
end

function Cooldowns.free(name)
    busy[name] = nil
    if not ends[name] then
        local group, coords = pointOf(name)
        atlasOf(group).drop(name, coords)
    end
end

function Cooldowns.busy(name)
    return busy[name] == true
end

function Cooldowns.server(group)
    return "server|" .. group
end

function Cooldowns.player(group, identifier)
    return ("player|%s|%s"):format(group, identifier)
end

---@return integer seconds 0 when it is over
function Cooldowns.left(name)
    local over = ends[name]
    return over and math.max(0, over - os.time()) or 0
end

function Cooldowns.set(name, seconds)
    if seconds <= 0 then
        if ends[name] then
            forget(name)
            changed[name], gone[name] = nil, stored[name]
        end
        return
    end
    if not ends[name] then
        local group, coords = pointOf(name)
        if coords then
            atlasOf(group).add(name, coords)
        end
    end
    ends[name] = os.time() + seconds
    local from = tonumber(Config.SaveFrom)
    if from and seconds > from and #name <= NAME_MOST then
        changed[name], gone[name] = true, nil
    else
        changed[name], gone[name] = nil, stored[name]
    end
end

--@ Starts cooldowns over. group and identifier can be left out, with an identifier only the ones of this player go
---@return integer count
function Cooldowns.reset(group, identifier)
    local names = {}
    for name in pairs(ends) do
        local kind, of, rest = name:match("^(%a+)|([^|]+)|?(.*)$")
        if (not group or of == group) and (not identifier or kind == "player" and rest == identifier) then
            names[#names + 1] = name
        end
    end
    for i = 1, #names do
        Cooldowns.set(names[i], 0)
    end
    return #names
end

local function clean()
    local now, old = os.time(), {}
    for name, over in pairs(ends) do
        if over <= now then
            old[#old + 1] = name
        end
    end
    for i = 1, #old do
        forget(old[i])
        --@ What is over in the database goes with the next start
        changed[old[i]], gone[old[i]], stored[old[i]] = nil, nil, nil
    end
end

local function batches(set, row)
    local out = { {} }
    for name in pairs(set) do
        if #out[#out] == BATCH then
            out[#out + 1] = {}
        end
        table.insert(out[#out], row(name))
    end
    return #out[1] > 0 and out or {}
end

--@ The query is sent with the numbers of this moment. When it fails they are tried again the next time
local function send(run, rows, back, done)
    local ok, err = pcall(run, rows)
    if ok and err ~= nil then
        for i = 1, #rows do
            done(rows[i])
        end
    else
        Console.error("cooldowns", "%d cooldowns could not be saved, they are tried again: %s", #rows, tostring(err))
        for i = 1, #rows do
            back(rows[i])
        end
    end
end

---@param last boolean|nil The resource stops: every query is sent at once, there is no time left to wait for one
function Cooldowns.flush(last)
    if not ready then
        return
    end
    if last then
        --@ Nobody knows whether these still arrive
        for name, over in pairs(saving) do
            if not changed[name] then
                local set = ends[name] == over and changed or gone
                set[name] = true
            end
        end
        for name in pairs(dropping) do
            gone[name] = not changed[name] and true or nil
        end
    end
    local save = batches(changed, function(name)
        return { name, ends[name] }
    end)
    local drop = batches(gone, function(name)
        return name
    end)
    changed, gone = {}, {}
    for _, rows in ipairs(save) do
        for i = 1, #rows do
            saving[rows[i][1]] = rows[i][2]
        end
    end
    for _, names in ipairs(drop) do
        for i = 1, #names do
            dropping[names[i]] = true
        end
    end
    local start = last and Citizen.CreateThreadNow or function(fn)
        fn()
    end
    for _, rows in ipairs(save) do
        start(function()
            send(Config.DatabaseSave, rows, function(row)
                saving[row[1]] = nil
                changed[row[1]] = ends[row[1]] and true or nil
            end, function(row)
                local name = row[1]
                saving[name] = nil
                stored[name] = true
                --@ It was started over while it was written
                if ends[name] ~= row[2] and not changed[name] then
                    gone[name] = true
                end
            end)
        end)
    end
    for _, names in ipairs(drop) do
        start(function()
            send(Config.DatabaseForget, names, function(name)
                dropping[name] = nil
                gone[name] = not changed[name] and true or nil
            end, function(name)
                dropping[name] = nil
                stored[name] = nil
            end)
        end)
    end
end

---@param loaded fun(name: string, seconds: integer) Runs for every cooldown that comes back
function Cooldowns.start(loaded)
    CreateThread(function()
        while true do
            Wait(CLEAN_MS)
            clean()
        end
    end)
    if not tonumber(Config.SaveFrom) then
        return
    end
    Config.DatabaseReady(function()
        local ok, rows = pcall(function()
            Config.DatabaseCreate()
            return Config.DatabaseLoad(os.time())
        end)
        if not ok or type(rows) ~= "table" then
            return Console.error("cooldowns", "the table could not be read, cooldowns are lost with a restart: %s", tostring(rows))
        end
        for _, row in ipairs(rows) do
            local over = tonumber(row.ends) or 0
            --@ One that began while this was loading is newer
            if over > os.time() and not ends[row.name] then
                local group, coords = pointOf(row.name)
                if coords then
                    atlasOf(group).add(row.name, coords)
                end
                ends[row.name], stored[row.name] = over, true
                loaded(row.name, over - os.time())
            end
        end
        ready = true
        while true do
            Wait(math.max(1000, tonumber(Config.SaveInterval) or 30000))
            Cooldowns.flush()
        end
    end)
end
