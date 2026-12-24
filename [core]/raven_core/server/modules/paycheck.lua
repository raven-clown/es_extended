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
--@ Paychecks of one player that wait for an answer
local OPEN_MOST <const> = 100

local defaults = settings.Default or {}
local rules = settings.Rules or {}
local afk = settings.Afk or {}
local trackers = {}
--@ Who pays instead of the core: { resource, run, gone }. run is nil while that resource is stopped
local payer = nil
--@ Every resource that answers for what it took, also when it takes no new ones: { [resource] = the same as payer }
local payers = {}
--@ Paychecks somebody else pays right now: { [playerId] = { identifier, list = { [since] = { ticket, at, job, given, payer } } } }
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

local function waitingOf(xPlayer)
    local mine = asked[xPlayer.source]

    if not mine or mine.identifier ~= xPlayer.identifier then
        mine = { identifier = xPlayer.identifier, list = {} }
        asked[xPlayer.source] = mine
    end

    return mine.list
end

local function forget(progress, since)
    local left = {}

    for _, open in ipairs(progress.open or {}) do
        if open.since ~= since then
            left[#left + 1] = open
        end
    end

    progress.open = #left > 0 and left or nil
end

---@param by table One of payers
---@param open table { since, money, job, grade, account, by = the resource it was handed to, at = when }
---@return string "core" the core pays | "none" nobody does | "theirs" finishPaycheck comes later or came already
local function ask(by, xPlayer, progress, open, given, again)
    local waiting = waitingOf(xPlayer)
    lastTicket = lastTicket + 1
    waiting[open.since] = { ticket = lastTicket, at = os.time(), job = open.job, given = given, payer = by }

    local ok, answer = pcall(by.run, {
        ticket = lastTicket,
        playerId = xPlayer.source,
        identifier = xPlayer.identifier,
        job = open.job,
        grade = open.grade,
        amount = open.money,
        account = open.account,
        since = open.since,
        at = open.at,
        again = again == true,
    })

    if not ok then
        Console.error("paycheck", "%s could not take over the paycheck of %s (id %s), it is asked again: %s", tostring(by.resource), xPlayer.name, xPlayer.source, tostring(answer))
        return "theirs"
    end

    if answer == true then
        return "theirs"
    end

    waiting[open.since] = nil
    forget(progress, open.since)

    return answer == false and "none" or "core"
end

--@ Paychecks nobody answered yet
local function askAgain(xPlayer, progress, now)
    local waiting, paid = waitingOf(xPlayer), 0

    for _, open in ipairs(progress.open) do
        local by, before = payers[open.by], waiting[open.since]

        if by and by.run and not (before and before.payer == by and now - before.at < PATIENCE) then
            if ask(by, xPlayer, progress, open, before and before.given, true) == "core" then
                xPlayer.addAccountMoney(open.account, open.money, "Paycheck")
                tell(xPlayer, open.money, open.job)
                paid = paid + open.money
            end
        end
    end

    return paid
end

--@ A new paycheck, for whoever pays now. What was handed over stays in the metadata until it is answered, and that is saved together
--@ with the money of the player. So it is asked for again after a crash or a restart, and never paid by the core on top
---@return string who The same as ask
local function handOver(xPlayer, progress, open, given)
    if not payer then
        return "core"
    end

    local full = progress.open and #progress.open >= OPEN_MOST

    if full then
        Console.error("paycheck", "%s did not answer %d paychecks of %s (id %s), it gets no more of them", tostring(payer.resource), OPEN_MOST, xPlayer.name, xPlayer.source)
    end

    if full or not payer.run then
        return payer.gone == "skip" and "none" or "core"
    end

    open.by, open.at = payer.resource, os.time()
    progress.open = progress.open or {}
    progress.open[#progress.open + 1] = open

    return ask(payer, xPlayer, progress, open, given, false)
end

---@param playerId number
---@param ticket number
---@param amount number What the player got, 0 for nothing
---@return boolean known false for a ticket that was answered or is not there any more
exports("finishPaycheck", function(playerId, ticket, amount)
    local mine, xPlayer = asked[playerId], ESX.Players[playerId]
    local resource = GetInvokingResource()

    if not mine or not xPlayer or xPlayer.identifier ~= mine.identifier then
        return false
    end

    local since, waiting

    for key, entry in pairs(mine.list) do
        if entry.ticket == ticket and entry.payer.resource == resource then
            since, waiting = key, entry
            break
        end
    end

    if not waiting then
        return false
    end

    mine.list[since] = nil

    local progress = xPlayer.metadata.paycheck

    if type(progress) == "table" then
        forget(progress, since)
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
---@param options? { gone?: "pay"|"skip", finish?: boolean } gone is what the core does while the resource is stopped. With finish it is only asked
---again for what it took earlier and did not answer, new ones stay with the core or with whoever pays now
---@return boolean ok, string|nil why "off" | "bad" | "taken". With "off" and "taken" it is still asked for what it took earlier
exports("setPaycheckPayer", function(run, options)
    local resource = GetInvokingResource()

    if run ~= nil and not ESX.IsFunctionReference(run) then
        return false, "bad"
    end

    options = type(options) == "table" and options or {}

    local record = run and { resource = resource, run = run, gone = options.gone == "skip" and "skip" or "pay" } or nil
    payers[resource] = record

    if payer and payer.resource == resource then
        payer = nil
    end

    if options.finish or not run then
        return true
    end

    if settings.OthersPay == false then
        return false, "off"
    end

    if payer and payer.run then
        return false, "taken"
    end

    payer = record

    return true
end)

AddEventHandler("onResourceStop", function(resource)
    if payers[resource] then
        payers[resource].run = nil
    end
end)

local function pay(xPlayer, job, rule, reward, hour, day, progress, since)
    local money = 0
    local given

    if inHours(reward.moneyHours, hour) then
        money = reward.money or tonumber(job.grade_salary) or 0
        money = math.floor(money * (1 + bonusRate(rule, hour, day)))
    end

    local account = rule.account or defaults.account or "bank"
    local others = payer ~= nil

    if money > 0 and not others then
        xPlayer.addAccountMoney(account, money, "Paycheck")
    end

    if reward.items and inHours(reward.itemHours, hour) then
        for itemName, count in pairs(reward.items) do
            if xPlayer.canCarryItem(itemName, count) and xPlayer.addInventoryItem(itemName, count) then
                given = given or {}
                given[itemName] = count
            end
        end
    end

    if money > 0 and others then
        local who = handOver(xPlayer, progress, { since = since, money = money, job = job.name, grade = job.grade, account = account }, given)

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
