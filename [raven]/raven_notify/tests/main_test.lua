local world

local function base()
    world = { exported = {}, events = {}, nui = {}, page = {}, sent = {}, invoking = nil, threads = 0 }
    GetConvar = function(_, fallback) return fallback end
    GetCurrentResourceName = function() return "raven_notify" end
    GetInvokingResource = function() return world.invoking end
    AddEventHandler = function(name, fn) world.events[name] = fn end
    RegisterNetEvent = AddEventHandler
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    CreateThread = function(fn) world.threads = world.threads + 1 world.loop = coroutine.create(fn) end
    Wait = function() coroutine.yield() end
    IsPauseMenuActive = function() return world.paused and 1 or false end
    PlaySoundFrontend = function(_, name) world.sound = name end
    exports = setmetatable({}, { __call = function(_, name, fn) world.exported[name] = fn end })
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/row.lua",
        "raven_notify/config/config.general.lua", "raven_notify/config/config.templates.lua", "raven_notify/config/config.sounds.lua",
        "raven_notify/shared/domain/calls.lua", "raven_notify/shared/domain/note.lua", "raven_notify/shared/domain/look.lua",
        "raven_notify/shared/domain/sound.lua",
    }) do
        load_module(path)
    end
end

local function client(early)
    base()
    load_module("raven_notify/config/functions/config.functions.client.lua")
    load_module("raven_notify/client/main.lua")
    load_module("raven_notify/client/sound.lua")
    if not early then
        world.nui.ready({}, function(setup) world.setup = setup end)
    end
end

local function server(change)
    base()
    if change then
        change()
    end
    load_module("raven_notify/config/functions/config.functions.server.lua")
    load_module("raven_notify/server/send.lua")
    load_module("raven_notify/server/main.lua")
end

test("messages_to_a_job_still_arrive_after_raven_core_was_started_again", function()
    server()
    local answer = { 3, 4 }
    GetResourceState = function() return "started" end
    exports.raven_core = { getSharedObject = function()
        local mine = answer
        return { GetExtendedPlayers = function() return mine end }
    end }
    eq(Config.Hooks.JobPlayers("police", 0), { 3, 4 })
    answer = { 5 }
    world.events.onResourceStart("raven_core")
    eq(Config.Hooks.JobPlayers("police", 0), { 5 })
end)

local function step()
    if world.loop and coroutine.status(world.loop) == "suspended" then
        assert(coroutine.resume(world.loop))
    end
end

local function actions()
    local out = {}
    for i, message in ipairs(world.page) do
        out[i] = message.action
    end
    return out
end

test("the_page_gets_the_design_of_every_part", function()
    client()
    eq(world.setup.designs, { messages = "medal", items = "medal", announce = "medal", countdown = "medal", prompt = "medal", progress = "medal" })
end)

