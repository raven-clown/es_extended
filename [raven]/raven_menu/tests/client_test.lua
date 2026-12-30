--@ The real menu functions, character selection and clothing editor of raven_core run here against raven_menu. Each side has
--@ globals of its own, and whatever goes from one to the other is copied like in the game

local world

local function copied(value, seen)
    if type(value) == "function" then
        return function(...)
            local args, out = table.pack(...), nil
            for i = 1, args.n do args[i] = copied(args[i]) end
            local before = world.invoking
            out = table.pack(value(table.unpack(args, 1, args.n)))
            world.invoking = before
            for i = 1, out.n do out[i] = copied(out[i]) end
            return table.unpack(out, 1, out.n)
        end
    elseif type(value) ~= "table" then
        return value
    end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local out = {}
    seen[value] = out
    for key, mine in pairs(value) do out[key] = copied(mine, seen) end
    return out
end

local function joaatOf(name)
    local hash = 0
    for i = 1, #name do hash = (hash * 31 + name:lower():byte(i)) & 0xFFFFFFFF end
    return hash
end

local function side(name)
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.GetCurrentResourceName = function() return name end
    env.GetInvokingResource = function() return world.invoking end
    env.AddEventHandler = function(event, fn)
        world.events[event] = world.events[event] or {}
        table.insert(world.events[event], fn)
    end
    env.RegisterNetEvent = function(event, fn)
        world.net[name .. " " .. event] = true
        if fn then env.AddEventHandler(event, fn) end
    end
    env.TriggerEvent = function(event, ...)
        for _, fn in ipairs(world.events[event] or {}) do fn(...) end
    end
    env.TriggerServerEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    env.CreateThread = function(fn)
        local thread = { co = coroutine.create(fn), at = world.now }
        world.threads[#world.threads + 1] = thread
        local ok, wait = coroutine.resume(thread.co)
        assert(ok, wait)
        thread.at = world.now + (wait or 0)
    end
    env.Wait = function(ms) coroutine.yield(ms) end
    env.SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn } end
    env.GetGameTimer = function() return world.now end
    env.GetResourceState = function(resource) return resource == "raven_notify" and world.notify and "started" or "missing" end
    env.joaat = joaatOf
    env.exports = setmetatable({}, { __call = function(_, key, fn) world.exported[name .. ":" .. key] = fn end })
    env.PlayerPedId = function() return 1 end
    env.PlayerId = function() return 0 end
    env.GetPlayerServerId = function() return 1 end
    return env
end

local function run(env, path)
    local code = __read(path):gsub("`([^`\n]+)`", function(name) return tostring(joaatOf(name)) end)
    local fn, err = load(code, "@" .. path, "t", env)
    assert(fn, err)
    return fn()
end

local PED <const> = {
    "SetEntityVisible", "FreezeEntityPosition", "SetEntityCoords", "SetPedFaceFeature", "SetPedHeadOverlay", "SetPedHeadOverlayColor", "SetPedEyeColor",
    "SetPedHairColor", "SetPedHeadBlendData", "ClearPedProp", "SetPedPropIndex", "SetPedComponentVariation", "RenderScriptCams", "DestroyCam", "PointCamAtCoord",
    "SetCamActive", "DoScreenFadeOut",
}

