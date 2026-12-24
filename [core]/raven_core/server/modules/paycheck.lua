local settings = Config.Paycheck or {}

if settings.Enabled == false then
    exports("setPaycheckPayer", function()
        return false, "off"
    end)
    exports("finishPaycheck", function()
        return false
    end)
    return
end

--@ Seconds until a paycheck that was taken over and never answered is asked for again
local PATIENCE <const> = 300

local defaults = settings.Default or {}
local rules = settings.Rules or {}
local afk = settings.Afk or {}
local trackers = {}
--@ Who pays instead of the core: { resource, run, gone }. run is nil while that resource is stopped
local payer = nil
--@ Paychecks somebody else pays right now: { [playerId] = { ticket, identifier, at, job, given } }
local asked = {}
local lastTicket = 0
local late = { paid = 0, total = 0 }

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

local function tell(xPlayer, money, jobName, given)
    if money <= 0 and not given then
        return
    end

    if settings.Notify ~= false then
        xPlayer.showNotification(TranslateCap(jobName == "unemployed" and "paycheck_help" or "paycheck_salary", ESX.Math.GroupDigits(money)))
    end

    TriggerEvent("esx:onPaycheck", xPlayer.source, money, jobName, given)
end

--@ The paycheck that was handed over stays in the metadata until it is answered, it is saved together with the money of the player.
--@ So it is asked for again after a crash or a restart, with the same since, and never paid by the core on top
---@param open table { since, money, job, grade, account, by = the resource it was handed to }
---@return string "core" the core pays | "none" nobody does | "theirs" finishPaycheck comes later or came already
local function ask(xPlayer, progress, open, given, again)
    if not payer then
        return "core"
    end

    if not payer.run then
        return payer.gone == "skip" and "none" or "core"
    end

    lastTicket = lastTicket + 1
    open.by = payer.resource
    asked[xPlayer.source] = { ticket = lastTicket, identifier = xPlayer.identifier, at = os.time(), job = open.job, given = given }
    progress.open = open

    local ok, answer = pcall(payer.run, {
        ticket = lastTicket,
        playerId = xPlayer.source,
        identifier = xPlayer.identifier,
        job = open.job,
        grade = open.grade,
        amount = open.money,
        account = open.account,
        since = open.since,
        again = again == true,
    })

    if not ok then
        Console.error("paycheck", "%s could not take over the paycheck of %s (id %s), it is asked again: %s", tostring(payer.resource), xPlayer.name, xPlayer.source, tostring(answer))
        return "theirs"
    end

    if answer == true then
        return "theirs"
    end

    asked[xPlayer.source] = nil
    progress.open = nil

    return answer == false and "none" or "core"
end

--@ A paycheck nobody answered yet
local function askAgain(xPlayer, progress, now)
    local open, waiting = progress.open, asked[xPlayer.source]

    if not payer or not payer.run or payer.resource ~= open.by then
        return 0
    elseif waiting and waiting.identifier == xPlayer.identifier and now - waiting.at < PATIENCE then
        return 0
    end

    if ask(xPlayer, progress, open, waiting and waiting.given, true) ~= "core" then
        return 0
    end

    xPlayer.addAccountMoney(open.account, open.money, "Paycheck")
    tell(xPlayer, open.money, open.job)

    return open.money
end

---@param playerId number
---@param ticket number
---@param amount number What the player got, 0 for nothing
---@return boolean known false for a ticket that was answered or is not there any more
exports("finishPaycheck", function(playerId, ticket, amount)
    local waiting = asked[playerId]
    local xPlayer = ESX.Players[playerId]

    if not waiting or waiting.ticket ~= ticket or not payer or payer.resource ~= GetInvokingResource() then
        return false
    end

    asked[playerId] = nil

    if not xPlayer or xPlayer.identifier ~= waiting.identifier then
        return false
    end

    local progress = xPlayer.metadata.paycheck

    if type(progress) == "table" then
        progress.open = nil
        Core.MarkPlayerDirty(playerId)
    end

    amount = math.max(0, math.floor(tonumber(amount) or 0))

    if amount > 0 then
        late.paid, late.total = late.paid + 1, late.total + amount
    end

    tell(xPlayer, amount, waiting.job, waiting.given)

    return true
end)

