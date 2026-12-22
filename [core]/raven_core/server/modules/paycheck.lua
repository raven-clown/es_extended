local settings = Config.Paycheck or {}

if settings.Enabled == false then
    return
end

local defaults = settings.Default or {}
local rules = settings.Rules or {}
local afk = settings.Afk or {}
local trackers = {}

local function inHours(window, hour)
    if not window then
        return true
    end

    if window.from < window.to then
        return hour >= window.from and hour < window.to
    end

    return hour >= window.from or hour < window.to
end

local function bonusRate(rule, hour, day)
    if not rule.bonus then
        return 0
    end

    for i = 1, #rule.bonus do
        local entry = rule.bonus[i]

        if inHours(entry, hour) then
            for j = 1, #entry.days do
                if entry.days[j] == day then
                    return entry.rate or 0
                end
            end
        end
    end

    return 0
end

local function resolve(job)
    local rule = rules[job.name]

    if rule == false then
        return nil
    end

    if not rule then
        if defaults.useJobSalary == false then
            return nil
        end

        return defaults, defaults
    end

    return rule, rule.grades and rule.grades[job.grade] or rule.default or defaults
end

local function pay(xPlayer, job, rule, reward, hour, day)
    local money = 0
    local given

    if inHours(reward.moneyHours, hour) then
        money = reward.money or tonumber(job.grade_salary) or 0
        money = math.floor(money * (1 + bonusRate(rule, hour, day)))

        if money > 0 then
            xPlayer.addAccountMoney(rule.account or defaults.account or "bank", money, "Paycheck")
        end
    end

    if reward.items and inHours(reward.itemHours, hour) then
        for itemName, count in pairs(reward.items) do
            if xPlayer.canCarryItem(itemName, count) and xPlayer.addInventoryItem(itemName, count) then
                given = given or {}
                given[itemName] = count
            end
        end
    end

    if money <= 0 and not given then
        return 0
    end

    if settings.Notify ~= false then
        xPlayer.showNotification(TranslateCap(job.name == "unemployed" and "paycheck_help" or "paycheck_salary", ESX.Math.GroupDigits(money)))
    end

    TriggerEvent("esx:onPaycheck", xPlayer.source, money, job.name, given)

    return money
end

local function tick(xPlayer, now, hour, day)
    local job = xPlayer.job
    local tracker = trackers[xPlayer.source]

    if not tracker then
        tracker = { at = now, movedAt = now }
        trackers[xPlayer.source] = tracker
        return 0
    end

    local elapsed = math.min(now - tracker.at, (settings.TickInterval or 60) * 2)
    tracker.at = now

    if not job or xPlayer.paycheck == false then
        return 0
    end

    local rule, reward = resolve(job)

    if not rule then
        return 0
    end

    local progress = xPlayer.metadata.paycheck

    if type(progress) ~= "table" or (settings.ResetOnJobChange ~= false and progress.job ~= job.name) then
        progress = { job = job.name, sec = 0 }
        xPlayer.metadata.paycheck = progress
    end

    if job.onDuty == false and rule.duty ~= false then
        local rate = rule.offDutyRate or settings.OffDutyRate or 0

        if rate <= 0 then
            if settings.OffDutyResets then
                progress.sec = 0
            end

            return 0
        end

        elapsed = elapsed * rate
    end

    if afk.Enabled ~= false then
        local ped = GetPlayerPed(xPlayer.source)

        if ped == 0 then
            return 0
        end

        local coords = GetEntityCoords(ped)

        if not tracker.anchor or #(coords - tracker.anchor) > (afk.MinDistance or 3.0) then
            tracker.anchor = coords
            tracker.movedAt = now
        elseif now - tracker.movedAt > (afk.Minutes or 10) * 60 then
            if afk.SetOffDuty and job.onDuty ~= false then
                xPlayer.setDuty(false)
            end

            return 0
        end
    end

    local needed = (rule.interval or defaults.interval or 30) * 60
    progress.sec = (tonumber(progress.sec) or 0) + elapsed

    if progress.sec < needed then
        return 0
    end

    progress.sec = math.min(progress.sec - needed, needed)

    return pay(xPlayer, job, rule, reward, hour, day)
end

CreateThread(function()
    local interval <const> = math.max(5, settings.TickInterval or 60) * 1000
    local slice <const> = math.max(1, settings.Slice or 100)
    local ids = {}

    while true do
        Wait(interval)

        local count = 0

        for playerId in pairs(ESX.Players) do
            count = count + 1
            ids[count] = playerId
        end

        for i = count + 1, #ids do
            ids[i] = nil
        end

        local hour = tonumber(os.date("%H"))
        local day = tonumber(os.date("%w"))
        local paid, total = 0, 0

        if day == 0 then
            day = 7
        end

        for i = 1, count do
            local xPlayer = ESX.Players[ids[i]]

            if xPlayer then
                local ok, money = xpcall(tick, debug.traceback, xPlayer, os.time(), hour, day)

                if not ok then
                    Console.error("paycheck", "%s (id %s) could not be paid: %s", xPlayer.name, ids[i], tostring(money))
                elseif money > 0 then
                    paid, total = paid + 1, total + money
                end
            end

            if i % slice == 0 then
                Wait(0)
            end
        end

        if paid > 0 and settings.Log and ESX.DiscordLog then
            ESX.DiscordLog("Paycheck", "Paycheck", "green", ("%d players paid, %s in total"):format(paid, ESX.Math.GroupDigits(total)))
        end
    end
end)

AddEventHandler("playerDropped", function()
    trackers[source] = nil
end)
