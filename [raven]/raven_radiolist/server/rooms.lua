RadioHall = {}

--@ The rooms on this server: who made them, who may come in, and what the open windows show. server/main.lua puts players on
--@ channels and tells this file who is where

local Hall = RadioHall
--@ Not sent to players, and gone with the process
local SAVED <const> = "raven_radiolist_rooms"

local settings = RadioSettings.read(Config, function(text)
    Console.warning("config", "%s", text)
end)
local F <const>, R <const> = settings.features, settings.rooms

local book = RadioBook.new(Config.Channels)
local frequency = RadioFrequency.new(R, book)
local rooms = RadioRooms.new({ most = R.most, perPlayer = R.perPlayer, empty = R.empty, owner = R.owner }, GetGameTimer)
local tries = RadioTries.new(R.tries, GetGameTimer)
local desk = RadioDesk.new()

--@ What server/main.lua does for this file: join, mark, say, refusesChoice, mayAlways, carry, still, letIn
local main = {}

--@ [playerId] = channel of everybody a look put on one
local inside = {}
--@ [playerId] = 1 for a microphone that is off, 2 for the sound, 3 for both. Only shown to the others
local flags = {}
--@ [playerId] = the channels of the config their window shows, as text, and the rooms they own as they were sent
local shown, owned = {}, {}
--@ [playerId] = true while their window is open, also before the server knows their name
local watching = {}
--@ [channel] = { [playerId] = true } of who still has to go along while a room moves to another frequency
local leaving = {}

Hall.frequency, Hall.settings, Hall.desk = frequency, settings, desk

---@param with table
function Hall.connect(with)
    main = with
end

---@return boolean
function Hall.has(channel)
    return rooms.at(channel) ~= nil or leaving[channel] ~= nil
end

--@ The room that is written like this channel, so typing 67 leads to the room 67.00
---@return integer|nil channel
function Hall.roomOn(channel)
    local room = math.type(channel) == "integer" and channel <= frequency.max // 100 and frequency.channel(channel * 100)
    return room and rooms.at(room) and room or nil
end

---@return string|nil why
function Hall.refuses(channel, playerId, person)
    if leaving[channel] then
        return not leaving[channel][playerId] and "room_none" or nil
    end
    return rooms.at(channel) and rooms.refuses(channel, playerId, person) or nil
end

