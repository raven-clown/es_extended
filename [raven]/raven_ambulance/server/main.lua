--@ Starts everything, and listens to the framework and to the players

local Down, Medics, Modes, Cases, Fees, Calls, Treat, Desk = MedicDown, MedicMedics, MedicModes, MedicCases, MedicFees, MedicCalls, MedicTreat, MedicDesk
local Blacklist, Records, Dispatch, Board = MedicBlacklist, MedicRecords, MedicDispatch, MedicBoard
local Wire = MedicWire
local features <const> = Medics.book.features

local function answer(playerId, ok, why, value)
    if not ok and why and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why, "error", value)
    end
end

RegisterNetEvent(Config.EventRoute.playerDeath, function(data)
    local playerId = tonumber(source)
    if playerId and playerId > 0 then
        Down.hint(playerId, data)
    end
end)

--@ { [playerId] = true } who came before the tables were read
local early = {}

---@param started boolean|nil they were here before this resource
local function join(playerId, started)
    playerId = tonumber(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    Medics.look(playerId)
    if Cases.ready() then
        Fees.join(player.identifier)
        CreateThread(function()
            Down.join(playerId, started)
        end)
    else
        early[playerId] = true
    end
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    join(playerId)
end)

for _, name in ipairs({ Config.EventRoute.serverSetJob, Config.EventRoute.serverSetDuty }) do
    AddEventHandler(name, function(playerId)
        Medics.look(tonumber(playerId))
    end)
end

--@ They are still in memory when the framework says that they leave
AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    early[playerId] = nil
    Treat.leave(playerId)
    Desk.leave(playerId)
    Down.leave(playerId)
    Modes.leave(playerId)
    Medics.leave(playerId)
    Board.close(playerId)
end)

Medics.onChange(function(_, _, count)
    Down.medicsChanged(count)
end)

--@ The client is ready. Nothing in it is believed, it only gets what it should see
Config.FrameworkEvent("raven_ambulance:hello", function(playerId)
    local down = Down.of(playerId)
    if down then
        down.near, down.teamKey = nil, nil
        Dispatch.helloPatient(playerId)
        Down.show(playerId)
    end
    if Medics.is(playerId) then
        Calls.showAll(playerId)
        Dispatch.hello(playerId)
    end
end, true)

if features.dispatch or features.history or features.stats or features.blacklist then
    Config.FrameworkEvent("raven_ambulance:dispatch", function(playerId, code, a, b)
        answer(playerId, Board.run(playerId, code, a, b))
    end)

    --@ token comes back with the answer, false when there is none
    Config.FrameworkEvent("raven_ambulance:page", function(playerId, token, code, options)
        local ok, page, why = pcall(Board.page, playerId, code, options)
        if not ok then
            Console.warning("dispatch", "a page could not be read: %s", tostring(page))
            page, why = nil, "not_now"
        end
        answer(playerId, page ~= nil, why)
        TriggerClientEvent("raven_ambulance:paged", playerId, math.tointeger(token) or 0, page or false)
    end, false, Blacklist.REASON * 4)
end

Config.FrameworkEvent("raven_ambulance:risen", function(playerId)
    Down.acked(playerId)
end, true)

--@ A button of the screen: a number of Wire.ASKS, or Wire.PLUS and the place of an action of the mode
Config.FrameworkEvent("raven_ambulance:ask", function(playerId, code, stamp)
    code = math.tointeger(code)
    if not code then
        Config.FrameworkFlag(playerId, "pressed a button that does not exist")
        return
    end
    local ask = Wire.ASKS[code]
    if ask == "call" then
        local ok, why, value = Calls.medic(playerId)
        if ok then
            Config.FrameworkNotify(playerId, "called_medic", "success")
        end
        answer(playerId, ok, why, value)
    elseif ask == "gang" then
        local ok, why = Calls.gang(playerId)
        if ok then
            Config.FrameworkNotify(playerId, "called_gang", "success")
        end
        answer(playerId, ok, why)
    elseif ask == "giveup" then
        answer(playerId, Down.giveUp(playerId))
    elseif code > Wire.PLUS then
        answer(playerId, Down.act(playerId, code - Wire.PLUS, stamp, Calls.team))
    else
        Config.FrameworkFlag(playerId, "pressed a button that does not exist")
    end
end, true)

--@ The body is stuck: the client moves it, the server only tells the anti-cheat
local moved = {}
if features.move then
    Config.FrameworkEvent("raven_ambulance:move", function(playerId)
        local now = os.time()
        if not Down.of(playerId) or Modes.of(playerId) or (moved[playerId] or 0) > now or Config.Carry.carried(playerId) then
            return
        end
        moved[playerId] = now + math.max(1, tonumber((Config.Move or {}).cooldown) or 15) - 1
        Config.FrameworkExempt(playerId, 3000)
        TriggerClientEvent("raven_ambulance:moved", playerId)
    end, true)
    AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
        moved[tonumber(playerId)] = nil
    end)
end

Config.FrameworkEvent("raven_ambulance:do", function(playerId, code, target, extra)
    answer(playerId, Treat.run(playerId, code, target, extra))
end)

Config.FrameworkEvent("raven_ambulance:stop", function(playerId)
    if not Desk.stop(playerId) then
        Treat.stop(playerId)
    end
end, true)

if features.desk then
    Config.FrameworkEvent("raven_ambulance:desk", function(playerId)
        answer(playerId, Desk.run(playerId))
    end)
end

for _, name in ipairs({ "billPaid", "billChanged", "billCancelled", "billJudged" }) do
    --@ A config folder of an older version does not have all of them
    if Config.EventRoute[name] then
        AddEventHandler(Config.EventRoute[name], function(bill)
            if type(bill) == "table" and bill.agency == Medics.book.settings.money.agency then
                Fees.billed(bill, name == "billCancelled")
            end
        end)
    end
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Down.stop()
    end
end)

--@ The items the config names have to be there, or a treatment never works
do
    local names, known = {}, {}
    for name, rule in pairs(Medics.book.settings.treatments) do
        if features[name] and rule.item and not known[rule.item] then
            known[rule.item] = true
            names[#names + 1] = rule.item
        end
    end
    Config.FrameworkMissing(names, function(missing)
        table.sort(missing)
        if #missing > 0 then
            Console.warning("config", "these items are not on the server, see sql/items.sql: %s", table.concat(missing, ", "))
        end
    end)
end

for _, id in ipairs(GetPlayers()) do
    Medics.look(tonumber(id))
end
Down.start()
Calls.start()
Dispatch.start()
Board.start()

Config.DatabaseReady(function()
    Cases.start(function()
        Records.start()
        CreateThread(Blacklist.start)
        for _, id in ipairs(GetPlayers()) do
            join(id, not early[tonumber(id)])
        end
        early = {}
        TriggerEvent("raven_ambulance:ready")
    end)
end)

local prices = Medics.book.settings.prices
Console.loaded(#prices, "prices")
