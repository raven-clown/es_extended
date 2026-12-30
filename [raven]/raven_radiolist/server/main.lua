local JOIN_EVERY <const> = 250
--@ After a start other scripts first let their players in again, nobody is taken off a channel before that
local GRACE <const> = 3000
--@ The states still have the old channels for a while after the voice resource started
local SETTLE <const> = 10000
--@ How long after a start a player may be on a channel while their character still loads
local LOADING <const> = 60000
--@ With more channels than this only the restricted ones are looked through after a start
local MOST <const> = 10000
--@ How often empty rooms are looked for
local SWEEP <const> = 1000

local channels = RadioChannels.new()
local tags = RadioTags.new(Config.Tags)
local book = RadioBook.new(Config.Channels)
local notice = RavenNotice.new(Config.Locale)
local Hall <const> = RadioHall
local frequency = Hall.frequency

--@ Players to look at again. A change of the channel, the job or the name only marks them
local marked = {}
--@ Players whose client asked for the list. Before that nothing is sent, their script may not run yet
local ready = {}
--@ Which look at a player is the newest one. A hook may wait, what an older look found out is thrown away
local turns, turn = {}, 0
local warned, joinedAt = {}, {}
--@ Channels a player may be on. heard comes from their state, wanted from what their client asked the voice resource for.
--@ Both only say where to look
local heard, wanted = {}, {}
--@ [playerId] = { [channel] = true } a client asked the voice resource for past the radio, until the rules looked at it
local unasked = {}
--@ let: [playerId] = { [channel] = the resource that let the player in }, stays when they leave the channel
--@ placed: [playerId] = { channel, owner }, ends when they leave the channel
local let, placed = {}, {}
local startedAt, settledAt = GetGameTimer(), 0
--@ What the voice resource said about the channels during this round of looks, one question is enough for everyone on a channel
local answers = {}

local function mark(playerId)
    playerId = tonumber(playerId)
    if playerId and playerId > 0 then
        marked[playerId] = true
    end
end

local function say(playerId, key, kind, ...)
    TriggerClientEvent("raven_radiolist:notice", playerId, notice.pack(key, kind, ...))
end

--@ The range is only in one of the texts
local function sayWhy(playerId, why)
    if why == "bad_channel" then
        say(playerId, why, "error", book.min, book.max)
    else
        say(playerId, why, "error")
    end
end