---@return integer[]
function Hall.channels()
    local out = {}
    for channel in rooms.each() do
        out[#out + 1] = channel
    end
    return out
end

local function log(title, playerId, channel, more)
    if F.logs then
        Config.FrameworkLog(title, ("Frequency %s%s"):format(frequency.text(channel), more or ""), playerId)
    end
end

--@ What the hooks and exports get. The password stays here
local function tell(room)
    local ids = {}
    for playerId in pairs(room.members) do
        ids[#ids + 1] = playerId
    end
    table.sort(ids)
    return {
        channel = room.channel,
        frequency = frequency.text(room.channel),
        password = room.password ~= nil,
        job = room.job,
        label = room.label,
        owner = room.owner,
        script = room.script,
        members = ids,
    }
end

--@ The rooms somebody owns, for the gear in their window
local function sendOwned(playerId, person)
    if not desk.watches(playerId) then
        return
    end
    local list = {}
    for _, channel in ipairs(person and rooms.of(playerId) or {}) do
        if F.settings and rooms.owns(channel, playerId, person) then
            list[#list + 1] = channel
        end
    end
    local text = table.concat(list, ",")
    if owned[playerId] ~= text then
        owned[playerId] = text
        TriggerClientEvent("raven_radiolist:own", playerId, list)
    end
end

local function newOwner(room)
    if room.owner then
        main.say(room.owner, "room_owner", "info", frequency.text(room.channel))
        sendOwned(room.owner, Config.FrameworkPerson(room.owner))
    end
end

--@ Everybody on a channel, also who came this moment and was not looked at yet
---@return integer[]
local function everybodyOn(channel)
    local ok, people = pcall(Config.VoiceMembers, channel)
    local set, out = {}, {}
    for playerId in pairs(ok and type(people) == "table" and people or {}) do
        set[playerId] = true
    end
    for playerId, on in pairs(inside) do
        set[playerId] = set[playerId] or on == channel or nil
    end
    for playerId in pairs(set) do
        out[#out + 1] = playerId
    end
    table.sort(out)
    return out
end

---@return boolean
local function isOn(playerId, channel)
    local ok, people = pcall(Config.VoiceMembers, channel)
    return ok and type(people) == "table" and people[playerId] ~= nil
end

--@ Takes a room away. Whoever is still on its channel comes off it, or they would go on talking where no rule counts any more
local function close(channel, key, by)
    local room = rooms.remove(channel)
    if not room then
        return false
    end
    for _, playerId in ipairs(desk.lookers(channel)) do
        desk.look(playerId, nil)
        TriggerClientEvent("raven_radiolist:fold", playerId, channel)
    end
    for _, playerId in ipairs(everybodyOn(channel)) do
        if not main.letIn(playerId, channel) then
            main.join(playerId, 0)
            if playerId ~= by then
                main.say(playerId, key, "info")
            end
        end
    end
    main.guard(channel, false)
    if room.owner then
        sendOwned(room.owner, Config.FrameworkPerson(room.owner))
    end
    RavenHooks.run("RoomDeleted", tell(room), by)
    return true
end

local function after(channel, what)
    if what == "delete" then
        close(channel, "room_gone")
    elseif what == "owner" then
        newOwner(rooms.at(channel))
    end
end

--@ What rooms.forget and rooms.release gave
local function passOn(deleted, handed)
    for i = 1, #deleted do
        close(deleted[i], "room_gone")
    end
    for i = 1, #handed do
        newOwner(rooms.at(handed[i]))
    end
end

--@ What a look found out. entry is nil when the player is on no channel
---@param entry table|nil { channel, name, hidden }
function Hall.moved(playerId, entry)
    if not F.window then
        return
    end
    local before, now = inside[playerId], entry and entry.channel or nil
    if before ~= now then
        inside[playerId] = now
        if before then
            after(before, rooms.left(before, playerId, main.still()))
        end
        if now then
            after(now, rooms.came(now, playerId))
        end
    end
    desk.put(playerId, entry and { channel = now, name = entry.name, flags = flags[playerId] or 0, picture = RadioFaces.of(playerId), hidden = entry.hidden } or nil)
end

--@ Another picture, or a microphone turned off
function Hall.redraw(playerId)
    local person = desk.person(playerId)
    if person then
        desk.put(playerId, { channel = person.channel, name = person.name, flags = flags[playerId] or 0, picture = RadioFaces.of(playerId), hidden = person.hidden })
    end
end

---@param value integer 1 the microphone, 2 the sound, 3 both, 0 none
function Hall.setFlags(playerId, value)
    if math.type(value) ~= "integer" or value < 0 or value > 3 then
        return
    end
    value = (F.mute and value & 1 or 0) | (F.deafen and value & 2 or 0)
    if (flags[playerId] or 0) ~= value then
        flags[playerId] = value ~= 0 and value or nil
        Hall.redraw(playerId)
    end
end

--@ The channels of the config that stand above the rooms, the ones with a button
local function fixedOf(person)
    local out = {}
    if F.fixed and not RadioRules.fits(Config.NoList, person) then
        for _, button in ipairs(book.buttons(person)) do
            out[#out + 1] = button.number
        end
    end
    return out
end

---@return boolean
local function maySee(playerId, channel, person)
    if not F.people or RadioRules.fits(Config.NoList, person) or not book.names(channel) then
        return false
    end
    if inside[playerId] == channel or main.letIn(playerId, channel) then
        return true
    end
    if not rooms.at(channel) then
        --@ Only channels with a button can be opened, who is on some number is nobody's business
        for _, number in ipairs(fixedOf(person)) do
            if number == channel then
                return true
            end
        end
        return false
    end
    return R.inside == "everyone" or R.inside == "allowed" and rooms.refuses(channel, playerId, person) == nil
end

--@ Somebody with an open window has another job now, or the room they look into has other rules
function Hall.check(playerId)
    if not desk.watches(playerId) then
        return
    end
    local person = Config.FrameworkPerson(playerId)
    if not person then
        return Hall.close(playerId)
    end
    local fixed, at = fixedOf(person), desk.at(playerId)
    local text = table.concat(fixed, ",")
    if shown[playerId] ~= text then
        shown[playerId] = text
        desk.open(playerId, fixed)
        desk.look(playerId, at)
    end
    if at and not maySee(playerId, at, person) then
        desk.look(playerId, nil)
        TriggerClientEvent("raven_radiolist:fold", playerId, at)
    end
    sendOwned(playerId, person)
end

local function checkLookers(channel)
    for _, playerId in ipairs(desk.lookers(channel)) do
        Hall.check(playerId)
    end
end

--@ Also gives the player's own name and picture, as the others see them
---@return string|nil why, string|nil name, integer|string|nil picture
function Hall.open(playerId, person)
    if not F.window then
        return "room_off"
    end
    watching[playerId] = true
    local name = main.nameOf(playerId, person)
    --@ The hook may have waited
    if not GetPlayerName(playerId) or not watching[playerId] then
        return "refused"
    end
    local fixed = fixedOf(person)
    shown[playerId], owned[playerId] = table.concat(fixed, ","), nil
    desk.open(playerId, fixed)
    sendOwned(playerId, person)
    return nil, name, RadioFaces.of(playerId)
end

function Hall.close(playerId)
    desk.close(playerId)
    shown[playerId], owned[playerId], watching[playerId] = nil, nil, nil
end

--@ Folds a room open and tells who is in it from now on, 0 folds it again
---@return string|nil why
function Hall.look(playerId, person, channel)
    if channel == 0 then
        desk.look(playerId, nil)
        return
    end
    if math.type(channel) ~= "integer" or not desk.watches(playerId) or not maySee(playerId, channel, person) then
        return "room_closed"
    end
    desk.look(playerId, channel)
end

--@ Whether somebody is on a channel that is no room, or a script lets players into it
local function used(channel)
    if main.known(channel) then
        return true
    end
    if not Config.VoiceRuns() then
        return false
    end
    local ok, people = pcall(Config.VoiceMembers, channel)
    return not ok or type(people) == "table" and next(people) ~= nil
end

--@ A room can not be written like a channel that is in use, nobody could tell the two apart
---@param byScript boolean|nil true: people on the channel of the room itself are the ones from before a restart
local function taken(number, byScript)
    local open = frequency.open(number)
    return not byScript and used(frequency.channel(number)) or open ~= nil and used(open)
end

---@return string|nil why, any ...
local function badFrequency(why)
    if why == "bad_frequency" then
        return why, frequency.text(frequency.channel(frequency.min)), frequency.text(frequency.channel(frequency.max))
    end
    return why
end

---@return string|nil why, any ...
local function badChannel(number, own, byScript)
    local fits, why = frequency.fits(number)
    if not fits then
        return badFrequency(why)
    end
    local channel = frequency.channel(number)
    if channel ~= own and (rooms.at(channel) or leaving[channel] or taken(number, byScript)) then
        return "room_taken"
    end
end

---@param text any false or "" for none
---@return string|nil password, string|nil why, any ...
local function readPassword(text)
    if text == false or text == nil or text == "" then
        return nil
    end
    if not F.password then
        return nil, "room_no_password"
    end
    local password = RadioSettings.password(R, text)
    if not password then
        return nil, "room_bad_password", R.password.min, R.password.max
    end
    return password
end

local function refused(why, usual)
    return type(why) == "string" and why or usual
end

---@param given table { frequency = text, password = text|false, lock = boolean }
---@return string|nil why, any ...
function Hall.create(playerId, person, given)
    if not F.window or not F.create then
        return "room_off"
    end
    if Config.Item and not Config.FrameworkHasItem(playerId, Config.Item) then
        return "no_item"
    end
    if not Config.VoiceRuns() then
        return "refused"
    end
    local number = frequency.read(given.frequency)
    local password, badPassword, low, high = readPassword(given.password)
    if badPassword then
        return badPassword, low, high
    end
    --@ Asked twice, the hook may wait
    local function ask()
        local why, from, to = badChannel(number)
        if why then
            return why, from, to
        end
        if given.lock and not (F.jobRooms and RadioSettings.locks(R, person.job)) then
            return "room_no_lock"
        end
        passOn(rooms.release(playerId, person))
        return rooms.full(playerId)
    end
    local why, from, to = ask()
    if why then
        return why, from, to
    end
    local channel, job = frequency.channel(number), given.lock and person.job or nil
    local allowed, reason = RavenHooks.allow("WillCreateRoom", playerId, { channel = channel, frequency = frequency.text(channel), password = password ~= nil, job = job }, person)
    if not allowed then
        return refused(reason, "room_no_create")
    end
    --@ Making a room also puts them on it, so it is asked like every other channel they choose
    allowed, reason = RavenHooks.allow("CanJoin", playerId, channel, person)
    if not allowed then
        return refused(reason, "restricted")
    end
    person = Config.FrameworkPerson(playerId)
    if not person or not GetPlayerName(playerId) or not Config.VoiceRuns() then
        return "refused"
    end
    why, from, to = ask()
    if why then
        return why, from, to
    end
    if job and person.job ~= job then
        return "room_no_lock"
    end
    local room = rooms.add(channel, playerId, password, job)
    room.label = job and (person.jobLabel or job) or nil
    main.guard(channel, true)
    if not main.join(playerId, channel) then
        rooms.remove(channel)
        main.guard(channel, false)
        return "refused"
    end
    sendOwned(playerId, person)
    log("Made a radio room", playerId, channel, job and (", only for %s"):format(job) or password and ", with a password" or "")
    RavenHooks.run("RoomCreated", playerId, tell(room))
end

--@ Into a room or an open channel, by its frequency
---@param password any text, or false when the player was not asked for one
---@return string|nil why, any ...
function Hall.enter(playerId, person, text, password)
    if not F.window then
        return "room_off"
    end
    local number = frequency.read(text)
    if not number or number < 1 then
        return badFrequency("bad_frequency")
    end
    local channel = frequency.channel(number)
    if not rooms.at(channel) then
        channel = frequency.open(number)
        if not channel then
            return "room_none"
        end
    end
    local why = rooms.at(channel) and not main.letIn(playerId, channel) and rooms.refuses(channel, playerId, person)
    if why == "room_password" and type(password) == "string" and password ~= "" then
        local who = RadioFaces.who(playerId)
        local wait = tries.wait(who)
        if wait > 0 then
            return "room_wait", wait
        end
        if not rooms.unlock(channel, playerId, password:sub(1, 256)) then
            wait = tries.wrong(who)
            if wait > 0 then
                log("Wrong radio password", playerId, channel, (", has to wait %d seconds"):format(wait))
                return "room_wait", wait
            end
            return "room_wrong"
        end
        why = nil
    end
    why = why or main.refusesChoice(playerId, channel, person)
    if why == "bad_channel" then
        return badFrequency("bad_frequency")
    elseif why then
        return why
    end
    --@ The hook may have waited. The guard of the voice resource asks the rules again
    if frequency.isRoom(channel) and not rooms.at(channel) then
        return "room_none"
    end
    if not GetPlayerName(playerId) or not main.join(playerId, channel) then
        return "refused"
    end
end

---@return table|nil room, string|nil why
local function mine(playerId, person, channel)
    if not F.settings then
        return nil, "room_off"
    end
    local room = math.type(channel) == "integer" and rooms.at(channel)
    if not room then
        return nil, "room_none"
    end
    if not rooms.owns(channel, playerId, person) then
        return nil, "room_not_yours"
    end
    return room
end

--@ Everybody goes along to the new channel. The rules of the new one count before the first comes, those of the old one until the last
--@ is gone
local function move(room, to)
    local from, people = room.channel, everybodyOn(room.channel)
    leaving[from] = {}
    for _, playerId in ipairs(people) do
        leaving[from][playerId] = true
    end
    rooms.move(from, to)
    main.guard(to, true)
    --@ The voice resource may wait for each of them. Meanwhile somebody leaves, or the room goes away or moves on
    for _, playerId in ipairs(people) do
        if isOn(playerId, from) then
            local goal = rooms.at(room.channel) == room and room.channel or 0
            if goal ~= 0 then
                main.carry(playerId, from, goal)
            end
            if goal ~= 0 and main.join(playerId, goal) then
                main.ask(playerId, goal)
            else
                main.join(playerId, 0)
            end
        end
    end
    leaving[from] = nil
    main.guard(from, false)
    for _, playerId in ipairs(desk.lookers(from)) do
        desk.look(playerId, to)
        TriggerClientEvent("raven_radiolist:moved", playerId, from, to)
    end
end

--@ Puts checked changes into a room
---@param changes table { channel, setPassword, password, setJob, job, label }
local function apply(room, changes)
    if changes.setPassword then
        rooms.setPassword(room.channel, changes.password, everybodyOn(room.channel))
    end
    if changes.setJob then
        room.label = changes.label
        rooms.setJob(room.channel, changes.job)
    end
    if changes.channel and changes.channel ~= room.channel then
        move(room, changes.channel)
    end
    --@ Somebody may be in it who is not of the job, and somebody looks into it who does not know the password
    for playerId, on in pairs(inside) do
        if on == room.channel then
            main.mark(playerId)
        end
    end
    checkLookers(room.channel)
    if room.owner then
        sendOwned(room.owner, Config.FrameworkPerson(room.owner))
    end
end

---@param given table { frequency = text|nil, password = text|false|nil, lock = boolean|nil }, nil leaves it as it is
---@return string|nil why, any ...
function Hall.change(playerId, person, channel, given)
    local room, no = mine(playerId, person, channel)
    if not room then
        return no
    end
    if not Config.VoiceRuns() then
        return "refused"
    end
    local number = given.frequency ~= nil and (frequency.read(given.frequency) or -1) or nil
    local password, badPassword, low, high = readPassword(given.password)
    if badPassword then
        return badPassword, low, high
    end
    local locks = given.lock == true and not room.job
    local function ask()
        if number then
            local why, from, to = badChannel(number, channel)
            if why then
                return why, from, to
            end
        end
        if locks and not (F.jobRooms and RadioSettings.locks(R, person.job)) then
            return "room_no_lock"
        end
    end
    local why, from, to = ask()
    if why then
        return why, from, to
    end
    local changes = {
        channel = number and frequency.channel(number) or nil,
        setPassword = given.password ~= nil,
        password = password,
        setJob = locks or given.lock == false and room.job ~= nil,
        job = locks and person.job or nil,
        label = locks and (person.jobLabel or person.job) or nil,
    }
    local allowed, reason = RavenHooks.allow("WillChangeRoom", playerId, tell(room), {
        channel = changes.channel,
        frequency = changes.channel and frequency.text(changes.channel) or nil,
        password = changes.setPassword and password ~= nil or nil,
        lock = given.lock,
    })
    if not allowed then
        return refused(reason, "room_no_change")
    end
    if changes.channel and changes.channel ~= channel then
        allowed, reason = RavenHooks.allow("CanJoin", playerId, changes.channel, person)
        if not allowed then
            return refused(reason, "restricted")
        end
    end
    person = Config.FrameworkPerson(playerId)
    if not person or rooms.at(channel) ~= room or not rooms.owns(channel, playerId, person) then
        return "room_not_yours"
    end
    why, from, to = ask()
    if why then
        return why, from, to
    end
    if changes.job and changes.job ~= person.job then
        return "room_no_lock"
    end
    apply(room, changes)
    log("Changed a radio room", playerId, channel, room.channel ~= channel and (", now %s"):format(frequency.text(room.channel)) or "")
    RavenHooks.run("RoomChanged", playerId, tell(room), channel)
end

---@return string|nil why
function Hall.delete(playerId, person, channel)
    local room, no = mine(playerId, person, channel)
    if not room then
        return no
    end
    local allowed, reason = RavenHooks.allow("WillDeleteRoom", playerId, tell(room))
    if not allowed then
        return refused(reason, "room_no_change")
    end
    if rooms.at(channel) ~= room or room.owner ~= playerId then
        return "room_not_yours"
    end
    close(channel, "room_gone", playerId)
    log("Deleted a radio room", playerId, channel)
end

--@ The player or their character is gone for good
function Hall.gone(playerId)
    local on = inside[playerId]
    inside[playerId] = nil
    --@ rooms.forget says who gets the room, once and for all of theirs
    if on then
        after(on, rooms.left(on, playerId))
    end
    passOn(rooms.forget(playerId))
    flags[playerId] = nil
    desk.put(playerId, nil)
    Hall.close(playerId)
    RadioFaces.forget(playerId)
end

local EVENTS <const> = {
    all = function(m)
        return "raven_radiolist:rooms", m.rooms, m.counts
    end,
    some = function(m)
        return "raven_radiolist:some", m.rooms, m.counts, m.gone
    end,
    people = function(m)
        return "raven_radiolist:people", m.channel, m.people, m.talking
    end,
    person = function(m)
        return "raven_radiolist:person", m.channel, m.people, m.gone
    end,
    talk = function(m)
        return "raven_radiolist:talk", m.channel, m.ids
    end,
}

--@ Sends what changed to the open windows
---@param send fun(event: string, players: integer[], ...)
function Hall.publish(send)
    if not F.window then
        return
    end
    local there, gone = rooms.news()
    for i = 1, #gone do
        desk.room(gone[i], nil)
    end
    for i = 1, #there do
        local room = rooms.at(there[i])
        desk.room(there[i], { flags = (room.password and 1 or 0) | (room.job and 2 or 0), label = room.label or "" })
    end
    for _, message in ipairs(desk.flush()) do
        local event = table.pack(EVENTS[message.kind](message))
        send(event[1], message.to, table.unpack(event, 2, event.n))
    end
end

--@ Rooms nobody was in for long enough, while somebody could have been
function Hall.sweep()
    for channel, what in pairs(rooms.settle()) do
        after(channel, what)
    end
    for _, channel in ipairs(rooms.old()) do
        if #everybodyOn(channel) == 0 then
            close(channel, "room_gone")
            log("Deleted a radio room", nil, channel, ", it was empty")
        end
    end
    tries.sweep()
end

if F.window and F.people and F.talking then
    CreateThread(function()
        while true do
            Wait(R.talkEvery)
            for _, channel in ipairs(Config.VoiceRuns() and desk.opened() or {}) do
                local ok, people = pcall(Config.VoiceMembers, channel)
                local ids = {}
                for playerId, talks in pairs(ok and type(people) == "table" and people or {}) do
                    if talks == true then
                        ids[#ids + 1] = playerId
                    end
                end
                desk.talk(channel, ids)
            end
        end
    end)
end

RadioFaces.onChange(Hall.redraw)

--@ The passwords lie in a convar of the server until this resource starts again. It is not sent to players
function Hall.save()
    local rows = rooms.pack()
    SetConvar(SAVED, #rows > 0 and json.encode(rows) or "")
end

--@ The rooms from before a restart of this resource
function Hall.restore()
    local text = GetConvar(SAVED, "")
    if text == "" then
        return
    end
    SetConvar(SAVED, "")
    local ok, rows = pcall(json.decode, text)
    if not ok or not F.window then
        return
    end
    rooms.unpack(rows, function(playerId)
        return GetPlayerName(playerId) ~= nil
    end, function(channel)
        local number = frequency.of(channel)
        return number ~= nil and frequency.fits(number)
    end)
    for channel, room in rooms.each() do
        local person = room.job and room.owner and Config.FrameworkPerson(room.owner)
        room.label = room.job and (person and person.job == room.job and person.jobLabel or room.job) or nil
        if room.password and not F.password then
            rooms.setPassword(channel, nil)
        end
    end
end

--@ A room of a script ends with it
function Hall.scriptStopped(resource)
    for _, channel in ipairs(Hall.channels()) do
        if rooms.at(channel).script == resource then
            close(channel, "room_gone")
        end
    end
end

--@ The room a script means: its channel, or its frequency as a number or as text
---@return integer|nil channel
local function channelOf(value)
    if frequency.isRoom(value) then
        return value
    end
    local number = frequency.read(value)
    return number and frequency.channel(number)
end

exports("channelOf", channelOf)

exports("frequencyOf", function(channel)
    channel = math.tointeger(tonumber(channel))
    return channel and frequency.text(channel) or nil
end)

--@ A room of a script, it stays until the script deletes it or stops. Nobody owns it, or the player in options.owner
---@param options table { frequency, password, job, label, owner }
---@return integer|nil channel, string|nil why
exports("createRoom", function(options)
    local script = GetInvokingResource() or GetCurrentResourceName()
    if not F.window or type(options) ~= "table" then
        return nil, "room_off"
    end
    local number = frequency.read(options.frequency)
    local why = badChannel(number, nil, true)
    if why then
        return nil, why
    end
    local owner = math.tointeger(tonumber(options.owner))
    if owner and not GetPlayerName(owner) then
        return nil, "refused"
    end
    why = rooms.full(nil)
    if why then
        return nil, why
    end
    local text = options.password
    local password = text and RadioSettings.password({ password = { min = 1, max = 64 } }, tostring(text)) or nil
    if text and not password then
        return nil, "room_bad_password"
    end
    local channel, job = frequency.channel(number), type(options.job) == "string" and options.job or nil
    local room = rooms.add(channel, owner, password, job, script)
    room.label = type(options.label) == "string" and options.label or job
    main.guard(channel, true)
    return channel
end)

---@param value integer|string the channel, or the frequency as text
exports("deleteRoom", function(value)
    local channel = channelOf(value)
    return channel ~= nil and close(channel, "room_gone")
end)

---@param changes table { frequency, password, job, label }, password and job can be false to take them away
---@return boolean done, string|nil why
exports("changeRoom", function(value, changes)
    local channel = channelOf(value)
    local room = channel and rooms.at(channel)
    if not room or type(changes) ~= "table" then
        return false, "room_none"
    end
    local number = changes.frequency ~= nil and (frequency.read(changes.frequency) or -1) or nil
    local why = number and badChannel(number, channel)
    if why then
        return false, why
    end
    local password = changes.password and RadioSettings.password({ password = { min = 1, max = 64 } }, tostring(changes.password)) or nil
    if changes.password and not password then
        return false, "room_bad_password"
    end
    local job = type(changes.job) == "string" and changes.job or nil
    local label = changes.label
    if label == nil then
        label = changes.job ~= nil and job or room.label
    end
    apply(room, {
        channel = number and frequency.channel(number) or nil,
        setPassword = changes.password ~= nil,
        password = password,
        setJob = changes.job ~= nil or changes.label ~= nil,
        job = changes.job == nil and room.job or job,
        label = type(label) == "string" and label or nil,
    })
    return true
end)

exports("getRoom", function(value)
    local channel = channelOf(value)
    local room = channel and rooms.at(channel)
    return room and tell(room) or nil
end)

exports("getRooms", function()
    local out = {}
    for _, room in rooms.each() do
        out[#out + 1] = tell(room)
    end
    table.sort(out, function(a, b)
        return a.channel < b.channel
    end)
    return out
end)

--@ 1 to Config.Avatars, "phone" or 0 for none
---@return boolean done, string|nil why
exports("setPicture", function(playerId, value)
    playerId = math.tointeger(tonumber(playerId))
    if not playerId or not GetPlayerName(playerId) then
        return false
    end
    local why = RadioFaces.choose(playerId, value, true)
    return why == nil, why
end)

exports("getPicture", function(playerId)
    playerId = math.tointeger(tonumber(playerId))
    return playerId and GetPlayerName(playerId) and RadioFaces.choice(playerId) or nil
end)

return Hall
