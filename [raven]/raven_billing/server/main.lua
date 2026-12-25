--@ Starts everything, and listens to the framework

local Debtors, Payments, Payout, Court, Desk, Clean, People, Split = BillDebtors, BillPayments, BillPayout, BillCourt, BillDesk, BillClean, BillPeople, BillSplit
local Wire <const> = BillWire
local book <const> = Debtors.book
local features <const> = book.features

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    Debtors.join(tonumber(playerId))
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Desk.leave(playerId)
    Debtors.leave(playerId)
    local person = People.leave(playerId)
    if person then
        Payments.left(person)
    end
end)

AddEventHandler(Config.EventRoute.moneyAdded, function(playerId, account, amount)
    Debtors.income(playerId, account, amount)
    Desk.money(playerId)
end)

AddEventHandler(Config.EventRoute.moneySet, function(playerId, account, amount)
    Debtors.income(playerId, account, amount)
    Desk.money(playerId)
end)

AddEventHandler(Config.EventRoute.moneyRemoved, function(playerId)
    Desk.money(playerId)
end)

for _, name in ipairs({ Config.EventRoute.serverSetJob, Config.EventRoute.serverSetDuty }) do
    AddEventHandler(name, function(playerId)
        Desk.job(tonumber(playerId))
    end)
end

if features.guard and features.guard.hand then
    if Config.FrameworkGuard then
        Config.FrameworkGuard("keepsDebt")
    else
        Console.warning("config", "config.framework.server.lua is older than 1.2.0 and has no FrameworkGuard, so guard.hand does nothing")
    end
end

--@ When the core could not be asked before, cash that is handed to somebody at least does not buy any time
if features.guard and features.guard.given then
    AddEventHandler(Config.EventRoute.itemGiven, function(playerId, targetId, kind, account, amount)
        local debtor = Debtors.of(playerId)
        if not debtor or kind ~= "item_account" or account ~= book.names.money and account ~= book.names.bank then
            return
        end
        local player, debt = Config.FrameworkPlayer(playerId), Debtors.debt(debtor)
        if not player or Split.mayLeave(player.money(book.names.money) + player.money(book.names.bank), 0, debt) then
            return
        end
        if Debtors.now(debtor) > 0 then
            Config.FrameworkNotify(playerId, "given_due", "error")
        end
        local target = Config.FrameworkPlayer(targetId)
        Config.FrameworkLog("Money given away", ("%s, %s"):format(debtor.person.name, debtor.person.identifier), playerId, {
            { name = "To", value = target and target.identifier or tostring(targetId) },
            { name = "Amount", value = Config.Currency .. tostring(amount) },
            { name = "Owes", value = Config.Currency .. debt },
        }, { amount = tonumber(amount), owed = debt, target = target and target.identifier })
    end)
end

if features.items and type(Config.Items) == "table" then
    for window, names in pairs(Config.Items) do
        for _, name in ipairs(Wire.WINDOWS[window] and RavenThings.listOf(names) or {}) do
            Config.FrameworkUsable(name, function(playerId)
                CreateThread(function()
                    Desk.open(playerId, Wire.WINDOWS[window])
                end)
            end)
        end
    end
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and Debtors.ready() then
        Citizen.CreateThreadNow(Debtors.save)
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", function()
    if Debtors.ready() then
        CreateThread(Debtors.save)
    end
end)

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    Payments.start(Config.DatabaseLast())
    Console.loaded(#book.agencies, "agencies")
    for _, playerId in ipairs(GetPlayers()) do
        Debtors.join(tonumber(playerId))
    end
    Debtors.start()
    Payments.run()
    Payout.start()
    Court.start()
    Clean.start()
end)
