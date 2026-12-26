BattleWindow = {}

--@ The window. Whoever has it open gets the list once and then only the rooms that changed

local Window, Book, State, Rooms, Sides, Records = BattleWindow, BattleBook, BattleState, BattleRooms, BattleSides, BattleRecords
local Rules, Wire = BattleRules, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
--@ ms in which changes are collected
local COLLECT <const> = 100
--@ Results of two gangs a room shows
local MEETINGS <const> = 3
local NAME <const> = 40

--@ { [playerId] = { look = code of the room whose people they see, council = boolean } }
local viewers = {}
--@ { [code] = true when it is gone, false when it changed }
local dirty, queued = {}, false
--@ Limits that were saved: { { id, name, limits, by }, ... }
local sets = {}

local function crewOf(room)
    local rows = {}
    for _, person in ipairs(room.people) do
        if person.id then
            rows[#rows + 1] = Wire.person.pack({ place = person.place, id = person.id, side = person.side, name = person.name, rate = person.rate or nil })
        end
    end
    return rows
end

--@ Whether somebody may see who is in a room
local function sees(playerId, viewer, room)
    return viewer.council or State.of(playerId) == room
end

local function push()
    queued = false
    local changes, now = dirty, GetGameTimer()
    dirty = {}
    if not next(viewers) then
        return
    end
    local rows, gone, crews = {}, {}, {}
    for code, over in pairs(changes) do
        local room = State.rooms[code]
        if over or not room then
            gone[#gone + 1] = code
        else
            rows[#rows + 1] = Rooms.row(room, now)
        end
    end
    for playerId, viewer in pairs(viewers) do
        TriggerClientEvent("raven_battleworld:rooms", playerId, #rows > 0 and rows or nil, #gone > 0 and gone or nil)
        local room = viewer.look and changes[viewer.look] ~= nil and State.rooms[viewer.look]
        if room and sees(playerId, viewer, room) then
            crews[room.code] = crews[room.code] or crewOf(room)
            TriggerClientEvent("raven_battleworld:crew", playerId, room.code, crews[room.code], room.meetings or nil)
        end
    end
end

Rooms.whenChanged(function(room, gone)
    dirty[room.code] = gone == true
    if not queued then
        queued = true
        SetTimeout(COLLECT, push)
    end
end)

--@ The last results of both gangs, read once for a room
local function meetings(room)
    if room.meetings == nil and features.rates and room.terms.mode == Rules.MODE.gangs then
        local ok, list = Records.try("the last meetings could not be read", Config.DatabaseMeetings, room.terms.a, room.terms.b, MEETINGS)
        room.meetings = false
        if ok then
            room.meetings = {}
            for i, one in ipairs(list) do
                room.meetings[i] = { one.a, one.b, one.winner }
            end
        end
    end
end

---@return boolean ok, string|nil why
function Window.look(playerId, code)
    local viewer, room = viewers[playerId], State.rooms[code]
    if not viewer then
        return false
    end
    if not room or not sees(playerId, viewer, room) then
        viewer.look = nil
        return code == nil or false, room and "no_right" or nil
    end
    viewer.look = code
    meetings(room)
    TriggerClientEvent("raven_battleworld:crew", playerId, code, crewOf(room), room.meetings or nil)
    return true
end

--@ Open challenges, for leaders who have the window open
---@return table[]|nil rows, integer[]|nil gangs they lead
local function duels(who)
    if not features.challenge or not next(who.leads) then
        return nil
    end
    local leads = {}
    for id in pairs(who.leads) do
        leads[#leads + 1] = id
    end
    table.sort(leads)
    return BattleChallenge.rows(who.leads), leads
end

---@return boolean ok, string|nil why
function Window.open(playerId)
    if not Book.ready then
        return false, "not_ready"
    elseif BattleCouncil.of(playerId) or BattleStands.of(playerId) then
        return false
    end
    local ok, why = RavenHooks.allow("CanOpen", playerId)
    if not ok then
        return false, why or "not_now"
    end
    local rows, now = {}, GetGameTimer()
    for i, room in ipairs(Rooms.all()) do
        rows[i] = Rooms.row(room, now)
    end
    local who, gangs = Config.Gang.of(playerId), {}
    for id in pairs(who.gangs) do
        gangs[#gangs + 1] = id
    end
    local council, player = Sides.council(playerId), Config.FrameworkPlayer(playerId)
    local inside = State.of(playerId)
    local challenges, leads = duels(who)
    viewers[playerId] = { council = council, look = nil, leads = leads ~= nil }
    TriggerClientEvent("raven_battleworld:window", playerId, { council = council, gangs = gangs, citizen = who.citizen, rooms = rows, inside = inside and inside.code or nil, gang = Config.Gang.here(), deaf = council and BattleChat.isDeaf(playerId) or nil,
        more = features.extra and BattleExtra.stats() or nil, others = settings.memory.stats.open == 1 or council,
        me = player and BattleLookup.number(player.identifier) or nil, leads = leads, challenges = challenges,
    })
    if inside then
        Window.look(playerId, inside.code)
    end
    return true
end

--@ The schedule, and again when something on it changed
function Window.plans(playerId)
    local viewer = viewers[playerId]
    if not features.schedule or not viewer then
        return false
    end
    viewer.plans = true
    TriggerClientEvent("raven_battleworld:plans", playerId, table.unpack(BattleSchedule.page(playerId, viewer.council), 1, 4))
    return true
end

local told = false
BattleSchedule.whenChanged(function()
    if told then
        return
    end
    told = true
    SetTimeout(COLLECT, function()
        told = false
        for playerId, viewer in pairs(viewers) do
            if viewer.plans then
                Window.plans(playerId)
            end
        end
    end)
end)

local called = false
BattleChallenge.whenChanged(function()
    if called then
        return
    end
    called = true
    SetTimeout(COLLECT, function()
        called = false
        for playerId, viewer in pairs(viewers) do
            if viewer.leads then
                TriggerClientEvent("raven_battleworld:challenges", playerId, duels(Config.Gang.of(playerId)) or {})
            end
        end
    end)
end)

---@return boolean
function Window.isOpen(playerId)
    return viewers[playerId] ~= nil
end

function Window.close(playerId)
    viewers[playerId] = nil
end

--@ Whether somebody may see what a new match between gangs needs
local function makes(playerId)
    return Sides.council(playerId) or features.challenge and next(Config.Gang.of(playerId).leads) ~= nil
end

--@ Every gang that can fight, for the page that creates a room
function Window.gangs(playerId)
    if not makes(playerId) then
        return false, "no_right"
    end
    local rows = {}
    for i, gang in ipairs(Config.Gang.all()) do
        rows[i] = { gang.id, gang.name, gang.tag, gang.color or false, gang.logo or false, #Config.Gang.online(gang.id) }
    end
    TriggerClientEvent("raven_battleworld:gangs", playerId, rows)
    return true
end

--@ The story two gangs have, shown next to its switch
function Window.story(playerId, a, b)
    a, b = math.tointeger(tonumber(a)), math.tointeger(tonumber(b))
    if not a or not b or not features.story or not settings.story or not makes(playerId) then
        return false
    end
    local story = Config.Gang.story(a, b)
    TriggerClientEvent("raven_battleworld:story", playerId, a, b, story and { story.name, story.scoreA, story.scoreB } or false)
    return true
end

local function limitsOf(set)
    local out = {}
    for i, weapon in ipairs(settings.weapons.list) do
        local limit = math.tointeger(tonumber(set.limits[weapon.name]))
        out[i] = limit or weapon.most or Rules.FREE
    end
    return out
end

--@ What was saved, and who raised too much lately
function Window.lock(playerId)
    if not features.lock or not Sides.council(playerId) then
        return false, "no_right"
    end
    local rows = {}
    for i, set in ipairs(features.lock.sets and sets or {}) do
        rows[i] = { set.id, set.name, limitsOf(set) }
    end
    TriggerClientEvent("raven_battleworld:locks", playerId, rows, Records.weaponLog())
    return true
end

---@return boolean ok, string|nil why
function Window.save(playerId, name, raw)
    local player = Config.FrameworkPlayer(playerId)
    if not features.lock or not features.lock.sets or not player or not Sides.council(playerId) then
        return false, "no_right"
    end
    name = type(name) == "string" and name:gsub("%c", ""):match("^%s*(.-)%s*$") or ""
    if name == "" or #name > NAME or not utf8.len(name) then
        return false, "bad_name"
    elseif #sets >= settings.lock.sets then
        return false, "sets_full"
    end
    local limits = Rules.limits(type(raw) == "table" and raw or {}, settings)
    if not limits then
        return false, "bad_room"
    end
    local named = {}
    for i, weapon in ipairs(settings.weapons.list) do
        named[weapon.name] = limits[i]
    end
    local ok, id = Records.try("the limits could not be saved", Config.DatabaseSetSave, name, named, player.name(), os.time())
    if not ok then
        return false, "not_now"
    end
    sets[#sets + 1] = { id = id, name = name, limits = named, by = player.name() }
    return Window.lock(playerId)
end

function Window.drop(playerId, id)
    if not features.lock or not Sides.council(playerId) then
        return false, "no_right"
    end
    if not id or not Records.try("the limits could not be deleted", Config.DatabaseSetDrop, id) then
        return false, "not_now"
    end
    for i = #sets, 1, -1 do
        if sets[i].id == id then
            table.remove(sets, i)
        end
    end
    return Window.lock(playerId)
end

function Window.start()
    if features.lock and features.lock.sets then
        local ok, list = Records.try("saved limits could not be read", Config.DatabaseSets)
        sets = ok and list or {}
    end
end

return Window
