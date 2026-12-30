GardenSetup = {}

local Setup = GardenSetup

--@ The config, read and checked once
Setup.settings = GardenSettings.read(Config, function(text, ...)
    Console.warning("config", text, ...)
end)
Setup.features = Setup.settings.features

--@ Everything a player needs an item for, so a missing one is told at the start and not when somebody tries
---@return string[]
function Setup.items()
    local settings, out, seen = Setup.settings, {}, {}
    local function add(name)
        if name and not seen[name] then
            seen[name], out[#out + 1] = true, name
        end
    end
    for _, kind in ipairs(settings.kinds) do
        add(kind.seed)
        for _, entry in ipairs(kind.harvest) do
            add(entry.item)
        end
    end
    for _, food in ipairs(settings.foods) do
        add(food.item)
    end
    for uses = 0, settings.can.most do
        add(settings.can.items[uses])
    end
    table.sort(out)
    return out
end

---@return table|nil { x, y, z } where the server sees the player
function Setup.where(playerId)
    local ped = GetPlayerPed(playerId)
    return ped and ped ~= 0 and GetEntityCoords(ped) or nil
end

function Setup.gap(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end
