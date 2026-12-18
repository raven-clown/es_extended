local settings = Config.Duty or {}
local jobs = settings.Enabled ~= false and settings.Jobs or {}
local cooldown <const> = math.max(0, settings.Cooldown or 30) * 1000
local lastToggle = {}
local watched = false

local function nearZone(playerId, rule, radius)
    if type(rule) ~= "table" or not rule.zones then
        return true
    end

    local ped = GetPlayerPed(playerId)

    if ped == 0 then
        return false
    end

    local coords = GetEntityCoords(ped)

    for i = 1, #rule.zones do
        if #(coords - rule.zones[i]) <= radius then
            return true
        end
    end

    return false
end

for _, rule in pairs(jobs) do
    if type(rule) == "table" and rule.zones and rule.leaveDistance then
        watched = true
    end
end

if settings.Command then
    ESX.RegisterCommand(settings.Command, "user", function(xPlayer)
        if not xPlayer then
            return
        end

        local rule = jobs[xPlayer.job.name]

        if not rule then
            return xPlayer.showNotification(TranslateCap("duty_unavailable"))
        end

        local now = GetGameTimer()

        if (lastToggle[xPlayer.source] or 0) > now then
            return xPlayer.showNotification(TranslateCap("duty_cooldown"))
        end

        if not nearZone(xPlayer.source, rule, type(rule) == "table" and rule.radius or 15.0) then
            return xPlayer.showNotification(TranslateCap("duty_zone"))
        end

        lastToggle[xPlayer.source] = now + cooldown

        local onDuty = xPlayer.job.onDuty == false
        xPlayer.setDuty(onDuty)
        xPlayer.showNotification(TranslateCap(onDuty and "duty_on" or "duty_off"))
    end, false, { help = TranslateCap("command_duty") })
end

if watched then
    CreateThread(function()
        while true do
            Wait(15000)

            for jobName, rule in pairs(jobs) do
                local players = type(rule) == "table" and rule.zones and rule.leaveDistance and Core.playersByJob[jobName]

                if players then
                    local leaving = {}

                    for playerId, xPlayer in pairs(players) do
                        if xPlayer.job.onDuty ~= false and not nearZone(playerId, rule, rule.leaveDistance) then
                            leaving[#leaving + 1] = xPlayer
                        end
                    end

                    for i = 1, #leaving do
                        leaving[i].setDuty(false)
                        leaving[i].showNotification(TranslateCap("duty_off"))
                    end
                end
            end
        end
    end)
end

AddEventHandler("playerDropped", function()
    lastToggle[source] = nil
end)
