BankClean = {}

--@ Once a day: old rows go, a few at a time, and every balance is compared with its history

local Clean, M = BankClean, BankMove
local REST <const> = 250
local PART <const> = 500
--@ Approvals, payrolls and schedules that are over
local OFFICE_DAYS <const> = 60
--@ An envelope can be open for 30 days, after that it can still be read for a while
local ENVELOPES_DAYS <const> = 60
local TELL_MOST <const> = 20
--@ Members whose time is over still show in the list for this long
local ENDED_DAYS <const> = 30

local function each(run)
    local total = 0
    while true do
        local count = run()
        if count <= 0 then
            return total
        end
        total = total + count
        Wait(REST)
    end
end

---@return integer rows, integer moves
function Clean.old()
    local batch, rows = math.max(100, math.min(5000, tonumber(Config.History.batch) or 1000)), 0
    local days = tonumber(Config.History.days)
    if days and days > 0 then
        local before = M.from(os.time() - math.floor(days * 86400))
        rows = each(function()
            return Config.DatabaseCleanHistory(before, batch)
        end)
    end
    local moves = each(function()
        return Config.DatabaseCleanMoves(M.from(os.time() - M.KEEP_DAYS * 86400), batch)
    end)
    each(function()
        return Config.DatabaseCleanEnvelopes(M.from(os.time() - ENVELOPES_DAYS * 86400), 500)
    end)
    each(function()
        return Config.DatabaseCleanOffice(M.from(os.time() - OFFICE_DAYS * 86400), 500)
    end)
    if days and days > 0 then
        each(function()
            return Config.DatabaseCleanLog(M.from(os.time() - math.floor(days * 86400)), batch)
        end)
    end
    local slips = BankAccounts.book.features.slipItem
    each(function()
        return slips and Config.DatabaseCleanSlips(os.time() - slips.days * 86400, 500) or 0
    end)
    Config.DatabaseCleanMembers(BankMembers.oldest(), os.time() - ENDED_DAYS * 86400)
    Config.DatabaseDropPending(nil, os.time() - 3600)
    return rows, moves
end

---@return integer wrong
function Clean.check()
    local after, wrong = 0, 0
    while after do
        local rows, last = Config.DatabaseWrong(after, PART)
        for _, row in ipairs(rows) do
            wrong = wrong + 1
            if wrong <= TELL_MOST then
                Console.error("balance", "account %s of %s has %s, its history says %s", tostring(row.number), row.owner, tostring(row.balance), tostring(row.sum))
                Config.FrameworkLog("Balance is wrong", ("%s of %s"):format(row.number, row.owner), row.owner, {
                    { name = "Balance", value = tostring(row.balance) },
                    { name = "History", value = tostring(row.sum) },
                }, { account = math.tointeger(row.number) })
            end
        end
        after = last
        Wait(REST)
    end
    return wrong
end

local function run()
    local began = GetGameTimer()
    local rows, moves = Clean.old()
    local wrong = Config.CheckBalances and Clean.check() or 0
    Console.save("clean", "%d old rows and %d old moves deleted, %d balances are wrong, %s", rows, moves, wrong, Console.time(GetGameTimer() - began))
end

local at <const> = RavenThings.clockOf(Config.History.at or "05:15")
if not at then
    Console.warning("config", "Config.History.at has to look like \"05:15\", 05:15 is used")
end

--@ Seconds until the next time of the day
local function untilNext()
    local now = os.date("*t")
    local minute = at or 315
    local left = minute * 60 - (now.hour * 3600 + now.min * 60 + now.sec)
    return left > 0 and left or left + 86400
end

CreateThread(function()
    while true do
        Wait(untilNext() * 1000)
        local ok, problem = pcall(run)
        if not ok then
            Console.error("clean", "old rows could not be deleted: %s", tostring(problem))
        end
        BankGangs.daily()
        Wait(60000)
    end
end)

return Clean