--@ The arguments are packed once for all of them
local function send(event, players, ...)
    local payload = msgpack.pack_args(...)
    for i = 1, #players do
        TriggerClientEventInternal(event, players[i], payload, #payload)
    end
end

local function log(playerId, channel, before)
    if before then
        Config.FrameworkLog("Left a radio channel", ("Channel %s"):format(frequency.text(before)), playerId)
    end
    if channel then
        Config.FrameworkLog("Joined a radio channel", ("Channel %s"):format(frequency.text(channel)), playerId)
    end
end

--@ What a client writes in its state can be anything, also NaN. The voice resource takes numbers below 0 as channels too
---@param known table Answers of the voice resource that still count
local function isOn(playerId, channel, known)
    if type(channel) ~= "number" or channel == 0 or channel ~= channel then
        return false
    end
    if not known[channel] then
        local ok, answer = pcall(Config.VoiceMembers, channel)
        known[channel] = ok and type(answer) == "table" and answer or {}
    end
    return known[channel][playerId] ~= nil
end

--@ The channel the voice resource has the player on. Their own state may say something else, that one a client can write
local function channelOf(playerId)
    if not Config.VoiceRuns() then
        return nil
    end
    local says, found = Config.VoiceChannel(playerId), nil
    for _, channel in pairs({ says, wanted[playerId] or 0, heard[playerId] or 0, channels.channel(playerId) }) do
        if isOn(playerId, channel, answers) then
            found = channel
            break
        end
    end
    if says ~= (found or 0) and not warned[playerId] and GetGameTimer() >= settledAt then
        warned[playerId] = true
        Console.warning("channels", "%s (%s) has channel %s in their state but is on %s",
            GetPlayerName(playerId) or "?", playerId, says, found or "none")
    end
    return found
end

local function mayAlways(playerId, channel)
    return let[playerId] ~= nil and let[playerId][channel] ~= nil or placed[playerId] ~= nil and placed[playerId].channel == channel
end

---@return string? why The key of the text that says why not
local function refuses(playerId, channel, person)
    if Config.Item and not Config.FrameworkHasItem(playerId, Config.Item) then
        return "no_item"
    end
    if mayAlways(playerId, channel) then
        return nil
    end
    if not book.allows(channel, person) then
        return "restricted"
    end
    --@ The channel of a room that is gone, nothing would guard it any more
    if frequency.isRoom(channel) and not Hall.has(channel) then
        return "room_none"
    end
    return Hall.refuses(channel, playerId, person)
end

--@ The rules for a channel a player chose by themself. The hook may wait
---@return string? why
local function refusesChoice(playerId, channel, person)
    local always = mayAlways(playerId, channel)
    if not always and not book.valid(channel) and not Hall.has(channel) then
        return frequency.isRoom(channel) and "room_none" or "bad_channel"
    end
    local why = refuses(playerId, channel, person)
    if why or always then
        return why
    end
    local allowed, reason = RavenHooks.allow("CanJoin", playerId, channel, person)
    if not allowed then
        return type(reason) == "string" and reason or "restricted"
    end
end

--@ What the voice resource asks before anyone comes to a restricted channel
local function guard(channel)
    return function(playerId)
        local person = Config.FrameworkPerson(playerId)
        return person ~= nil and refuses(playerId, channel, person) == nil
    end
end

---@return boolean done
local function setGuard(channel, on)
    local ok, err = pcall(Config.VoiceGuard, channel, on and guard(channel) or nil)
    if not ok then
        Console.error("voice", "the rules of the channels are not checked by %s: %s", Config.VoiceRoute.resource, tostring(err))
    end
    return ok
end

local function guardAll(on)
    if not Config.VoiceRuns() then
        return
    end
    for _, list in ipairs({ book.restricted(), Hall.channels() }) do
        for _, channel in ipairs(list) do
            if not setGuard(channel, on) then
                return
            end
        end
    end
end

---@return boolean
local function join(playerId, channel)
    if not Config.VoiceRuns() then
        return false
    end
    --@ The voice resource does not see the talk key come up any more once the player is off the channel
    if channel == 0 then
        TriggerClientEvent("raven_radiolist:release", playerId)
    end
    wanted[playerId], unasked[playerId] = channel, nil
    if placed[playerId] and placed[playerId].channel ~= channel then
        placed[playerId] = nil
    end
    local ok, err = pcall(Config.VoiceJoin, playerId, channel)
    answers = {}
    if not ok then
        Console.error("voice", "%s did not take channel %s: %s", Config.VoiceRoute.resource, channel, tostring(err))
        return false
    end
    mark(playerId)
    return channel == 0 or isOn(playerId, channel, {})
end

local function nameOf(playerId, person)
    local name = RavenHooks.ask("Name", nil, playerId, person)
    return type(name) == "string" and name or GetPlayerName(playerId) or tostring(playerId)
end

local function look(playerId)
    turn = turn + 1
    local mine = turn
    turns[playerId] = mine
    local channel, now = channelOf(playerId), GetGameTimer()
    if not channel and not marked[playerId] then
        unasked[playerId] = nil
    end
    local asked = channel and unasked[playerId] and unasked[playerId][channel]
    if placed[playerId] and placed[playerId].channel ~= channel and Config.VoiceRuns() and now >= settledAt then
        placed[playerId] = nil
    end
    local person = channel and Config.FrameworkPerson(playerId)
    if person and now - startedAt >= GRACE then
        local why = refuses(playerId, channel, person)
        if why then
            why = why == "no_item" and "lost_item" or "lost_channel"
        elseif asked then
            why = refusesChoice(playerId, channel, person)
            --@ The hook may have waited. A no still counts while the player is on this channel, asking again does not help them.
            --@ It does not count any more when a script let them in meanwhile
            if not isOn(playerId, channel, {}) or why and mayAlways(playerId, channel) or not why and turns[playerId] ~= mine then
                return
            end
        end
        if why then
            join(playerId, 0)
            sayWhy(playerId, why)
            person = nil
        elseif not marked[playerId] then
            unasked[playerId] = nil
        end
    elseif channel and not person and (asked or now - startedAt >= LOADING) then
        --@ Nobody listens without a character
        join(playerId, 0)
    end
    local entry
    if person then
        entry = {
            channel = channel,
            name = nameOf(playerId, person),
            tag = (person.onDuty or not Config.TagsOnDuty) and tags.number(person.job) or 0,
            hidden = RadioRules.fits(Config.Hidden, person) or RavenHooks.blocks("Hidden", playerId, channel, person),
            sees = ready[playerId] == true and not RadioRules.fits(Config.NoList, person) and book.names(channel),
        }
    end
    if turns[playerId] ~= mine then
        return
    end
    channel = entry and channel
    local before = channels.channel(playerId)
    channels.put(playerId, entry)
    if channel ~= before then
        log(playerId, channel, before)
        RavenHooks.run("OnChannel", playerId, channel, before)
    end
    Hall.moved(playerId, entry)
end

Hall.connect({
    join = join,
    nameOf = nameOf,
    mark = mark,
    say = say,
    refusesChoice = refusesChoice,
    letIn = mayAlways,
    still = function()
        return not Config.VoiceRuns() or GetGameTimer() < settledAt
    end,
    guard = function(channel, on)
        if Config.VoiceRuns() then
            setGuard(channel, on)
        end
    end,
    --@ The hook CanJoin has a say about a channel the player came to without choosing it
    ask = function(playerId, channel)
        unasked[playerId] = unasked[playerId] or {}
        unasked[playerId][channel] = true
        mark(playerId)
    end,
    --@ A script let the player into the room, and the room has another number now
    carry = function(playerId, from, to)
        if placed[playerId] and placed[playerId].channel == from then
            placed[playerId].channel = to
        end
        if let[playerId] and let[playerId][from] then
            let[playerId][from], let[playerId][to] = nil, let[playerId][from]
        end
    end,
    --@ Whether a script lets anybody onto this channel
    known = function(channel)
        for _, list in pairs(let) do
            if list[channel] then
                return true
            end
        end
        for _, place in pairs(placed) do
            if place.channel == channel then
                return true
            end
        end
        return false
    end,
})

local function publish()
    for _, message in ipairs(channels.flush()) do
        if message.kind == "list" then
            send("raven_radiolist:list", message.to, message.channel, message.add)
        elseif message.kind == "change" then
            send("raven_radiolist:change", message.to, message.add, message.gone)
        else
            send("raven_radiolist:off", message.to)
        end
    end
    Hall.publish(send)
end

RegisterNetEvent("raven_radiolist:join", function(channel)
    local playerId = source
    local now = GetGameTimer()
    if math.type(channel) ~= "integer" or now - (joinedAt[playerId] or -JOIN_EVERY) < JOIN_EVERY then
        return
    end
    joinedAt[playerId] = now
    if channel == 0 then
        join(playerId, 0)
        return
    end
    channel = Hall.roomOn(channel) or channel
    local person = Config.FrameworkPerson(playerId)
    if not person then
        return
    end
    local why = refusesChoice(playerId, channel, person)
    --@ The hook may have waited
    if not GetPlayerName(playerId) or joinedAt[playerId] ~= now then
        return
    end
    if why or not join(playerId, channel) then
        sayWhy(playerId, why or "refused")
    end
end)

AddStateBagChangeHandler(Config.VoiceRoute.state, nil, function(bag, _, value)
    local playerId = tonumber(bag:match("^player:(%d+)$"))
    if playerId then
        if value ~= wanted[playerId] and value ~= heard[playerId] and isOn(playerId, value, {}) then
            heard[playerId] = value
        end
        mark(playerId)
    end
end)

--@ A client can ask the voice resource for a channel past the radio. That one gets the same rules
RegisterNetEvent(Config.VoiceRoute.request, function(channel)
    local playerId = source
    channel = tonumber(channel)
    if not channel or channel ~= channel then
        return
    end
    wanted[playerId], unasked[playerId] = channel, unasked[playerId] or {}
    unasked[playerId][channel] = true
    if placed[playerId] and placed[playerId].channel ~= channel then
        placed[playerId] = nil
    end
    mark(playerId)
end)

RegisterNetEvent("raven_radiolist:ready", function()
    local playerId = source
    if ready[playerId] then
        return
    end
    ready[playerId] = true
    channels.forget(playerId)
    mark(playerId)
end)

AddEventHandler(Config.EventRoute.playerLoaded, mark)
for _, event in ipairs(Config.EventRoute.changed) do
    AddEventHandler(event, mark)
end

--@ The next character does not start on the channel of the last one
AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
    let[playerId], placed[playerId], joinedAt[playerId] = nil, nil, nil
    join(playerId, 0)
    Hall.gone(playerId)
    mark(playerId)
end)