local function core()
    local env = side("raven_core")
    for i = 1, #PED do env[PED[i]] = function() end end
    env.IsModelInCdimage = function() return true end
    env.GetEntityModel = function() return joaatOf("mp_m_freemode_01") end
    env.CreateCamWithParams = function() return 5 end
    env.GetOffsetFromEntityInWorldCoords = function() return { x = 0, y = 0, z = 0 } end
    env.NetworkIsPlayerActive = function() return false end
    env.GetEntityCoords, env.GetActivePlayers = function() return {} end, function() return {} end
    env.TranslateCap = function(key) return key end
    local function many(count) return function() return count end end
    env.GetNumberOfPedDrawableVariations, env.GetNumberOfPedTextureVariations = many(20), function(_, _, drawable) return drawable == 4 and 9 or 3 end
    env.GetNumberOfPedPropDrawableVariations, env.GetNumberOfPedPropTextureVariations = many(10), many(4)
    env.GetPedHeadOverlayNum, env.GetNumMakeupColors, env.GetNumHairColors = many(15), many(64), many(64)
    env.Config = { DefaultSpawns = { { x = 0, y = 0, z = 0 } } }
    env.ESX = {}
    run(env, "raven_core/config/skin.lua")
    run(env, "raven_core/shared/modules/skin.lua")
    run(env, "raven_core/client/main.lua")
    run(env, "raven_core/client/functions.lua")
    env.ESX.SecureNetEvent = env.AddEventHandler
    env.ESX.ShowNotification = function(text) world.told[#world.told + 1] = text end
    env.ESX.TriggerServerCallback = function(name, cb) cb(name:find("Limit") and 3 or world.characters) end
    run(env, "raven_core/client/modules/skin.lua")
    return env
end

local function menus(change)
    local env = side("raven_menu")
    env.exports = setmetatable({
        raven_core = { getSharedObject = function() return copied(world.core.ESX) end },
        raven_notify = { playSound = function(_, name) world.sounds[#world.sounds + 1] = "notify " .. name end },
    }, { __call = function(_, key, fn) world.exported[key] = fn end })
    env.RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    env.SendNUIMessage = function(message) world.page[#world.page + 1] = copied(message) end
    env.SetNuiFocus = function(on) world.focus = on world.focuses = world.focuses + 1 end
    env.RegisterCommand = function(name, fn) world.commands[name] = fn end
    env.RegisterKeyMapping = function(name, label, _, key) world.maps[name] = { label, key } end
    env.GetControlInstructionalButton = function(_, hash) return world.bound[hash & 0x7FFFFFFF] or "b_1003" end
    env.IsPauseMenuActive = function() return world.paused and 1 or false end
    env.IsNuiFocused = function() return world.busy and 1 or false end
    env.IsNuiFocusKeepingInput = function() return world.keep and 1 or false end
    env.PlaySoundFrontend = function(_, name) world.sounds[#world.sounds + 1] = name end
    env.DisableControlAction = function(_, control) world.off[control] = true end
    for _, path in ipairs({
        "raven_menu/config/config.general.lua", "raven_menu/config/config.features.lua", "raven_menu/config/config.keys.lua", "raven_menu/config/config.menus.lua",
        "raven_menu/config/config.locale.lua", "raven_menu/config/config.events.lua", "raven_menu/shared/domain/settings.lua", "raven_lib/adapters/hooks.lua", "raven_menu/shared/domain/rows.lua",
        "raven_menu/shared/domain/answers.lua", "raven_menu/shared/domain/stack.lua", "raven_menu/config/functions/config.framework.client.lua",
        "raven_menu/config/functions/config.functions.client.lua",
    }) do
        run(env, path)
    end
    if change then change(env.Config) end
    for _, name in ipairs({ "page", "menus", "keys" }) do
        run(env, "raven_menu/client/" .. name .. ".lua")
    end
    return env
end

local function pass(ms)
    local stop = world.now + ms
    while world.now < stop do
        world.now = world.now + 10
        for i = #world.timers, 1, -1 do
            if world.timers[i].at <= world.now then table.remove(world.timers, i).fn() end
        end
        for _, thread in ipairs(world.threads) do
            if thread.at <= world.now and coroutine.status(thread.co) == "suspended" then
                local ok, wait = coroutine.resume(thread.co)
                assert(ok, wait)
                thread.at = world.now + (wait or 0)
            end
        end
    end
end

local function boot(change, late)
    world = {
        now = 1000, events = {}, net = {}, sent = {}, threads = {}, timers = {}, exported = {}, told = {}, nui = {}, page = {}, commands = {}, maps = {}, bound = {}, sounds = {},
        off = {}, characters = {}, focuses = 0,
    }
    world.core = core()
    world.menu = menus(change)
    if not late then world.nui.ready({}, function() end) end
    world.page = {}
end

local function got(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then return world.page[i] end
    end
end

local function key(name)
    world.commands["+raven_menu_" .. name]()
    world.commands["-raven_menu_" .. name]()
    pass(160)
end

local function nui(name, data)
    local answer
    world.nui[name](data or {}, function(value) answer = value end)
    return answer
end

local function fire(event, ...)
    for _, fn in ipairs(world.events[event] or {}) do fn(...) end
end

--@ A script called shop opens a menu through the shared object, like every script does
local function open(kind, name, data, functions, resource)
    functions = functions or {}
    world.invoking = resource or "shop"
    local menu = copied(world.core.ESX.UI.Menu.Open)(kind, "shop", name, data, functions.submit, functions.cancel, functions.change, functions.close)
    world.invoking = nil
    return menu
end

local function rows(count)
    local out = {}
    for i = 1, count do out[i] = { label = "row " .. i, value = i, extra = { deep = i } } end
    return out
end

test("menu client: character selection of the core opens and starts the character", function()
    boot()
    world.characters = { { firstname = "Ann", lastname = "Lee", identifier = "char1:x" }, { firstname = "<b>Bo", lastname = "Ray", identifier = "char2:x" } }
    fire("esx_multicharacter:openMenu")
    local page = got("open")
    eq({ page.kind, page.align, page.title, page.at, #page.rows }, { "default", "center", "Character Selection (2/3)", 1, 3 })
    eq({ page.rows[2].label, page.rows[3].label }, { "<b>Bo Ray", "[Create New Character]" })
    key("back")
    eq(got("close"), nil, "nobody leaves the selection")
    key("down")
    key("enter")
    eq(world.sent[#world.sent], { "esx_multicharacter:setupCharacter", { action = "select", identifier = "char2:x" } })
    eq(got("close").id, page.id)
    eq(world.exported.isOpen(), false)
end)

test("menu client: a new character types two names one after the other", function()
    boot()
    fire("esx_multicharacter:openMenu")
    key("enter")
    pass(20)
    local first = got("open")
    eq({ first.kind, first.title, first.align, first.big, world.focus }, { "dialog", "First Name", "center", false, true })
    eq(nui("submit", { id = first.id }), {})
    eq(got("open").id, first.id, "nothing typed is no name")
    nui("submit", { id = first.id, value = " Ann " })
    local second = got("open")
    eq({ second.title, got("close").id }, { "Last Name", first.id })
    eq({ type(first.key), first.key ~= second.key }, { "string", true }, "the page tells one menu from another")
    pass(20)
    eq({ world.focus, world.focuses }, { true, 1 }, "the cursor stays between the two")
    nui("submit", { id = second.id, value = "Lee" })
    eq(world.sent[#world.sent][2].firstname, "Ann")
    eq(world.sent[#world.sent][2].lastname, "Lee")
    pass(20)
    eq({ world.focus, world.exported.isOpen() }, { false, false })
end)

local function editor()
    fire("esx:playerLoaded", {}, true, { sex = 0, mom = 3, tshirt_1 = 2, torso_1 = 3, torso_2 = 1 })
    fire("esx:skin:session", true, "all", true)
    return got("open")
end

local function rowOf(page, label)
    for i, row in ipairs(page.rows) do
        if row.label == label then return i, row end
    end
end

test("menu client: the clothing editor of the core changes one row and resets its texture without a new menu", function()
    boot()
    local page = editor()
    eq({ page.title, page.align, page.at }, { "skin_menu", "top-left", 1 })
    local top, texture = rowOf(page, "torso_1"), rowOf(page, "torso_2")
    eq({ page.rows[top].value, page.rows[texture].value, page.rows[texture].digits }, { "3", "1", 1 })
    for _ = 1, top - 1 do key("down") end
    eq(got("move").at, top)
    eq(got("refresh"), nil, "moving changes no row")
    world.page = {}
    key("right")
    eq({ got("turn").at, got("turn").row.value, got("turn").by }, { top, "4", 1 })
    local change = got("refresh")
    eq({ #change.rows, change.rows[1][1], change.rows[1][2].value, change.rows[1][2].more, change.at }, { 1, texture, "0", true, top })
    eq({ got("open"), got("close") }, {})
    key("enter")
    local sent
    for _, one in ipairs(world.sent) do if one[1] == "esx:skin:submit" then sent = one[2] end end
    eq({ sent.torso_1, sent.torso_2 }, { 4, 0 })
    eq(world.sent[#world.sent][1], "esx:skin:close")
    eq(got("close").id, page.id)
end)

test("menu client: a held key goes on, gets faster and ends with the key", function()
    boot()
    editor()
    world.page = {}
    world.commands["+raven_menu_down"]()
    pass(300)
    eq(got("move").at, 2)
    eq(got("move").quick, nil)
    pass(1200)
    local at = got("move").at
    eq(at > 10 and at < 20, true, "after 1.5 s at " .. at)
    eq(got("move").quick, true)
    pass(400)
    eq(got("move").at - at > 7, true)
    world.commands["-raven_menu_down"]()
    at = got("move").at
    pass(500)
    eq(got("move").at, at)
end)

test("menu client: a script that takes its time does not leave a key running", function()
    boot()
    local waits = true
    open("default", "slow", { elements = rows(30) }, { change = function() if waits then waits = false coroutine.yield(3000) end end })
    world.menu.CreateThread(world.commands["+raven_menu_down"])
    world.commands["-raven_menu_down"]()
    pass(4000)
    eq(got("move").at, 2)
end)

test("menu client: no loop without a key, and keys do nothing without a menu", function()
    boot()
    local threads = #world.threads
    for _, name in ipairs({ "up", "down", "left", "right", "enter", "back" }) do key(name) end
    eq({ #world.threads, #world.page, #world.sounds }, { threads, 0, 0 })
    open("default", "a", { elements = rows(3) })
    eq(#world.threads, threads)
    world.paused = true
    key("down")
    world.paused, world.busy = false, true
    key("down")
    eq(got("move"), nil)
    world.keep = true
    key("down")
    eq(got("move").at, 2)
end)

test("menu client: scripts get the same data as before", function()
    boot()
    local calls = {}
    local function note(what) return function(data, menu) calls[#calls + 1] = { what = what, data = data, menu = menu } end end
    open("default", "a", { title = "A", elements = { { label = "x", value = 0, type = "slider", max = 3, extra = { deep = 1 } }, { label = "y" } } },
        { submit = note("submit"), cancel = note("cancel"), change = note("change") })
    key("right")
    key("enter")
    local change, submit = calls[1], calls[2]
    eq({ change.what, change.data.current.value, change.data.elements[1].value, change.data._name, change.data._namespace }, { "change", 1, 1, "a", "shop" })
    eq({ submit.what, submit.data.current.label, submit.data.current.extra.deep, submit.data.current.type }, { "submit", "x", 1, "slider" })
    eq({ submit.menu.data.elements[1].value, submit.menu.data.title }, { 1, "A" }, "the framework knows the new value")
    key("down")
    eq({ calls[3].data.current.label, calls[3].data.current.selected, calls[3].data.elements[1].selected }, { "y", true, false })
    key("back")
    eq({ calls[4].what, calls[4].data }, { "cancel", { _namespace = "shop", _name = "a" } })
    eq(world.exported.isOpen("default"), true, "the script closes its menu, nobody else")
    calls[4].menu.close()
    eq(world.exported.isOpen(), false)
end)

test("menu client: refresh and setElements keep the row", function()
    boot()
    local menu = open("default", "a", { title = "A", elements = rows(5) })
    key("down")
    key("down")
    world.page = {}
    menu.refresh()
    eq(#world.page, 0, "nothing new, nothing sent")
    menu.setElement(5, "label", "new")
    menu.setTitle("B")
    menu.refresh()
    local change = got("refresh")
    eq({ change.title, change.at, #change.rows, change.rows[1][1] }, { "B", 3, 1, 5 })
    menu.setElements(rows(2))
    menu.refresh()
    eq({ got("refresh").count, got("refresh").at }, { 2, 2 })
    menu.setElements({})
    menu.refresh()
    key("enter")
    eq({ got("refresh").count, got("press") }, { 0 })
end)

test("menu client: menus lie on each other and the one below comes back at its row", function()
    boot()
    open("default", "a", { elements = rows(5) })
    key("down")
    local b = open("default", "b", { elements = rows(5) })
    key("down")
    key("down")
    eq(got("move").at, 3)
    eq(world.exported.getOpen().name, "b")
    b.close()
    key("down")
    eq({ got("move").at, world.exported.getOpen().name }, { 3, "a" })
end)

test("menu client: a menu answers after one between two others closed", function()
    boot()
    local pressed = 0
    local between = {}
    for i = 1, 5 do between[i] = open("default", "m" .. i, { elements = rows(2) }) end
    open("default", "last", { elements = rows(2) }, { submit = function() pressed = pressed + 1 end })
    for i = 3, 5 do between[i].close() end
    key("enter")
    eq({ pressed, world.exported.getOpen().name }, { 1, "last" })
end)

test("menu client: keys wait behind a field, the mouse comes and goes", function()
    boot()
    open("default", "a", { elements = rows(5) })
    eq(world.focus, nil)
    local dialog = open("dialog", "b", { title = "Money" })
    eq(world.focus, true)
    key("down")
    eq({ got("move"), world.exported.press("down") }, { nil, false })
    dialog.close()
    pass(20)
    eq(world.focus, false)
    eq(world.exported.press("down"), true)
    eq(world.exported.press("nonsense"), false)
end)

test("menu client: a field refuses 0, rounds, and hears every letter", function()
    boot()
    local heard, given = {}, {}
    local dialog
    dialog = open("dialog", "b", { title = "Money", type = "big", value = 5, mine = "kept" }, {
        change = function(data) heard[#heard + 1] = data.value end, submit = function(data) given[#given + 1] = data end,
        cancel = function(data, menu) given[#given + 1] = data menu.close() end,
    })
    local page = got("open")
    eq({ page.big, page.value }, { true, "5" })
    nui("change", { id = page.id, value = "12" })
    eq(heard, { "12" })
    eq(nui("submit", { id = page.id, value = "-1" }), { refused = "bad_number" })
    eq({ #given, world.sounds[#world.sounds] }, { 0, "ERROR" })
    nui("submit", { id = page.id, value = "12.4" })
    eq({ given[1].value, given[1].mine, given[1]._name }, { "12", "kept", "b" })
    dialog.refresh()
    eq(got("refresh"), nil)
    nui("cancel", { id = page.id, value = "1" })
    pass(20)
    eq({ given[2]._name, world.focus, world.off }, { "b", false, { [199] = true, [200] = true } })
    eq(nui("submit", { id = page.id, value = "9" }), {})
    eq(#given, 2, "a closed field answers nobody")
end)

test("menu client: a table gives the data of the row, an old click does not hit another one", function()
    boot()
    local given = {}
    local data = { title = "Staff", head = { "Name", "Do" }, rows = { { data = { id = 7 }, cols = { "Ann", "{{Fire|fire}} {{Up|2}}" } }, { data = { id = 8 }, cols = { "Bo", 5 } } } }
    local menu = open("list", "c", data, { submit = function(answer) given[#given + 1] = answer end, cancel = function(_, mine) mine.close() end })
    local page = got("open")
    eq({ page.head, page.rows[2], page.turn, world.focus }, { { "Name", "Do" }, { "Bo", "5" }, 1, true })
    nui("button", { id = page.id, row = 1, value = "fire", turn = 1 })
    nui("button", { id = page.id, row = 1, value = "2", turn = 1 })
    eq({ given[1].data.id, given[1].value, given[1]._name, given[2].value }, { 7, "fire", "c", 2 })
    menu.data = nil
    world.core.ESX.UI.Menu.GetOpened("list", "shop", "c").data.rows = { data.rows[2] }
    menu.refresh()
    eq({ got("refresh").count, #got("refresh").rows, got("refresh").turn }, { 1, 1, 2 })
    nui("button", { id = page.id, row = 1, value = "fire", turn = 1 })
    nui("button", { id = page.id, row = 9, value = "fire", turn = 2 })
    eq(#given, 2)
    nui("cancel", { id = page.id })
    eq(world.exported.isOpen(), false)
end)

test("menu client: a script that stops takes its menus and the mouse with it", function()
    boot()
    open("default", "a", { elements = rows(2) }, nil, "other")
    open("dialog", "b", { title = "x" }, { close = function() error("this function is gone") end })
    fire("onClientResourceStop", "somebody")
    eq(world.exported.getOpen().name, "b")
    fire("onClientResourceStop", "shop")
    pass(20)
    eq({ world.exported.getOpen().name, world.focus }, { "a", false })
    eq(#(function() local n = {} for _, menu in pairs(world.core.ESX.UI.Menu.Opened) do n[#n + 1] = menu end return n end)(), 1)
end)

test("menu client: raven_menu itself stops and leaves nothing open", function()
    boot()
    open("default", "a", { elements = rows(2) })
    open("dialog", "b", { title = "x" })
    fire("onResourceStop", "another")
    eq(world.exported.isOpen(), true)
    fire("onResourceStop", "raven_menu")
    eq({ world.exported.isOpen(), world.focus, next(world.core.ESX.UI.Menu.Opened) }, { false, false })
end)

test("menu client: what opened before the page was there shows up with it", function()
    boot(nil, true)
    open("default", "a", { title = "A", elements = rows(2) })
    open("dialog", "b", { title = "B" })
    eq({ #world.page, world.focus }, { 0 })
    nui("ready")
    local seen = {}
    for i, message in ipairs(world.page) do seen[i] = message.action .. " " .. tostring(message.title) end
    eq({ seen, world.focus }, { { "setup nil", "open A", "open B" }, true })
end)

test("menu client: the page shows the keys the player has now", function()
    boot()
    world.bound[joaatOf("+raven_menu_enter") & 0x7FFFFFFF] = "t_E"
    open("default", "a", { elements = rows(2) })
    eq({ got("open").keys.enter, got("open").keys.back }, { "E", "BACK" })
    eq(world.maps["+raven_menu_up"], { "Menu: up", "UP" })
end)

test("menu client: every feature can be off", function()
    boot(function(config)
        config.Features = { list = false, hold = false, wrap = false, colors = false, counter = false, hints = false, numbers = false, sounds = false }
        config.Keys = false
    end)
    eq({ world.core.ESX.UI.Menu.RegisteredTypes.list, world.maps["+raven_menu_up"][2] }, { nil, "" })
    open("default", "a", { elements = rows(5) })
    world.commands["+raven_menu_up"]()
    eq(got("move"), nil)
    world.commands["+raven_menu_down"]()
    pass(2000)
    eq({ got("move").at, #world.sounds }, { 2, 0 })
    local given
    open("dialog", "b", {}, { submit = function(data) given = data.value end })
    nui("submit", { id = got("open").id, value = "-0012.5" })
    eq(given, "-0012.5")
    boot(function(config) config.Features = { colors = false, counter = false, hints = false } end, true)
    nui("ready")
    eq(got("setup").on, { colors = false, counter = false, hints = false })
end)

test("menu client: a hook changes a menu, refuses it, and hears when it is gone", function()
    local told = {}
    boot(function(config)
        config.Hooks.WillOpen = function(menu, data)
            data.title = "Mine"
            return menu.name ~= "no"
        end
        config.Hooks.Opened = function(menu) told[#told + 1] = "opened " .. menu.name end
        config.Hooks.Closed = function(menu) told[#told + 1] = "closed " .. menu.name end
        config.Hooks.PlaySound = function(name) told[#told + 1] = name return true end
    end)
    local closed = 0
    open("default", "no", { elements = rows(1) }, { close = function() closed = closed + 1 end })
    eq({ got("open"), world.exported.isOpen() }, { nil, false })
    pass(20)
    eq({ closed, next(world.core.ESX.UI.Menu.Opened) }, { 1 })
    local menu = open("default", "yes", { title = "x", elements = rows(2) })
    eq(got("open").title, "Mine")
    key("down")
    menu.close()
    eq({ told, #world.sounds }, { { "opened yes", "move", "closed yes" }, 0 })
end)

test("menu client: a script that refreshes a menu after it closed does not bring it back", function()
    boot()
    local menu = open("dialog", "a", { title = "A" })
    menu.close()
    pass(20)
    world.page = {}
    menu.refresh()
    pass(20)
    eq({ #world.page, world.focus, world.exported.isOpen() }, { 0, false, false })
end)

test("menu client: a menu that is opened again comes to the front, a refresh leaves it where it is", function()
    boot()
    local main = open("default", "main", { title = "Main", elements = rows(3) })
    open("default", "sub", { elements = rows(3) })
    main.setTitle("New")
    main.refresh()
    eq({ got("refresh").title, world.exported.getOpen().name }, { "New", "sub" })
    local first = got("refresh").id
    local again = open("default", "main", { title = "Again", elements = rows(4) })
    eq({ got("open").title, got("close").id, world.exported.getOpen().name }, { "Again", first, "main" })
    again.close()
    eq(world.exported.getOpen().name, "sub")
end)

test("menu client: what a hook changed stays after a refresh, and the framework marks the right row", function()
    boot(function(config)
        config.Hooks.WillOpen = function(_, data)
            data.title = "Mine"
            table.insert(data.elements, 1, { label = "added" })
        end
    end)
    local given
    local menu = open("default", "a", { title = "A", elements = rows(3) }, { submit = function(data) given = data.current.label end })
    key("down")
    key("down")
    menu.setElement(3, "label", "new")
    world.page = {}
    menu.refresh()
    local change = got("refresh")
    eq({ change.title, change.count, change.at, #change.rows, change.rows[1][1] }, { nil, 4, 3, 1, 4 })
    local marked = {}
    for i, element in ipairs(world.core.ESX.UI.Menu.GetOpened("default", "shop", "a").data.elements) do marked[i] = element.selected or false end
    eq(marked, { false, true, false })
    key("enter")
    eq(given, "row 2")
end)

test("menu client: Enter does nothing before the page shows the menu", function()
    boot(nil, true)
    local pressed = 0
    open("default", "a", { elements = rows(2) }, { submit = function() pressed = pressed + 1 end })
    key("enter")
    eq({ pressed, world.exported.press("down") }, { 0, false })
    nui("ready")
    key("enter")
    eq(pressed, 1)
end)

test("menu client: a table with odd rows opens, and names the columns that may hold buttons", function()
    boot()
    open("list", "c", { head = { "Name" }, rows = { { cols = { "Ann" } }, false, { cols = 5 } }, buttons = { 2 } }, { submit = function() error("nothing to press") end })
    eq({ got("open").rows, got("open").buttons }, { { { "Ann" }, {}, {} }, { 2 } })
    nui("button", { id = got("open").id, row = 2, value = "x", turn = 1 })
end)

test("menu client: a wrong list of columns with buttons allows none, no list allows all", function()
    boot()
    local cases = { { nil, nil }, { 2, { 2 } }, { {}, {} }, { "x", {} }, { true, {} }, { { "x", 3 }, { 3 } }, { { [3] = true }, {} } }
    for i = 1, 7 do
        local menu = open("list", "c" .. i, { rows = {}, buttons = cases[i][1] })
        eq(got("open").buttons, cases[i][2], "case " .. i)
        menu.close()
    end
end)

test("menu client: two marked rows end as one, also for the framework", function()
    boot()
    local data = rows(6)
    data[3].selected, data[5].selected = true, true
    local menu = open("default", "a", { elements = data })
    key("down")
    key("down")
    eq(got("move").at, 1)
    menu.setElement(6, "label", "new")
    menu.refresh()
    eq(got("refresh").at, 1)
end)

test("menu client: a menu the framework forgot goes away, one press counts once", function()
    boot()
    local count = 0
    open("default", "a", { elements = rows(2) }, { submit = function() count = count + 1 end })
    world.commands["+raven_menu_enter"]()
    pass(50)
    world.commands["+raven_menu_enter"]()
    eq(count, 1)
    world.core.ESX.UI.Menu.Opened = {}
    key("back")
    eq({ got("close") ~= nil, world.exported.isOpen() }, { true, false })
end)

test("menu client: leaving the character closes every menu and gives the mouse back", function()
    for _, older in ipairs({ false, true }) do
        boot(older and function(config) config.EventRoute = nil end or nil)
        local closed = 0
        open("default", "a", { elements = rows(2) }, { close = function() closed = closed + 1 end })
        open("dialog", "b", { title = "How many" }, nil, "bank")
        pass(100)
        eq({ world.focus, world.exported.isOpen() }, { true, true })
        eq(world.net["raven_menu esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
        fire("esx:onPlayerLogout")
        pass(1000)
        eq({ world.focus, world.exported.isOpen(), closed, #world.core.ESX.UI.Menu.Opened }, { false, false, 1, 0 })
        open("dialog", "c", { title = "Name" })
        pass(100)
        eq({ world.focus, world.exported.isOpen("dialog") }, { true, true }, "the next one can open a menu")
    end
end)

test("menu client: sounds of raven_notify by their name", function()
    boot(function(config) config.Sounds = { move = "click", enter = false } end)
    world.notify = true
    open("default", "a", { elements = rows(2) })
    key("down")
    key("enter")
    eq(world.sounds, { "notify click" })
end)
