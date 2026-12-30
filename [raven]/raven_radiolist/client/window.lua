RadioWindow = {}

--@ Between the page with the rooms and the server. The page asks, the server answers with a number, and what changes in the rooms
--@ comes by itself while the window is open

--@ The server may wait for a site as long as Config.Pictures.timeout
local ANSWER_MS <const> = 10000

local notice = RavenNotice.new(Config.Locale)
local settings, frequency = RadioPage.settings, RadioPage.frequency
local F <const>, R <const>, P <const> = settings.features, settings.rooms, settings.pictures
local RESOURCE <const> = GetCurrentResourceName()

local opened = false
--@ [number] = fun(why, ...) for the questions without an answer yet
local waiting, number = {}, 0

---@param done fun(why: string|false, ...) why is a text to show and its key follows, false when it was done
local function ask(done, action, ...)
    number = number + 1
    local mine = number
    waiting[mine] = done
    TriggerServerEvent("raven_radiolist:ask", mine, action, ...)
    SetTimeout(ANSWER_MS + (action == "link" and P.timeout or 0), function()
        if waiting[mine] then
            waiting[mine] = nil
            done(Config.Locale.room_no_answer)
        end
    end)
end

RegisterNetEvent("raven_radiolist:answer", function(mine, why, ...)
    local done = waiting[mine]
    if not done then
        return
    end
    waiting[mine] = nil
    if why then
        local text, _, key = notice.read(why, ...)
        done(text, key)
    else
        done(false, ...)
    end
end)

local function api()
    return Config.Pictures and Config.Pictures.url or ("http://%s/%s"):format(GetCurrentServerEndpoint() or "127.0.0.1:30120", RESOURCE)
end

--@ What the page draws: a number for a given picture, or an address
local function face(picture)
    if type(picture) ~= "string" then
        return picture
    end
    local phone = picture:match("^phone/(%w+)$")
    if phone then
        return Config.PhonePictureUrl(phone) or 0
    end
    return ("%s/p/%s.webp"):format(api(), picture)
end

local function show(message)
    if opened then
        RadioPage.send(message)
    end
end

local function roomsOf(list)
    local out = {}
    for i = 1, #list, 4 do
        local flags = list[i + 2]
        out[#out + 1] = {
            channel = list[i], text = frequency.text(list[i]), count = list[i + 1],
            password = flags & 1 ~= 0, job = flags & 2 ~= 0, label = list[i + 3] ~= "" and list[i + 3] or nil,
        }
    end
    return out
end

