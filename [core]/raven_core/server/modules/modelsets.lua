local settings <const> = Config.AntiCheat or {}
local entities <const> = settings.Entities or {}

---@return table? models [hash, signed and unsigned] = name of the set, nil when no set is on
local function read()
    local models = {}
    local sets = entities.BlockedSets or {}

    if type(sets) ~= "table" then
        Console.warning("anticheat", "Entities.BlockedSets is a list like { hugeVehicles = true }, nothing is blocked")
        return nil
    end

    for name, on in pairs(sets) do
        local set = (Config.ModelSets or {})[name]

        if on and type(set) ~= "table" then
            Console.warning("anticheat", "Entities.BlockedSets.%s is not in Config.ModelSets", tostring(name))
        elseif on then
            for _, model in pairs(set) do
                local hash = type(model) == "string" and joaat(model) or math.tointeger(model)

                if hash then
                    hash = hash & 0xFFFFFFFF
                    models[hash] = name
                    models[hash > 0x7FFFFFFF and hash - 0x100000000 or hash] = name
                else
                    Console.warning("anticheat", "Config.ModelSets.%s has %s, which is no model", name, tostring(model))
                end
            end
        end
    end

    return next(models) and models or nil
end

if settings.Enabled ~= false and entities.Enabled ~= false then
    Core.BlockedSetModels = read()
end
