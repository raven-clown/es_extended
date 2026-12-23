local world

local function boot(change, kvp)
    world = { exported = {}, events = {}, threads = {}, page = {}, sent = {}, commands = {}, maps = {}, kvp = kvp or {}, nui = {}, state = {}, told = {},
        ran = {}, props = {}, me = { group = "user", job = { name = "police", grade = 0 } } }
    GetCurrentResourceName = function() return "raven_radiolist" end
    GetInvokingResource = function() return world.invoking end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = AddEventHandler
    TriggerServerEvent = function(name, ...) world.sent[#world.sent + 1] = { name, ... } end
    TriggerEvent = function(name, text, kind) world.told[#world.told + 1] = text end
    AddStateBagChangeHandler = function(key, bag, fn) world.changed = function(value)
        eq({ key, bag }, { "radioChannel", "player:1" })
        fn(bag, key, value)
        world.state.radioChannel = value
    end end
    LocalPlayer = { state = world.state }
    PlayerId = function() return 0 end
    GetPlayerServerId = function() return 1 end
    IsPauseMenuActive = function() return world.paused and 1 or false end
    IsNuiFocused = function() return world.busy and 1 or false end
    SetNuiFocus = function(on) world.focus = on end
    ExecuteCommand = function(command) world.ran[#world.ran + 1] = command end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    RegisterKeyMapping = function(name, _, _, key) world.maps[name] = key end
    GetResourceKvpInt = function(key) return world.kvp[key] or 0 end
    SetResourceKvpInt = function(key, value) world.kvp[key] = value end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() if coroutine.isyieldable() then coroutine.yield() end end
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "pma-voice" then
                return { setVoiceProperty = function(_, key, value) world.props[key] = value end }
            end
            return { getSharedObject = function()
                return {
                    IsPlayerLoaded = function() return world.me ~= nil end,
                    GetPlayerData = function() return world.me end,
                    SearchInventory = function() return world.item end,
                }
            end }
        end,
    })
    Config = nil
    for _, path in ipairs({
        "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/notice.lua", "raven_radiolist/config/config.general.lua",
        "raven_radiolist/config/config.channels.lua", "raven_radiolist/config/config.look.lua", "raven_radiolist/config/config.locale.lua",
        "raven_radiolist/config/config.events.lua", "raven_radiolist/shared/domain/tags.lua", "raven_radiolist/shared/domain/rules.lua",
        "raven_radiolist/shared/domain/book.lua", "raven_radiolist/config/functions/config.framework.client.lua",
        "raven_radiolist/config/functions/config.voice.client.lua", "raven_radiolist/config/functions/config.functions.client.lua",
    }) do
        load_module(path)
    end
    if change then change(Config) end
    for _, name in ipairs({ "page", "main", "radio" }) do
        load_module("raven_radiolist/client/" .. name .. ".lua")
    end
end

local function fire(name, ...)
    for _, fn in ipairs(world.events[name] or {}) do fn(...) end
end

local function nui(name, data)
    local answer
    world.nui[name](data or {}, function(value) answer = value end)
    return answer
end

local function list(...) fire("raven_radiolist:list", ...) end
local function talk(...) fire("pma-voice:setTalkingOnRadio", ...) end

--@ The messages the page got since the last call, or the last one with this action
local function got(action)
    local page = world.page
    world.page = {}
    if not action then
        return page
    end
    for i = #page, 1, -1 do
        if page[i].action == action then return page[i] end
    end
end

--@ The channel the client asked the server for since the last call
local function asked()
    local last = world.sent[#world.sent]
    world.sent = {}
    return last and last[1] == "raven_radiolist:join" and last[2] or nil
end

test("radiolist client: the list waits for the page", function()
    boot()
    eq(world.sent[1][1], "raven_radiolist:ready")
    list(4, { 1, 3, "Ann", 2, 0, "~r~Bob^1" })
    eq(#world.page, 0)
    local setup = nui("ready")
    eq(setup.texts.title, Config.Locale.title)
    eq({ setup.min, setup.max, setup.key }, { 1, 999, "F3" })
    local page = got()
    eq(page[1].action, "list")
    eq({ page[1].channel, page[1].label, #page[1].rows }, { 4, "Emergency", 2 })
    eq(page[2].visible, true)
    for _, row in ipairs(page[1].rows) do
        if row.id == 1 then
            eq({ row.own, row.tag.text }, { true, "PD" })
        else
            eq(row.name, "Bob")
        end
    end
end)

test("radiolist client: who talks, also before the name came", function()
    boot()
    nui("ready")
    got()
    fire("pma-voice:syncRadioData", { [1] = false, [2] = true })
    eq(#got(), 0)
    list(7, { 2, 0, "Bob" })
    eq(got("list").rows[1].talking, true)
    talk(2, true)
    eq(#got(), 0)
    talk(2, false)
    eq(got()[1].on, false)
    talk(2, true)
    got()
    fire("pma-voice:removePlayerFromRadio", 2)
    eq(got()[1].on, false)
    talk(2, true)
    got()
    fire("pma-voice:syncRadioData", { [1] = false })
    eq(got()[1].on, false)
end)

test("radiolist client: the own voice", function()
    boot()
    nui("ready")
    list(7, { 1, 0, "Ann" })
    got()
    fire("pma-voice:radioActive", true)
    local page = got()
    eq({ page[1].id, page[1].on }, { 1, true })
end)

test("radiolist client: changes and the end of the channel", function()
    boot()
    nui("ready")
    fire("raven_radiolist:change", { 9, 0, "Eve" }, {})
    list(7, { 1, 0, "Ann", 2, 0, "Bob" })
    got()
    fire("raven_radiolist:change", { 3, 1, "Cid" }, { 2 })
    local page = got()
    eq({ page[1].rows[1].name, page[1].gone[1] }, { "Cid", 2 })
    eq(#world.exported.getMembers(), 2)
    fire("raven_radiolist:off")
    eq(got("mode").visible, false)
end)

test("radiolist client: without the own name", function()
    boot(function(config) config.ShowSelf = false end)
    nui("ready")
    list(7, { 1, 0, "Ann", 2, 0, "Bob" })
    eq(#got("list").rows, 1)
end)

test("radiolist client: the key goes through the lists and the choice is kept", function()
    boot()
    nui("ready")
    eq({ world.maps.radio, world.maps.radiolist }, { "F3", "MINUS" })
    got()
    world.commands.radiolist()
    eq(#got(), 0)
    list(7, { 1, 0, "Ann" })
    world.commands.radiolist()
    local mode = got("mode")
    eq({ mode.mode, mode.visible }, { "talking", true })
    world.commands.radiolist()
    mode = got("mode")
    eq({ mode.mode, mode.visible }, { "hidden", false })
    boot(nil, world.kvp)
    eq(RadioList.mode(), "hidden")
    nui("mode", { mode = "all" })
    eq(RadioList.mode(), "all")
    nui("mode", { mode = "nonsense" })
    eq(RadioList.mode(), "all")
end)

test("radiolist client: the pause menu and other resources cover it", function()
    boot()
    nui("ready")
    list(7, { 1, 0, "Ann" })
    got()
    world.paused = true
    assert(coroutine.resume(world.threads[1]))
    eq(got("mode").visible, false)
    world.paused = false
    assert(coroutine.resume(world.threads[1]))
    eq(got("mode").visible, true)
    world.invoking = "phone"
    world.exported.hide(true)
    eq(world.exported.isShown(), false)
    fire("onClientResourceStop", "phone")
    eq(world.exported.isShown(), true)
end)

test("radiolist client: only one look at the menus runs", function()
    boot()
    nui("ready")
    list(7, { 1, 0, "Ann" })
    list(6, { 1, 0, "Ann" })
    eq(#world.threads, 1)
    fire("raven_radiolist:off")
    assert(coroutine.resume(world.threads[1]))
    list(6, { 1, 0, "Ann" })
    eq(#world.threads, 2)
end)

test("radio window: opens with the last channel and closes once the player is on one", function()
    boot(nil, { channel = 42 })
    nui("ready")
    world.commands.radio(0, {})
    local open = got("open")
    eq({ open.channel, open.value, #open.buttons, open.clicks }, { 0, 42, 3, true })
    eq({ world.focus, world.ran[1] }, { true, "-radiotalk" })
    nui("join", { channel = 7 })
    eq(asked(), 7)
    eq(world.exported.isOpen(), true)
    world.changed(7)
    eq({ world.exported.isOpen(), world.focus, world.kvp.channel }, { false, false, 7 })
    eq(got("tuned").channel, 7)
    eq(world.exported.getChannel(), 7)
    world.commands.radio(0, {})
    eq(got("open").value, 7)
    nui("leave")
    eq(asked(), 0)
    world.changed(0)
    eq(world.exported.isOpen(), true)
    nui("close")
    eq(world.focus, false)
end)

test("radio window: why a channel is refused shows in it, and as a message without it", function()
    boot()
    nui("ready")
    world.commands.radio(0, {})
    nui("join", { channel = 5000 })
    eq(got("error").text, "Choose a channel from 1 to 999")
    eq(asked(), nil)
    local notice = RavenNotice.new(Config.Locale)
    fire("raven_radiolist:notice", notice.pack("restricted", "error"))
    eq(got("error").text, Config.Locale.restricted)
    eq(#world.told, 0)
    nui("close")
    fire("raven_radiolist:notice", notice.pack("restricted", "error"))
    eq(world.told[1], Config.Locale.restricted)
end)

test("radio window: the command goes to a channel by itself", function()
    boot()
    nui("ready")
    world.commands.radio(0, { "12" })
    eq(asked(), 12)
    world.commands.radio(0, { "0" })
    eq(asked(), 0)
    world.commands.radio(0, { "abc" })
    world.commands.radio(0, { "1.5" })
    eq(asked(), nil)
    eq(#world.told, 2)
    eq(world.exported.isOpen(), false)
end)

test("radio window: does not open without a character, an item, or over another window", function()
    boot(function(config) config.Item = "radio" end)
    world.item = 1
    world.commands.radio(0, {})
    eq(world.exported.isOpen(), false)
    nui("ready")
    world.busy = true
    world.commands.radio(0, {})
    eq(world.exported.isOpen(), false)
    world.busy, world.item = false, nil
    world.commands.radio(0, {})
    eq({ world.exported.isOpen(), world.told[1] }, { false, Config.Locale.no_item })
    world.item = 1
    local me = world.me
    world.me = nil
    world.commands.radio(0, {})
    eq(world.exported.isOpen(), false)
    world.me = me
    fire("raven_radiolist:open")
    eq(world.exported.isOpen(), true)
    world.item = 0
    assert(coroutine.resume(world.threads[#world.threads]))
    eq({ world.exported.isOpen(), world.focus }, { false, false })
end)

test("radio window: closes when the player dies or goes back to the characters", function()
    boot()
    nui("ready")
    world.commands.radio(0, {})
    world.state.isDead = true
    assert(coroutine.resume(world.threads[#world.threads]))
    eq(world.exported.isOpen(), false)
    world.commands.radio(0, {})
    eq(world.exported.isOpen(), false)
    world.state.isDead = false
    world.commands.radio(0, {})
    fire("esx:onPlayerLogout")
    eq(world.exported.isOpen(), false)
end)

test("radio window: the click sound is kept", function()
    boot()
    nui("ready")
    nui("clicks", { on = false })
    eq({ world.props.micClicks, world.kvp.clicks }, { false, 2 })
    world.commands.radio(0, {})
    eq(got("open").clicks, false)
end)

test("radio: who hides the list gets a message", function()
    boot(function(config) config.ListAtStart = "hidden" end)
    nui("ready")
    world.changed(7)
    world.changed(7)
    world.changed(0)
    eq(world.told, { "Radio channel 7", Config.Locale.left })
end)

test("radio: a channel without a list says that the player is on it", function()
    boot()
    nui("ready")
    world.changed(7)
    eq(#world.told, 0)
    assert(coroutine.resume(world.threads[#world.threads]))
    eq(world.told[1], "Radio channel 7")
    list(8, { 1, 0, "Ann" })
    world.changed(8)
    assert(coroutine.resume(world.threads[#world.threads]))
    eq(#world.told, 1)
    world.changed(9)
    world.changed(0)
    assert(coroutine.resume(world.threads[#world.threads]))
    eq(world.told[2], Config.Locale.left)
    eq(#world.told, 2)
end)

test("radio: the item waits until the inventory is closed", function()
    boot()
    nui("ready")
    world.busy = true
    fire("raven_radiolist:open")
    local waiting = world.threads[#world.threads]
    assert(coroutine.resume(waiting))
    eq(world.exported.isOpen(), false)
    fire("raven_radiolist:open")
    eq(world.threads[#world.threads], waiting)
    world.busy = false
    assert(coroutine.resume(waiting))
    eq(world.exported.isOpen(), true)
end)

test("radio: back on the same channel at once is one message", function()
    boot()
    nui("ready")
    world.changed(7)
    local first = world.threads[#world.threads]
    world.changed(0)
    world.changed(7)
    assert(coroutine.resume(first))
    assert(coroutine.resume(world.threads[#world.threads]))
    eq(world.told, { Config.Locale.left, "Radio channel 7" })
end)

test("radio: the talk key comes up when the server takes the player off", function()
    boot()
    fire("raven_radiolist:release")
    eq(world.ran[1], "-radiotalk")
end)

test("radio: gives the mouse back when the resource stops, and says why a dead player gets no radio", function()
    boot()
    nui("ready")
    world.commands.radio(0, {})
    fire("onResourceStop", "other")
    eq(world.focus, true)
    fire("onResourceStop", "raven_radiolist")
    eq(world.focus, false)
    world.state.isDead = true
    world.commands.radio(0, {})
    eq(world.told[1], Config.Locale.not_now)
end)

test("radio: asks for the channel again after a restart of the voice resource", function()
    boot()
    nui("ready")
    world.changed(7)
    asked()
    fire("onClientResourceStop", "pma-voice")
    fire("onClientResourceStart", "pma-voice")
    eq(asked(), 7)
    fire("onClientResourceStart", "pma-voice")
    eq(asked(), nil)
end)