---@param run function|nil Called with every paycheck that has money in it. Returns true to pay it, false to have nobody pay it, nil to leave it to the core. Without it the core pays again
---@param options? { gone?: "pay"|"skip" } What the core does while the resource is stopped
---@return boolean ok, string|nil why "off" | "bad" | "taken"
exports("setPaycheckPayer", function(run, options)
    local resource = GetInvokingResource()

    if settings.OthersPay == false then
        return false, "off"
    end

    if run ~= nil and not ESX.IsFunctionReference(run) then
        return false, "bad"
    end

    if payer and payer.resource ~= resource and (payer.run or not run) then
        return false, "taken"
    end

    asked = {}
    payer = run and { resource = resource, run = run, gone = type(options) == "table" and options.gone == "skip" and "skip" or "pay" } or nil

    return true
end)

AddEventHandler("onResourceStop", function(resource)
    if payer and payer.resource == resource then
        payer.run = nil
        asked = {}
    end
end)

local function pay(xPlayer, job, rule, reward, hour, day, progress, since)
    local money = 0
    local given

    if inHours(reward.moneyHours, hour) then
        money = reward.money or tonumber(job.grade_salary) or 0
        money = math.floor(money * (1 + bonusRate(rule, hour, day)))
    end

    if reward.items and inHours(reward.itemHours, hour) then
        for itemName, count in pairs(reward.items) do
            if xPlayer.canCarryItem(itemName, count) and xPlayer.addInventoryItem(itemName, count) then
                given = given or {}
                given[itemName] = count
            end
        end
    end

    if money > 0 then
        local account = rule.account or defaults.account or "bank"
        local who = "core"

        --@ The resource it was handed to does not pay any more. Nobody can say whether it did, so it is not paid again
        if progress.open and payer and payer.resource ~= progress.open.by then
            progress.open = nil
        end

        --@ While that resource is stopped its open one stays, it is asked for again when the resource is back
        if not progress.open then
            who = ask(xPlayer, progress, { since = since, money = money, job = job.name, grade = job.grade, account = account }, given)
        elseif payer and payer.gone == "skip" then
            who = "none"
        end

        if who == "theirs" then
            return 0
        elseif who == "core" then
            xPlayer.addAccountMoney(account, money, "Paycheck")
        else
            money = 0
        end
    end

    tell(xPlayer, money, job.name, given)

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

    local progress = xPlayer.metadata.paycheck
    local settled = 0

    if type(progress) ~= "table" then
        progress = nil
    elseif progress.open then
        settled = askAgain(xPlayer, progress, now)
    end

    if not job or xPlayer.paycheck == false then
        return settled
    end

    local rule, reward = resolve(job)

    if not rule then
        return settled
    end

    if not progress or (settings.ResetOnJobChange ~= false and progress.job ~= job.name) then
        progress = { job = job.name, sec = 0, since = now, open = progress and progress.open }
        xPlayer.metadata.paycheck = progress
    end

    --@ Counted before since was written down. 0 stays the same after a crash, the time would not
    progress.since = progress.since or 0

    if job.onDuty == false and rule.duty ~= false then
        local rate = rule.offDutyRate or settings.OffDutyRate or 0

        if rate <= 0 then
            if settings.OffDutyResets then
                progress.sec = 0
            end

            return settled
        end

        elapsed = elapsed * rate
    end

    if afk.Enabled ~= false then
        local ped = GetPlayerPed(xPlayer.source)

        if ped == 0 then
            return settled
        end

        local coords = GetEntityCoords(ped)

        if not tracker.anchor or #(coords - tracker.anchor) > (afk.MinDistance or 3.0) then
            tracker.anchor = coords
            tracker.movedAt = now
        elseif now - tracker.movedAt > (afk.Minutes or 10) * 60 then
            if afk.SetOffDuty and job.onDuty ~= false then
                xPlayer.setDuty(false)
            end

            return settled
        end
    end

    local needed = (rule.interval or defaults.interval or 30) * 60
    progress.sec = (tonumber(progress.sec) or 0) + elapsed

    if progress.sec < needed then
        return settled
    end

    --@ This one waits until the one before is answered
    if progress.open and payer and payer.run and payer.resource == progress.open.by then
        progress.sec = needed
        return settled
    end

    local since = progress.since
    progress.sec = math.min(progress.sec - needed, needed)
    progress.since = now

    return settled + pay(xPlayer, job, rule, reward, hour, day, progress, since)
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

        paid, total = paid + late.paid, total + late.total
        late.paid, late.total = 0, 0

        if paid > 0 and settings.Log and ESX.DiscordLog then
            ESX.DiscordLog("Paycheck", "Paycheck", "green", ("%d players paid, %s in total"):format(paid, ESX.Math.GroupDigits(total)))
        end
    end
end)

AddEventHandler("playerDropped", function()
    trackers[source] = nil
    asked[source] = nil
end)
