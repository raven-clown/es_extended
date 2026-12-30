RadioSettings = {}

--@ config.features.lua, config.rooms.lua and config.pictures.lua with every mistake taken out. What makes no sense is told once
--@ and the usual value takes its place

local FEATURES <const> = { "window", "create", "password", "jobRooms", "settings", "search", "people", "talking", "fixed", "mute", "deafen", "avatars", "phonePicture", "ownPicture", "logs" }

local function within(low, high)
    return function(value)
        return value == value and value >= low and value <= high
    end
end

local function oneOf(...)
    local set = {}
    for _, name in ipairs({ ... }) do
        set[name] = true
    end
    return function(value)
        return set[value] == true
    end
end

---@param config table Config
---@param wrong fun(text: string)|nil
---@return table { features, rooms, pictures, avatars }
function RadioSettings.read(config, wrong)
    wrong = wrong or function() end

    local function pick(path, value, kind, usual, fits)
        if type(value) == kind and (not fits or fits(value)) then
            return kind == "number" and math.type(usual) == "integer" and math.floor(value) or value
        end
        if value ~= nil then
            wrong(("Config.%s is not what it should be, %s is used"):format(path, type(usual) == "table" and "the usual one" or tostring(usual)))
        end
        return usual
    end

    local given = pick("Features", config.Features, "table", {})
    local rooms, pictures = pick("Rooms", config.Rooms, "table", {}), pick("Pictures", config.Pictures, "table", {})
    local features = {}
    for _, name in ipairs(FEATURES) do
        features[name] = pick("Features." .. name, given[name], "boolean", true)
    end
    for name in pairs(given) do
        if features[name] == nil then
            wrong(("Config.Features.%s is no part of raven_radiolist"):format(tostring(name)))
        end
    end
    if not features.window then
        for _, name in ipairs(FEATURES) do
            features[name] = false
        end
    end
    if not features.avatars then
        features.phonePicture, features.ownPicture = false, false
    end

    local password, tries = pick("Rooms.password", rooms.password, "table", {}), pick("Rooms.tries", rooms.tries, "table", {})
    local shortest = pick("Rooms.password.min", password.min, "number", 1, within(1, 64))
    local empty = rooms.empty
    if empty ~= false then
        empty = pick("Rooms.empty", empty, "number", 60, within(1, 604800))
    end
    local jobs = rooms.jobs
    if type(jobs) ~= "table" and jobs ~= false then
        jobs = pick("Rooms.jobs", jobs, "boolean", true)
    end

    local function set(list)
        local out = {}
        for _, name in ipairs(list) do
            out[name] = true
        end
        return out
    end

    local out = {
        features = features,
        rooms = {
            min = pick("Rooms.min", rooms.min, "number", 1.0, within(0.01, 100000)),
            max = pick("Rooms.max", rooms.max, "number", 999.99, within(0.01, 100000)),
            decimals = pick("Rooms.decimals", rooms.decimals, "number", 2, within(0, 2)),
            numbers = pick("Rooms.numbers", rooms.numbers, "number", 1000000, within(100000, 2000000000)),
            most = pick("Rooms.most", rooms.most, "number", 200, within(1, 5000)),
            perPlayer = pick("Rooms.perPlayer", rooms.perPlayer, "number", 1, within(0, 5000)),
            empty = empty,
            owner = pick("Rooms.owner", rooms.owner, "string", "next", oneOf("next", "delete", "keep")),
            password = { min = shortest, max = pick("Rooms.password.max", password.max, "number", math.max(24, shortest), within(shortest, 64)) },
            jobs = type(jobs) == "table" and set(jobs) or jobs,
            notJobs = set(pick("Rooms.notJobs", rooms.notJobs, "table", { "unemployed" })),
            inside = pick("Rooms.inside", rooms.inside, "string", "allowed", oneOf("allowed", "inside", "everyone")),
            tries = {
                free = pick("Rooms.tries.free", tries.free, "number", 3, within(1, 1000)),
                wait = pick("Rooms.tries.wait", tries.wait, "number", 5, within(0, 86400)),
                longest = pick("Rooms.tries.longest", tries.longest, "number", 300, within(0, 86400)),
                forget = pick("Rooms.tries.forget", tries.forget, "number", 900, within(1, 86400)),
            },
            closeOnJoin = pick("Rooms.closeOnJoin", rooms.closeOnJoin, "boolean", false),
            talkEvery = pick("Rooms.talkEvery", rooms.talkEvery, "number", 500, within(100, 60000)),
        },
        pictures = {
            hosts = pick("Pictures.hosts", pictures.hosts, "table", {}),
            linkSize = pick("Pictures.linkSize", pictures.linkSize, "number", 4096, within(16, 32768)),
            timeout = pick("Pictures.timeout", pictures.timeout, "number", 8000, within(500, 60000)),
            atOnce = pick("Pictures.atOnce", pictures.atOnce, "number", 4, within(1, 64)),
            hourly = pick("Pictures.hourly", pictures.hourly, "number", 10, within(1, 1000)),
            side = pick("Pictures.side", pictures.side, "number", 192, within(32, 512)),
            size = pick("Pictures.size", pictures.size, "number", 32, within(4, 512)),
        },
        avatars = pick("Avatars", config.Avatars, "number", 12, within(1, 12)),
    }
    if out.rooms.max < out.rooms.min then
        wrong("Config.Rooms.max is lower than min, 999.99 is used")
        out.rooms.max = math.max(999.99, out.rooms.min)
    end
    return out
end

--@ Whether a player of this job can lock a room to it
---@param rooms table What read gave
---@return boolean
function RadioSettings.locks(rooms, job)
    if type(job) ~= "string" or rooms.notJobs[job] then
        return false
    end
    return rooms.jobs == true or type(rooms.jobs) == "table" and rooms.jobs[job] == true
end

--@ A password as it was typed, or nil when it can not be one
---@return string|nil
function RadioSettings.password(rooms, text)
    if type(text) ~= "string" or #text > 256 or text:find("%c") then
        return nil
    end
    local letters = utf8.len(text)
    return letters and letters >= rooms.password.min and letters <= rooms.password.max and text or nil
end

return RadioSettings
