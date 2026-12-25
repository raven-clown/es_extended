BillClean = {}

--@ Once a day bills that are over for long go, a few at a time

local Clean, M = BillClean, RavenMarks
local REST <const> = 250
--@ A finished payment is only needed while somebody could ask what became of it
local PAYMENTS_DAYS <const> = 30

local batch <const> = math.max(100, math.min(5000, math.tointeger(Config.History.batch) or 1000))
local days <const> = tonumber(Config.History.days) or 0

local function each(run)
    local total = 0
    while true do
        local count = run()
        total = total + count
        if count < 1 then
            return total
        end
        Wait(REST)
    end
end

---@return integer bills, integer payments
function Clean.old()
    local bills = 0
    if days > 0 then
        local before = os.time() - math.floor(days * 86400)
        bills = each(function()
            return Config.DatabaseCleanBills(before, batch)
        end)
    end
    return bills, each(function()
        return Config.DatabaseCleanPayments(M.from(os.time() - PAYMENTS_DAYS * 86400), batch)
    end)
end

local at <const> = RavenThings.clockOf(Config.History.at or "05:30")
if not at then
    Console.warning("config", "Config.History.at has to look like \"05:30\", 05:30 is used")
end

--@ Seconds until the next time of the day
local function untilNext()
    local now = os.date("*t")
    local left = (at or 330) * 60 - (now.hour * 3600 + now.min * 60 + now.sec)
    return left > 0 and left or left + 86400
end

function Clean.start()
    CreateThread(function()
        while true do
            Wait(untilNext() * 1000)
            local began = GetGameTimer()
            local ok, bills, payments = pcall(Clean.old)
            if ok then
                Console.save("clean", "%d old bills and %d old payments deleted, %s", bills, payments, Console.time(GetGameTimer() - began))
            else
                Console.error("clean", "old bills could not be deleted: %s", tostring(bills))
            end
            Wait(60000)
        end
    end)
end

return Clean