AddEventHandler(Config.EventRoute.itemRemoved, function(playerId, item)
    if Config.Item and item == Config.Item then
        mark(playerId)
    end
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local before = channels.channel(playerId)
    for _, list in ipairs({ marked, ready, turns, warned, joinedAt, heard, wanted, unasked, let, placed }) do
        list[playerId] = nil
    end
    channels.drop(playerId)
    if before then
        log(playerId, nil, before)
        RavenHooks.run("OnChannel", playerId, nil, before)
    end
    Hall.gone(playerId)
end)

--@ Without the voice resource nobody is on a channel. Each client asks for its channel again when it is back
AddEventHandler("onResourceStop", function(resource)
    if resource == Config.VoiceRoute.resource then
        for _, playerId in ipairs(channels.players()) do
            mark(playerId)
        end
    elseif resource == GetCurrentResourceName() then
        Hall.save()
        guardAll(false)
    else
        for playerId, list in pairs(let) do
            for channel, owner in pairs(list) do
                if owner == resource then
                    list[channel] = nil
                    mark(playerId)
                end
            end
        end
        for playerId, place in pairs(placed) do
            if place.owner == resource then
                placed[playerId] = nil
                mark(playerId)
            end
        end
        Hall.scriptStopped(resource)
    end
end)

AddEventHandler("onServerResourceStart", function(resource)
    if resource == Config.VoiceRoute.resource then
        settledAt = GetGameTimer() + SETTLE
        guardAll(true)
    end
end)