--@ Channels of the config only come as a number and how many are on it, the page gets the names once
local function countsOf(list, fixed)
    local out = {}
    for i = 1, #list, 2 do
        out[#out + 1] = { channel = list[i], count = list[i + 1], text = fixed and frequency.text(list[i]) or nil, label = fixed and RadioPage.book.label(list[i]) or nil }
    end
    return out
end

local function peopleOf(list)
    local out = {}
    for i = 1, #list, 4 do
        local id, name, flags = list[i], list[i + 1], list[i + 2]
        out[#out + 1] = {
            id = id, name = tostring(RavenHooks.ask("ShowName", name, id, name)),
            muted = flags & 1 ~= 0, deaf = flags & 2 ~= 0, picture = face(list[i + 3]),
        }
    end
    return out
end

RegisterNetEvent("raven_radiolist:rooms", function(rooms, fixed)
    show({ action = "rooms", rooms = roomsOf(rooms), fixed = countsOf(fixed, true) })
end)

RegisterNetEvent("raven_radiolist:some", function(rooms, counts, gone)
    show({ action = "some", rooms = roomsOf(rooms), counts = countsOf(counts), gone = gone })
end)

RegisterNetEvent("raven_radiolist:people", function(channel, people, talking)
    show({ action = "people", channel = channel, people = peopleOf(people), talking = talking })
end)

RegisterNetEvent("raven_radiolist:person", function(channel, people, gone)
    show({ action = "person", channel = channel, people = peopleOf(people), gone = gone })
end)

RegisterNetEvent("raven_radiolist:talk", function(channel, ids)
    show({ action = "talking", channel = channel, ids = ids })
end)

RegisterNetEvent("raven_radiolist:own", function(channels)
    show({ action = "own", channels = channels })
end)

RegisterNetEvent("raven_radiolist:fold", function(channel)
    show({ action = "fold", channel = channel })
end)

RegisterNetEvent("raven_radiolist:moved", function(from, to)
    show({ action = "moved", from = from, to = to, text = frequency.text(to) })
end)

--@ What the page has to know once
---@return table|nil
function RadioWindow.setup()
    if not F.window then
        return nil
    end
    return {
        features = F,
        min = frequency.text(frequency.channel(frequency.min)), max = frequency.text(frequency.channel(frequency.max)), decimals = frequency.decimals,
        password = R.password, avatars = settings.avatars, side = P.side, size = P.size, api = api(),
    }
end

--@ The job this player could lock a room to
local function jobOf(me)
    return F.jobRooms and RadioSettings.locks(R, me.job) and (me.jobLabel or me.job) or nil
end

---@param me table What Config.FrameworkMe gave
---@param channel integer
function RadioWindow.open(me, channel)
    opened = true
    RadioPage.send({
        action = "window", id = GetPlayerServerId(PlayerId()), job = jobOf(me), channel = channel, text = frequency.text(channel), label = RadioPage.book.label(channel),
        muted = RadioQuiet.muted(), deaf = RadioQuiet.deaf(),
        room = frequency.isRoom(channel), clicks = GetResourceKvpInt("clicks") ~= 2,
        --@ Hidden until there is a phone that can answer
        phone = F.phonePicture and Config.PhonePictureUrl("") ~= nil,
    })
    ask(function(why, name, picture)
        if why then
            return show({ action = "failed", text = why })
        end
        show({ action = "me", name = tostring(RavenHooks.ask("ShowName", name, GetPlayerServerId(PlayerId()), name)), picture = face(picture) })
    end, "open")
end

function RadioWindow.close()
    if opened then
        opened = false
        TriggerServerEvent("raven_radiolist:closed")
    end
end

--@ Another job, while the window is open
function RadioWindow.job(me)
    show({ action = "job", job = me and jobOf(me) or nil })
end

--@ By frequency, from the command. A room with a password takes it as a second word
---@param text string
---@param password string|nil
---@param done fun(why: string|false)
function RadioWindow.enter(text, password, done)
    ask(done, "enter", text, password or false)
end

local function text(value)
    return type(value) == "string" and value or false
end

--@ How each question of the page goes to the server
local ACTIONS <const> = {
    look = function(data) return math.tointeger(data.channel) or 0 end,
    create = function(data) return text(data.frequency), text(data.password), data.lock == true end,
    enter = function(data) return text(data.frequency), text(data.password) end,
    change = function(data)
        --@ What is missing stays as it is, an empty password takes it away
        local lock = data.lock
        if type(lock) ~= "boolean" then lock = nil end
        return math.tointeger(data.channel), { frequency = type(data.frequency) == "string" and data.frequency or nil, password = data.password, lock = lock }
    end,
    delete = function(data) return math.tointeger(data.channel) end,
    picture = function(data) return type(data.value) == "string" and data.value or math.tointeger(data.value) end,
    link = function(data) return text(data.url) end,
    ticket = function(data) return math.tointeger(data.bytes) end,
}

RegisterNUICallback("ask", function(data, cb)
    local read = ACTIONS[data.action]
    if not read or not opened then
        return cb({ why = Config.Locale.refused })
    end
    ask(function(why, value)
        if why then
            return cb({ why = why, code = value })
        end
        cb({ value = data.action == "picture" and face(value) or value })
    end, data.action, read(data))
end)

RegisterNUICallback("quiet", function(data, cb)
    cb(1)
    if type(data.muted) == "boolean" then
        RadioQuiet.setMuted(data.muted)
    end
    if type(data.deaf) == "boolean" then
        RadioQuiet.setDeaf(data.deaf)
    end
end)
