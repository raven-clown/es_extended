StealDebug = {}

--@ With Config.Debug: areas and blocked zones on the map, and a sphere around every place close by

local FAR <const> = 60.0
local circles = {}

local function circle(zone, color)
    local blip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
    SetBlipColour(blip, color)
    SetBlipAlpha(blip, 80)
    circles[#circles + 1] = blip
end

function StealDebug.start(jobs)
    if Config.Debug ~= true then
        return
    end
    for _, job in ipairs(jobs) do
        for _, zone in ipairs(job.area or {}) do
            circle(zone, 2)
        end
        for _, zone in ipairs(job.blocks or {}) do
            circle(zone, 1)
        end
    end
    CreateThread(function()
        while true do
            local me = GetEntityCoords(PlayerPedId())
            for _, job in ipairs(jobs) do
                for _, point in ipairs(job.points) do
                    if #(me - point.coords) < FAR then
                        local size = point.radius * 2
                        DrawMarker(28, point.coords.x, point.coords.y, point.coords.z + job.height, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                            point.radius, point.radius, size / 2, 10, 175, 251, 70, false, false, 2, false, nil, nil, false)
                    end
                end
            end
            Wait(0)
        end
    end)
end

--@ Written so it can be copied into a config
function StealDebug.tell(job, entity, coords)
    if Config.Debug == true then
        print(("%s: %s at vector3(%.2f, %.2f, %.2f), heading %.1f"):format(job.name, GetEntityModel(entity), coords.x, coords.y, coords.z,
            GetEntityHeading(entity)))
    end
end

function StealDebug.stop()
    for i = 1, #circles do
        RemoveBlip(circles[i])
    end
    circles = {}
end