CreateThread(function()
    local wait, sweepAt = math.max(50, tonumber(Config.Update) or 200), 0
    while true do
        Wait(wait)
        if next(marked) then
            local list = marked
            marked, answers = {}, {}
            for playerId in pairs(list) do
                if GetPlayerName(playerId) then
                    Citizen.CreateThreadNow(function()
                        look(playerId)
                    end)
                    Hall.check(playerId)
                end
            end
        end
        local now = GetGameTimer()
        if now >= sweepAt and now - startedAt >= GRACE and now >= settledAt and Config.VoiceRuns() then
            sweepAt = now + SWEEP
            Hall.sweep()
        end
        publish()
    end
end)

--@ Names change while someone plays, a script can give them another one
if tonumber(Config.NameSeconds) then
    CreateThread(function()
        while true do
            Wait(math.max(5, tonumber(Config.NameSeconds)) * 1000)
            for i, playerId in ipairs(channels.players()) do
                mark(playerId)
                if i % 50 == 0 then
                    Wait(1000)
                end
            end
        end
    end)
end

if Config.Item then
    Config.FrameworkUsable(Config.Item, function(playerId)
        TriggerClientEvent("raven_radiolist:open", playerId)
    end)
end

local function here(playerId)
    playerId = math.tointeger(tonumber(playerId))
    return playerId and GetPlayerName(playerId) and playerId or nil
end

exports("getChannel", function(playerId)
    return channels.channel(tonumber(playerId)) or 0
end)

exports("getMembers", function(channel)
    return channels.members(tonumber(channel))
end)

--@ Lets a player use a channel whatever its rules say, for a gang or an event. false takes it back. It ends with the resource
--@ that gave it, with the character and when the player leaves
exports("allowChannel", function(playerId, channel, value)
    playerId, channel = here(playerId), math.tointeger(tonumber(channel))
    if not playerId or not channel then
        return false
    end
    local owner, place = GetInvokingResource() or GetCurrentResourceName(), placed[playerId]
    let[playerId] = let[playerId] or {}
    let[playerId][channel] = value ~= false and owner or nil
    if value == false and place and place.channel == channel and place.owner == owner then
        placed[playerId] = nil
    end
    mark(playerId)
    return true
end)

--@ Puts a player on a channel and lets them stay there until they leave it, 0 takes them off. They still need the item
exports("setChannel", function(playerId, channel)
    playerId, channel = here(playerId), math.tointeger(tonumber(channel))
    if not playerId or not channel or channel < 0 then
        return false
    end
    --@ What the player asked for before this does not come through later
    joinedAt[playerId] = nil
    placed[playerId] = channel > 0 and { channel = channel, owner = GetInvokingResource() or GetCurrentResourceName() } or nil
    local done = join(playerId, channel)
    if not done then
        placed[playerId] = nil
    end
    return done
end)

--@ For the hook Hidden, after something it asks about changed
exports("refresh", function(playerId)
    playerId = here(playerId)
    if not playerId then
        return false
    end
    mark(playerId)
    return true
end)

local function everyone()
    for _, playerId in ipairs(GetPlayers()) do
        mark(playerId)
    end
end

--@ Finds players on these channels whose state does not say so
local function search(list)
    for i, channel in ipairs(list) do
        if not Config.VoiceRuns() then
            return
        end
        local ok, answer = pcall(Config.VoiceMembers, channel)
        for playerId in pairs(ok and type(answer) == "table" and answer or {}) do
            if channels.channel(playerId) ~= channel then
                heard[playerId] = channel
                mark(playerId)
            end
        end
        if i % 20 == 0 then
            Wait(100)
        end
    end
end

--@ Everyone who is here already, after a restart of this resource. Again when the rules count, and when all characters are loaded
Hall.restore()
everyone()
CreateThread(function()
    Wait(GRACE)
    everyone()
    local restricted, all = book.restricted(), {}
    if book.max - book.min < MOST then
        for channel = book.min, book.max do
            all[#all + 1] = channel
        end
    end
    search(all)
    search(restricted)
    search(Hall.channels())
    Wait(LOADING)
    everyone()
    while true do
        search(restricted)
        search(Hall.channels())
        Wait(60000)
    end
end)

if Config.VoiceRuns() then
    guardAll(true)
else
    Console.warning("voice", "%s is not running, the radio does nothing until it does", Config.VoiceRoute.resource)
end

Console.loaded(#(Config.Channels and Config.Channels.list or {}), "channels")
