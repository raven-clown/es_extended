BillPayout = {}

--@ Money that waited long enough goes on to the account of its agency

local Payout, Debtors, Payments, People = BillPayout, BillDebtors, BillPayments, BillPeople

local book <const> = Debtors.book
local hold <const> = book.features.hold
local HOURS <const> = hold and hold.hours or 0
--@ Seconds between two looks. Without the wait an agency has its money soon
local EVERY <const> = hold and 300 or 30

---@return integer payouts
function Payout.work()
    local before, count = os.time() - HOURS * 3600, 0
    for _, row in ipairs(Config.DatabaseHeld(before)) do
        local agency = book.agency(row.agency)
        --@ An agency that is not in the config any more keeps its money here until it is back
        if row.agency == "" or agency and agency.account == "" then
            Config.DatabaseVanish(row.agency, before)
        elseif agency then
            local ok, there = pcall(Config.Bank.has, agency.account)
            if ok and there then
                local amount = People.locks.run({ "agency:" .. row.agency }, Payments.payout, row.agency, agency.account, before)
                if amount and amount > 0 then
                    count = count + 1
                    Config.FrameworkLog("Paid to agency", agency.label, nil, {
                        { name = "Account", value = agency.account },
                        { name = "Amount", value = Config.Currency .. amount },
                    }, { agency = row.agency, amount = amount })
                end
            end
        end
    end
    return count
end

function Payout.start()
    CreateThread(function()
        while true do
            Wait(EVERY * 1000)
            local ok, problem = pcall(Payout.work)
            if not ok then
                Console.error("payout", "money for the agencies waits: %s", tostring(problem))
            end
        end
    end)
end

return Payout
