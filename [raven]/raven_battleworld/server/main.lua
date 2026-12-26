--@ Starts everything, and listens to the framework, to the medics and to the players

local Book, State, Rooms, Match, Fight, Live, Buffs, Bodies = BattleBook, BattleState, BattleRooms, BattleMatch, BattleFight, BattleLive, BattleBuffs, BattleBodies
local Window, Sides, Points, Records, Wire = BattleWindow, BattleSides, BattlePoints, BattleRecords, BattleWire
local Council, Chat, Pages = BattleCouncil, BattleChat, BattlePages

---@param ... any for the text
local function answer(playerId, ok, why, ...)
    if not ok and why and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why, "error", ...)
    end
end

local function actor(playerId)
    local player = Config.FrameworkPlayer(playerId)
    return player and { identifier = player.identifier, name = player.name(), id = playerId } or nil
end

--@ What only the council may do with a room
local function decided(run)
    return function(playerId, code)
        local room = type(code) == "string" and State.rooms[code]
        if not room then
            return false, "no_room"
        elseif not Book.features.council and room.flow then
            return false, "not_now"
        end
        local may, why = Sides.decides(playerId, room)
        if not may then
            return false, why
        end
        return run(room, actor(playerId))
    end
end

--@ What only somebody in a match may do
local function playing(run)
    return function(playerId, value)
        local room, person = State.inside(playerId)
        if not room then
            return false, "not_now"
        end
        return run(room, person, value)
    end
end

--@ Every action of raven_battleworld:do
local DO <const> = {
    join = function(playerId, code, side, password)
        local ok, why = Rooms.join(playerId, code, math.tointeger(side), type(password) == "string" and password or nil)
        TriggerClientEvent("raven_battleworld:joined", playerId, ok and BattleCode.read(code) or false)
        if ok then
            Window.look(playerId, BattleCode.read(code))
        end
        return ok ~= nil, why
    end,
    leave = function(playerId)
        local ok, why = Rooms.leave(playerId, true)
        TriggerClientEvent("raven_battleworld:joined", playerId, false)
        return ok, why
    end,
    look = function(playerId, code)
        return Window.look(playerId, type(code) == "string" and code or nil)
    end,
    ready = playing(Match.ready),
    base = playing(Match.base),
    locker = playing(Match.locker),
    revive = playing(function(room, person, place)
        return Fight.revive(room, person, math.tointeger(place))
    end),
    let = playing(Fight.let),
    stop = decided(function(room)
        return Rooms.count(room, false)
    end),
    go = decided(function(room)
        return Rooms.count(room, true)
    end),
    cancel = decided(function(room, by)
        if room.flow and Book.features.correct then
            return false, "no_reason"
        end
        return Rooms.cancel(room, by)
    end),
    pause = decided(function(room, by)
        return room.flow and Match.pause(room, true, by) or false, "not_now"
    end),
    resume = decided(function(room, by)
        return room.flow and Match.pause(room, false, by) or false, "not_now"
    end),
    table = function(playerId, on)
        Live.look(playerId, on == true)
        return true
    end,
    gangs = Window.gangs,
    lock = Window.lock,
    dropset = function(playerId, id)
        return Window.drop(playerId, math.tointeger(id))
    end,
    story = Window.story,
    watch = Council.enter,
    unwatch = function(playerId)
        return Council.exit(playerId)
    end,
    claim = function(playerId, id)
        return Chat.claim(playerId, math.tointeger(id))
    end,
    done = function(playerId, id)
        return Chat.done(playerId, math.tointeger(id))
    end,
    deaf = Chat.deaf,
    stuck = playing(Chat.stuck),
    agree = playing(Chat.agree),
    sit = BattleStands.enter,
    rise = function(playerId)
        return BattleStands.exit(playerId)
    end,
    accept = function(playerId, id)
        local code, why = BattleChallenge.accept(playerId, math.tointeger(id))
        return code ~= nil, why
    end,
    decline = function(playerId, id)
        return BattleChallenge.decline(playerId, math.tointeger(id))
    end,
    withdraw = function(playerId, id)
        return BattleChallenge.withdraw(playerId, math.tointeger(id))
    end,
    plans = Window.plans,
    unplan = function(playerId, id)
        if not Sides.council(playerId) then
            return false, "no_right"
        end
        return BattleSchedule.drop(math.tointeger(id), actor(playerId))
    end,
}

Config.FrameworkEvent("raven_battleworld:do", function(playerId, code, a, b, c)
    local run = DO[Wire.DOES[math.tointeger(code) or 0] or ""]
    if not run then
        Config.FrameworkFlag(playerId, "asked for something that does not exist")
        return
    end
    answer(playerId, run(playerId, a, b, c))
end)

if Book.features.history or Book.features.ranking or Book.features.stats then
    Config.FrameworkEvent("raven_battleworld:find", Pages.find, { args = 5, entries = 6, string = 160 })
end

if Book.features.results then
    Config.FrameworkEvent("raven_battleworld:amend", function(playerId, code, a, b, reason)
        local by = actor(playerId)
        if by then
            local ok, why = BattleArchive.amend(code, a, b, reason, by)
            TriggerClientEvent("raven_battleworld:amended", playerId, code, ok)
            answer(playerId, ok, why)
        end
    end, { string = 400 })
end

Config.FrameworkEvent("raven_battleworld:open", function(playerId)
    answer(playerId, Window.open(playerId))
end)

Config.FrameworkEvent("raven_battleworld:shut", function(playerId)
    Window.close(playerId)
end)