test("the_console_says_what_is_wrong_with_the_look", function()
    local said, before = {}, Console
    Console = setmetatable({ warning = function(_, fmt, ...) said[#said + 1] = fmt:format(...) end }, { __index = before })
    server()
    eq(#said, 0)
    server(function() Config.Look.designs = { items = "glass" } end)
    Console = before
    eq(said, { 'Config.Look.designs.items is "glass", use one of: medal, float, rail, type, shade, card' })
end)

test("messages_from_before_the_page_is_ready_are_kept", function()
    client(true)
    for i = 1, 60 do
        world.exported.push("m" .. i)
    end
    eq(#world.page, 0)
    world.nui.ready({}, function() end)
    eq({ #world.page, world.page[1].note.text, world.page[50].note.text }, { 50, "m1", "m50" })
    eq(world.exported.remove("n51"), false, "one that never reached the page is not kept as showing")
end)

test("the_core_arguments_become_a_message", function()
    client()
    local id = world.exported.Notify("inform", 2500, "Hello", "Title", "top-middle")
    local note = world.page[1].note
    eq({ id, note.kind, note.duration, note.text, note.title, note.position, world.page[1].own }, { "n1", "info", 2500, "Hello", "Title", "top-center", false })
    eq(world.exported.Notify("error", nil, nil), nil)
end)

test("a_message_with_an_id_is_changed_and_removed", function()
    client()
    local removed = {}
    Config.Hooks.OnRemoved = function(note) removed[#removed + 1] = note.text end
    eq(world.exported.push({ id = "job", text = "a", duration = false }), "job")
    eq({ world.exported.update("job", { text = "b" }), world.exported.update("other", { text = "b" }) }, { true, false })
    eq({ world.page[2].note.text, world.page[2].note.duration, world.page[2].own, world.page[2].serial }, { "b", false, true, 2 })
    world.nui.gone({ 1 }, function() end)
    eq({ #removed, world.exported.remove("job") }, { 0, true }, "the late answer about the old text does not lose the new one")
    eq(world.page[3], { action = "remove", serial = 2 })
    world.nui.gone({ 2 }, function() end)
    eq({ removed, world.exported.remove("job") }, { { "b" }, false })
end)

test("the_hook_can_change_a_message_or_leave_it_out", function()
    client()
    Config.Hooks.WillShow = function(note)
        if note.text == "secret" then
            return false
        end
        note.kind, note.duration = "error", 1
        return true
    end
    eq(world.exported.push("secret"), nil)
    world.exported.push({ text = "x", kind = "success" })
    local note = world.page[1].note
    eq({ #world.page, note.kind, note.icon, note.duration }, { 1, "error", "error", 1000 })
end)

test("the_messages_of_a_stopped_resource_close", function()
    client()
    world.invoking = "job_script"
    world.exported.push({ text = "a", duration = false })
    world.exported.hide(true)
    world.invoking = "other"
    world.exported.push("b")
    world.page = {}
    world.events.onClientResourceStop("job_script")
    eq(actions(), { "hidden", "remove" })
    eq({ world.page[1].value, world.page[2].serial }, { false, 1 })
end)

test("nothing_runs_while_nothing_shows", function()
    client()
    eq(world.threads, 0)
    world.exported.push("a")
    world.exported.push("b")
    eq(world.threads, 1)
    world.paused = true
    step()
    step()
    eq({ actions()[3], world.page[3].value, #world.page }, { "hidden", true, 3 })
    world.nui.gone({ 1, 2 }, function() end)
    step()
    eq({ coroutine.status(world.loop), world.page[4].value }, { "dead", false })
end)

test("items_go_to_their_own_place_or_back_to_the_core", function()
    client()
    Config.Hooks.ItemImage = function(name) return "nui://x/" .. name end
    eq(world.exported.item("bread", "Bread", -2), "n1")
    eq(world.page[1].note.item, { name = "bread", label = "Bread", count = -2, image = "nui://x/bread" })
    Config.Items.enable = false
    eq(world.exported.item("bread", "Bread", 1), false)
end)

test("a_sound_plays_only_when_it_is_on", function()
    client()
    world.exported.push({ text = "a", kind = "error" })
    eq(world.sound, nil, "nothing makes a sound by itself")
    Config.Kinds.error.sound = { name = "BEEP", set = "X" }
    Config.Sounds = false
    world.exported.push({ text = "a", kind = "error" })
    eq(world.sound, nil)
    Config.Sounds = true
    world.exported.push({ text = "a", kind = "error" })
    eq(world.sound, "BEEP")
end)

test("a_sound_file_plays_on_the_page_and_items_have_their_own", function()
    client()
    Config.Items.sound = { file = "nui://my_sounds/item.ogg", volume = 0.4 }
    Config.Kinds.success.sound = { name = "BEEP", set = "X" }
    world.exported.item("bread", "Bread", 1)
    eq({ world.sound, #world.page }, { nil, 2 })
    eq(world.page[2], { action = "sound", id = "nui://my_sounds/item.ogg", file = "nui://my_sounds/item.ogg", volume = 0.4, loop = false })
end)

test("a_message_can_have_its_own_sound_or_none", function()
    client()
    Config.Kinds.info.sound = "click"
    world.exported.push({ id = "a", text = "a", sound = "beep" })
    eq(world.sound, "CONFIRM_BEEP")
    world.sound = nil
    world.exported.push({ text = "b", sound = false })
    world.exported.update("a", { text = "c" })
    eq(world.sound, nil, "a change is quiet")
    world.exported.update("a", { text = "d", sound = "error" })
    eq(world.sound, "ERROR")
    world.exported.push("e")
    eq(world.sound, "NAV_UP_DOWN")
end)

test("a_list_goes_out_and_arrives_in_one_go", function()
    server()
    eq(world.exported.pushMany(3, { "a", { text = "b", kind = "error", sound = "beep" }, {}, { text = "c", duration = false } }), true)
    eq({ #world.sent, world.sent[1][1], world.sent[2][1], #world.sent[2][3] }, { 2, "raven_notify:show", "raven_notify:many", 2 })
    eq({ world.exported.pushMany(3, {}), world.exported.pushMany(3), #world.sent }, { false, false, 2 })
    local sent = world.sent
    client()
    for _, event in ipairs(sent) do
        world.events[event[1]](table.unpack(event, 3))
    end
    eq({ world.page[1].note.text, world.page[2].note.text, world.page[3].note.text, world.page[3].note.kind, world.sound },
        { "c", "a", "b", "error", "CONFIRM_BEEP" })
    eq(world.exported.pushMany({ "x", {} }), { "n4", false })
end)

test("the_server_reaches_everyone_around_a_place_or_a_player", function()
    server()
    local where = { [1] = { x = 0, y = 0, z = 0 }, [2] = { x = 15, y = 0, z = 0 }, [3] = { x = 90, y = 0, z = 0 } }
    GetPlayers = function() return { "1", "2", "3", "4" } end
    GetPlayerPed = function(id) return where[tonumber(id)] and tonumber(id) or 0 end
    GetEntityCoords = function(ped) return where[ped] end
    local function reached(target)
        world.sent = {}
        world.exported.push(target, "Bang")
        local out = {}
        for i, entry in ipairs(world.sent) do
            out[i] = entry[2]
        end
        return out
    end
    eq(reached({ near = where[1] }), { 1, 2 })
    eq(reached({ near = 2, distance = 5 }), { 2 })
    eq(reached({ near = 3, distance = 200 }), { 1, 2, 3 })
    eq(reached({ near = 4 }), {}, "a player without a ped is nowhere")
end)

test("a_moved_position_goes_back_with_the_script_that_moved_it", function()
    client()
    world.invoking = "farm"
    world.exported.move("bottom", 24, "200")
    eq(world.page[1], { action = "move", position = "bottom-center", x = 24, y = 200 })
    world.exported.move("bottom-right", 0 / 0, 90)
    eq(world.page[2], { action = "move", position = "bottom-right", y = 90 })
    world.exported.move("bottom-right")
    eq(world.page[3], { action = "move", position = "bottom-right" })
    world.events.onClientResourceStop("other")
    eq(#world.page, 3)
    world.events.onClientResourceStop("farm")
    eq({ #world.page, world.page[4] }, { 4, { action = "move", position = "bottom-center" } })
end)

test("the_vehicle_margin_is_asked_for_only_when_there_is_one", function()
    client()
    local asked = 0
    PlayerPedId = function() return 1 end
    IsPedInAnyVehicle = function() asked = asked + 1 return world.car and 1 or false end
    world.exported.push("a")
    step()
    eq(asked, 0)
    Config.MarginInVehicle = { ["bottom-right"] = { y = 260 } }
    world.car = true
    step()
    step()
    eq({ asked, #world.page, world.page[2] }, { 2, 2, { action = "driving", value = true } })
    world.car = false
    step()
    eq(world.page[3], { action = "driving", value = false })
end)

test("the_server_reaches_everyone_in_a_job", function()
    server()
    GetResourceState = function() return world.core or "missing" end
    local grades = { [3] = 0, [5] = 2, [8] = 4 }
    exports = { raven_core = {
        getSharedObject = function() return { GetExtendedPlayers = function(key, job, minimal)
            return key == "job" and job == "police" and minimal and { 3, 5, 8 } or {}
        end } end,
        getJob = function(_, id) return { grade = grades[id] } end,
    } }
    local function reached(target)
        world.sent = {}
        world.exported.push(target, "Alarm")
        local out = {}
        for i, entry in ipairs(world.sent) do
            out[i] = entry[2]
        end
        return out
    end
    eq(reached({ job = "police" }), {}, "no core, no jobs")
    world.core = "started"
    eq(reached({ job = "police" }), { 3, 5, 8 })
    eq(reached({ job = "police", grade = 2 }), { 5, 8 })
    eq(reached({ job = "nobody" }), {})
    eq(reached({ { job = "police", grade = 4 }, 9 }), { 8, 9 })
end)

test("the_server_sends_rows_to_one_many_or_everyone", function()
    server()
    eq(world.exported.push(3, { text = "Hi", kind = "error" }), true)
    eq(world.exported.push({ 1, "2", "x", -5 }, "Hi"), true)
    world.exported.push(-1, "All")
    eq(world.sent, {
        { "raven_notify:show", 3, { [1] = "Hi", [3] = 1 } },
        { "raven_notify:show", 1, "Hi" }, { "raven_notify:show", 2, "Hi" }, { "raven_notify:show", -1, "All" },
    })
    eq(world.exported.push(3, {}), false)
    Config.Hooks.WillSend = function() return false end
    eq({ world.exported.push(3, "x"), #world.sent }, { false, 4 })
end)

test("a_template_travels_as_a_number_and_reads_the_same", function()
    server()
    eq({ world.exported.template(4, "restart", 10), world.exported.template(4, "nope") }, { true, false })
    local sent = world.sent
    eq({ #sent, math.type(sent[1][3]), sent[1][4] }, { 1, "integer", 10 })
    client()
    world.events["raven_notify:template"](table.unpack(sent[1], 3))
    local note = world.page[1].note
    eq({ note.text, note.title, note.icon, note.duration }, { "The server restarts in 10 minutes", "Restart", "clock", 10000 })
    world.events["raven_notify:template"](999)
    eq(#world.page, 1)
end)

test("what_the_server_sends_arrives_whole", function()
    server()
    world.exported.push(1, { id = "x", text = "a", title = "T", position = "bottom", duration = false, items = { { name = "bread", count = 1 } } })
    world.exported.update(1, "x", "b")
    world.exported.item(1, "bread", "Bread", 2)
    world.exported.item(1, "bread", "Bread", 0)
    world.exported.remove(1, "x")
    local sent = world.sent
    client()
    for _, event in ipairs(sent) do
        world.events[event[1]](table.unpack(event, 3))
    end
    eq(actions(), { "show", "show", "show", "remove" })
    local first, second = world.page[1].note, world.page[2].note
    eq({ first.id, first.position, first.duration, first.items[1].label }, { "x", "bottom-center", false, "bread" })
    eq({ second.text, second.title, world.page[4].serial }, { "b", "T", 2 })
end)

test("a_hook_that_leaves_an_item_out_is_not_a_no", function()
    client()
    Config.Hooks.WillShow = function(note) return note.item == nil end
    eq(world.exported.item("bread", "Bread", 1), nil, "false would make the core write it")
end)

test("a_full_buffer_never_loses_a_message_it_holds", function()
    client(true)
    world.exported.push({ id = "job", text = "a", duration = false })
    for i = 1, 60 do
        world.exported.push("m" .. i)
    end
    eq(world.exported.update("job", { text = "b" }), true)
    eq({ world.exported.remove("n2"), world.exported.remove("n2") }, { true, false })
    world.nui.ready({}, function() end)
    local jobs = {}
    for _, message in ipairs(world.page) do
        jobs[#jobs + 1] = message.note.id == "job" and message.note.text or nil
        eq(message.note.id ~= "n2", true)
    end
    eq(jobs, { "b" })
    eq(world.exported.remove("job"), true)
end)

test("what_a_stopped_server_resource_left_on_screen_closes", function()
    server()
    world.invoking = "jobs"
    world.exported.push(1, { text = "stay", duration = false })
    world.exported.push(1, { text = "goes" })
    eq({ world.sent[1][4], world.sent[2][4] }, { "jobs" })
    world.events.onResourceStop("other")
    world.events.onResourceStop("jobs")
    world.events.onResourceStop("jobs")
    eq({ #world.sent, world.sent[3] }, { 3, { "raven_notify:stopped", -1, "jobs" } })
    local sent = world.sent
    client()
    for _, event in ipairs(sent) do
        world.events[event[1]](table.unpack(event, 3))
    end
    eq({ actions(), world.page[3].serial }, { { "show", "show", "remove" }, 1 })
end)
