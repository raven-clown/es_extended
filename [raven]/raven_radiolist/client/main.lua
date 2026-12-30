RadioList = {}

local OWN <const> = GetCurrentResourceName()
local MODES <const> = { "all", "talking", "hidden" }

local tags = RadioTags.new(Config.Tags)
local ownId = GetPlayerServerId(PlayerId())
local page = RadioPage.send

--@ The number of the channel, nil without one, and { [playerId] = { name, tag } }
local channel, members = nil, {}
--@ { [playerId] = true }, from the voice resource. It may know somebody before the server sent the name
local talking = {}
local mode = 1
local covered, watching, open = false, false, false
--@ The resources that want no list on screen
local hiders = {}

--@ Natives answer 1, not true
local function yes(value)
    return value and value ~= 0 or false
end

local function row(playerId)
    local member = members[playerId]
    return { id = playerId, name = member.name, tag = tags.read(member.tag), own = playerId == ownId, talking = talking[playerId] == true }
end

local function rows(ids)
    local out = {}
    for i = 1, #ids do
        if members[ids[i]] and (Config.ShowSelf or ids[i] ~= ownId) then
            out[#out + 1] = row(ids[i])
        end
    end
    return out
end

local function everyone()
    local ids = {}
    for id in pairs(members) do
        ids[#ids + 1] = id
    end
    return ids
end

local function visible()
    return channel ~= nil and MODES[mode] ~= "hidden" and (open or not covered and next(hiders) == nil)
end

local function sendMode()
    page({ action = "mode", visible = visible(), mode = MODES[mode] })
end

local function sendList()
    if channel then
        page({ action = "list", channel = RadioPage.frequency.text(channel), label = RadioPage.book.label(channel), rows = rows(everyone()) })
    end
    sendMode()
end

--@ Looks for menus only while there is a list
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while channel do
            local now = yes(RavenHooks.ask("Covered", false))
            if now ~= covered then
                covered = now
                sendMode()
            end
            Wait(500)
        end
        watching = false
    end)
end

---@param list table { id, tag, name, id, tag, name }
---@return integer[]
local function take(list)
    local ids = {}
    for i = 1, #list, 3 do
        local id = list[i]
        members[id] = { tag = list[i + 1], name = tostring(RavenHooks.ask("ShowName", list[i + 2], id, list[i + 2])) }
        ids[#ids + 1] = id
    end
    return ids
end

RegisterNetEvent("raven_radiolist:list", function(number, list)
    channel, members = number, {}
    take(list)
    sendList()
    watch()
end)

RegisterNetEvent("raven_radiolist:change", function(list, gone)
    if not channel then
        return
    end
    for i = 1, #gone do
        members[gone[i]], talking[gone[i]] = nil, nil
    end
    page({ action = "change", rows = rows(take(list)), gone = gone })
end)

RegisterNetEvent("raven_radiolist:off", function()
    channel, members, talking = nil, {}, {}
    sendMode()
end)

local function setTalking(playerId, on)
    on = yes(on)
    if (talking[playerId] == true) == on then
        return
    end
    talking[playerId] = on or nil
    if members[playerId] then
        page({ action = "talk", id = playerId, on = on })
    end
end

RegisterNetEvent(Config.VoiceRoute.talking, setTalking)

for _, event in ipairs({ Config.VoiceRoute.added, Config.VoiceRoute.removed }) do
    RegisterNetEvent(event, function(playerId)
        setTalking(playerId, false)
    end)
end

RegisterNetEvent(Config.VoiceRoute.joined, function(list)
    local now = {}
    for id, on in pairs(type(list) == "table" and list or {}) do
        now[tonumber(id)] = yes(on) or nil
    end
    local quiet = {}
    for id in pairs(talking) do
        if not now[id] then
            quiet[#quiet + 1] = id
        end
    end
    for i = 1, #quiet do
        setTalking(quiet[i], false)
    end
    for id in pairs(now) do
        setTalking(id, true)
    end
end)

AddEventHandler(Config.VoiceRoute.self, function(on)
    setTalking(ownId, on)
end)

function RadioList.mode()
    return MODES[mode]
end

---@param name string "all", "talking" or "hidden"
function RadioList.setMode(name)
    for i = 1, #MODES do
        if MODES[i] == name then
            mode = i
            RadioPage.remember("list", i)
            return sendMode()
        end
    end
end

--@ Whether the player reads this channel in the list
function RadioList.shows(number)
    return channel == number and MODES[mode] ~= "hidden"
end

--@ The list stands next to the open radio whatever covers it
function RadioList.setOpen(value)
    open = value
    sendMode()
end

local saved = RadioPage.recall("list")
for i = 1, #MODES do
    if saved == i or saved == 0 and MODES[i] == Config.ListAtStart then
        mode = i
    end
end

RadioPage.bind(Config.Keys and Config.Keys.list, Config.Locale.key_list, function()
    --@ Off the radio nobody would see what the key did
    if channel then
        RadioList.setMode(MODES[mode % #MODES + 1])
    end
end)

RadioPage.onReady(sendList)

--@ The list comes back when no resource hides it any more
exports("hide", function(value)
    hiders[GetInvokingResource() or OWN] = value ~= false or nil
    sendMode()
end)

exports("isShown", visible)

--@ { { id, name, talking } } of everyone in the list
exports("getMembers", function()
    local out = {}
    for id, member in pairs(members) do
        out[#out + 1] = { id = id, name = member.name, talking = talking[id] == true }
    end
    return out
end)

AddEventHandler("onClientResourceStop", function(resource)
    if hiders[resource] then
        hiders[resource] = nil
        sendMode()
    end
end)

TriggerServerEvent("raven_radiolist:ready")