Config.FrameworkEvent("raven_battleworld:create", function(playerId, raw)
    if type(raw) == "table" and raw.challenge == true then
        local sent, reason, minutes = BattleChallenge.send(playerId, raw)
        TriggerClientEvent("raven_battleworld:challenged", playerId, sent ~= nil)
        return answer(playerId, sent ~= nil, reason, minutes)
    end
    if not Sides.council(playerId) then
        Config.FrameworkFlag(playerId, "tried to create a room without the right")
        return answer(playerId, false, "no_right")
    end
    if type(raw) == "table" and raw.day ~= nil then
        local id, reason = BattleSchedule.add(raw, BattleCalendar.at(raw.day, raw.minute), raw.note, actor(playerId))
        TriggerClientEvent("raven_battleworld:planned", playerId, id ~= nil)
        return answer(playerId, id ~= nil, reason)
    end
    local code, why = Rooms.create(raw, actor(playerId))
    TriggerClientEvent("raven_battleworld:created", playerId, code or false)
    answer(playerId, code ~= nil, why)
end, { args = 1, depth = 2, entries = 220, string = 240 })

if Book.features.lock and Book.features.lock.sets then
    Config.FrameworkEvent("raven_battleworld:save", function(playerId, name, limits)
        answer(playerId, Window.save(playerId, name, limits))
    end, { args = 2, string = 160, entries = 200 })
end

if Book.features.chat or Book.features.reports then
    --@ A text, and whom it is for: one of Wire.TO, or the number of a report as a negative one
    Config.FrameworkEvent("raven_battleworld:say", function(playerId, to, text)
        to = math.tointeger(to) or 0
        if to < 0 then
            return answer(playerId, Chat.answer(playerId, -to, text))
        end
        answer(playerId, Chat.say(playerId, to, text))
    end, { args = 2, string = 800 })
end

if Book.features.correct then
    Config.FrameworkEvent("raven_battleworld:fix", function(playerId, code, kind, target, value, reason)
        answer(playerId, Council.fix(playerId, code, Wire.LOGS[math.tointeger(kind) or 0], target, value, reason))
    end, { args = 5, string = 400, entries = 220 })
end

Config.FrameworkEvent("raven_battleworld:hand", function(playerId, hash)
    Fight.hand(playerId, hash)
end)

Config.FrameworkHits(Fight.hit)

--@ Also without the feature: somebody can still have a kit from before
Config.FrameworkMoved(BattleGear.moved)
BattleGear.check()

AddEventHandler(Config.EventRoute.downed, function(playerId)
    Fight.down(tonumber(playerId))
end)

AddEventHandler(Config.EventRoute.revived, function(playerId)
    Fight.risen(tonumber(playerId))
end)

--@ A button on the screen of somebody who is down
AddEventHandler(Config.EventRoute.chose, function(playerId, mode, action)
    playerId = tonumber(playerId)
    local room, person = State.inside(playerId)
    if not room or mode ~= "battle:" .. room.code then
        return
    end
    if action == "give" then
        answer(playerId, Fight.give(room, person))
    elseif action == "leave" then
        answer(playerId, Rooms.leave(playerId, true))
    end
end)

--@ Their modes are gone when the medics start again
AddEventHandler(Config.EventRoute.ambulanceReady, function()
    for _, room in pairs(Match.running()) do
        for _, person in ipairs(State.present(room)) do
            Match.mode(room, person)
        end
    end
end)

AddEventHandler("onResourceStart", function(name)
    if name == "raven_hold" or name == "raven_inventory" then
        SetTimeout(1000, Bodies.again)
    end
end)

--@ ms after which nobody waits any more for the game of somebody who came
local LANDING <const> = 60000
--@ { [playerId] = {} } of those who are not in the world yet
local landing = {}

---@param fresh boolean they came just now
local function join(playerId, fresh)
    playerId = tonumber(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player or not Book.ready then
        return
    end
    local mine = fresh and {} or nil
    landing[playerId] = mine
    local till = GetGameTimer() + LANDING
    local function landed()
        while mine and landing[playerId] == mine and GetGameTimer() < till do
            Wait(100)
        end
    end
    CreateThread(function()
        Bodies.back(playerId, player.identifier, landed)
        landed()
        local still = Config.FrameworkPlayer(playerId)
        if still and still.identifier == player.identifier then
            BattleGear.back(playerId)
            BattleRewards.join(player.identifier)
            Rooms.back(playerId, player.identifier)
        end
    end)
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    BattleGear.load(tonumber(playerId))
    join(playerId, true)
end)

RegisterNetEvent(Config.EventRoute.serverPlayerSpawned, function()
    landing[source] = nil
end)

local function leave(playerId)
    playerId = tonumber(playerId)
    if not playerId then
        return
    end
    Window.close(playerId)
    Pages.leave(playerId)
    Council.exit(playerId, true)
    BattleStands.exit(playerId, true)
    Chat.leave(playerId)
    if State.of(playerId) then
        Rooms.leave(playerId, false)
    end
    landing[playerId] = nil
    BattleGear.leave(playerId)
    Bodies.lose(playerId)
    Live.leave(playerId)
    Buffs.leave(playerId)
end

--@ They are still in memory when the framework says that they leave
AddEventHandler(Config.EventRoute.playerDropped, leave)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Council.stop()
        BattleStands.stop()
        Match.stop()
    else
        BattleExtra.gone(name)
    end
end)

Config.DatabaseReady(function()
    CreateThread(function()
        while not Records.try("the tables could not be read", Records.start, function()
            Points.start()
            BattleRewards.start()
            Window.start()
            Rooms.start()
            Book.ready = true
            BattleSchedule.start()
            for _, playerId in ipairs(Config.FrameworkPlayers()) do
                join(playerId, false)
            end
            TriggerEvent("raven_battleworld:ready")
        end) do
            Wait(10000)
        end
    end)
end)

Console.loaded(#Book.settings.arenas, "arenas")
