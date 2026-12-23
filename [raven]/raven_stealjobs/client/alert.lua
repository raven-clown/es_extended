StealAlert = {}

--@ What an officer sees of a theft: a message with the street, and a blip for a while

local Alert = StealAlert
local BLIP <const> = { sprite = 161, color = 1, scale = 1.0, seconds = 60, radius = 0.0, route = false }
local blips = {}

local function streetOf(coords)
    local street, crossing = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local name = GetStreetNameFromHashKey(street)
    if crossing and crossing ~= 0 then
        return name .. " / " .. GetStreetNameFromHashKey(crossing)
    end
    return name
end

local function mark(coords, look, text)
    local function part(key)
        if type(look) == "table" and look[key] ~= nil then
            return look[key]
        end
        local usual = type(Config.AlertBlip) == "table" and Config.AlertBlip[key]
        return usual ~= nil and usual ~= false and usual or BLIP[key]
    end
    local mine = { AddBlipForCoord(coords.x, coords.y, coords.z) }
    SetBlipSprite(mine[1], part("sprite"))
    SetBlipColour(mine[1], part("color"))
    SetBlipScale(mine[1], part("scale") + 0.0)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandSetBlipName(mine[1])
    if part("route") then
        SetBlipRoute(mine[1], true)
    end
    if part("radius") > 0 then
        mine[2] = AddBlipForRadius(coords.x, coords.y, coords.z, part("radius") + 0.0)
        SetBlipColour(mine[2], part("color"))
        SetBlipAlpha(mine[2], 90)
    end
    blips[mine] = true
    SetTimeout(math.floor(part("seconds") * 1000), function()
        Alert.remove(mine)
    end)
end

function Alert.remove(mine)
    if not blips[mine] then
        return
    end
    blips[mine] = nil
    for _, blip in ipairs(mine) do
        RemoveBlip(blip)
    end
end

function Alert.show(job, coords)
    local alert = job.alert
    if not alert then
        return
    end
    local text = alert.text or Config.Locale.alert:format(job.label, streetOf(coords))
    if RavenHooks.ask("Alert", false, text, coords, alert) == true then
        return
    end
    Config.Hooks.Notify(text, "error", "alert")
    if alert.blip ~= false and Config.AlertBlip ~= false then
        mark(coords, alert.blip, job.label)
    end
end

function Alert.clear()
    for mine in pairs(blips) do
        Alert.remove(mine)
    end
end
