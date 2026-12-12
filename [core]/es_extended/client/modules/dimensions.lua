local settings = Config.Dimensions or {}

if settings.Enabled == false then
    return
end

local bucket, name = 0, "main"
local overflow = (Config.Spawn or {}).Overflow or {}
local overflowRange <const> = overflow.Range or { 20000, 20099 }

local function nameOf(value)
    local lookup = (overflow.Enabled ~= false and value >= overflowRange[1] and value <= overflowRange[2]) and 0 or value

    for dimensionName, dimension in pairs(settings.List or {}) do
        if (dimension.bucket or (not dimension.instanced and 0)) == lookup then
            return dimensionName
        end
    end

    return lookup == 0 and "main" or nil
end

ESX.SecureNetEvent("esx:dimensionChanged", function(newBucket, newName)
    bucket, name = newBucket, newName or nameOf(newBucket)
end)

local function readState(value)
    if type(value) == "number" and value ~= bucket then
        bucket, name = value, nameOf(value)
    end
end

AddStateBagChangeHandler("dim", ("player:%s"):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    readState(value)
end)

AddEventHandler("esx:playerLoaded", function()
    readState(LocalPlayer.state.dim)
end)

exports("getDimension", function()
    return bucket, name
end)

local portals = settings.Portals or {}

if #portals == 0 then
    return
end

CreateThread(function()
    local lastUse = 0
    local inside = {}

    while true do
        local sleep = 1000
        local coords = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()

        for i = 1, #portals do
            local portal = portals[i]
            local distance = #(coords - portal.coords)
            local radius = portal.radius or 2.0

            if (not portal.from or portal.from == name) and distance <= radius + 25.0 then
                sleep = math.min(sleep, distance <= radius and (portal.key and 0 or 200) or 300)

                if distance <= radius then
                    if portal.key then
                        if portal.label then
                            ESX.ShowHelpNotification(portal.label, true)
                        end

                        if IsControlJustReleased(0, portal.key) and now - lastUse > 1500 then
                            lastUse = now
                            TriggerServerEvent("esx:dimension:portal", portal.id)
                        end
                    elseif not inside[i] and now - lastUse > 1500 then
                        inside[i] = true
                        lastUse = now
                        TriggerServerEvent("esx:dimension:portal", portal.id)
                    end
                else
                    inside[i] = nil
                end
            else
                inside[i] = nil
            end
        end

        Wait(sleep)
    end
end)
