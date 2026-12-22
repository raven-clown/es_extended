RavenSound = {}

--@ What a script calls a sound becomes one the game or the page can play

local number, cut, sorted = RavenNote.number, RavenNote.cut, RavenNote.sorted

---@param config table
---@return table
function RavenSound.new(config)
    local list = type(config.SoundList) == "table" and config.SoundList or {}
    local names, places = sorted(list), {}
    for i = 1, #names do
        places[names[i]] = i
    end

    local self = {}

    --@ A name from the config travels as its number
    function self.pack(sound)
        return places[sound] or sound
    end

    local function volume(value, fallback)
        return math.min(1.0, math.max(0.0, number(value) or number(fallback) or 1.0))
    end

    ---@param sound string | number | table A name of Config.SoundList, a file, or an entry like the ones in that list
    ---@param options? table { volume, loop, id, coords, distance }
    ---@return table? sound nil when there is no such sound
    function self.read(sound, options)
        local from = sound
        if type(sound) == "number" then
            from = list[names[sound]]
        elseif type(sound) == "string" then
            from = list[sound] or sound:find(".", 1, true) and { file = sound } or nil
        end
        if type(from) ~= "table" then
            return nil
        end
        options = type(options) == "table" and options or {}
        local file = cut(from.file, 300)
        if not file and not (type(from.name) == "string" and type(from.set) == "string") then
            return nil
        end
        --@ A name alone is a file in the folder sounds
        if file and not file:find("^%a+://") then
            file = "../sounds/" .. file:gsub("^/+", "")
        end
        local at, coords = options.coords or from.coords, nil
        if at ~= nil then
            local ok, x, y, z = pcall(function()
                return number(at.x), number(at.y), number(at.z)
            end)
            coords = ok and x and y and z and { x = x, y = y, z = z } or nil
        end
        local loop = options.loop
        if loop == nil then
            loop = from.loop
        end
        return {
            id = cut(options.id, 64),
            file = file,
            name = not file and from.name or nil,
            set = not file and from.set or nil,
            volume = file and volume(options.volume, from.volume or 0.5) * volume(config.SoundVolume, 1.0) or nil,
            loop = loop and loop ~= 0 and true or false,
            coords = coords,
            distance = coords and math.max(1.0, number(options.distance) or number(from.distance) or number(config.SoundDistance) or 20.0) or nil,
        }
    end

    --@ How loud a file is for somebody standing at x, y, z
    function self.heard(one, x, y, z)
        if not one.coords then
            return one.volume
        end
        local dx, dy, dz = one.coords.x - x, one.coords.y - y, one.coords.z - z
        local near = math.max(0.0, 1.0 - math.sqrt(dx * dx + dy * dy + dz * dz) / one.distance)
        return math.floor(one.volume * near * near * 100 + 0.5) / 100
    end

    return self
end

return RavenSound
