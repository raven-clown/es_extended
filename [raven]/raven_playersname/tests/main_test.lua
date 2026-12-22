local world

local point = {}
point.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, point) end
point.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
local function at(x) return setmetatable({ x = x, y = 0.0, z = 0.0 }, point) end

--@ players = { [server id] = { x, group, job, name, ... } }. The client is always player 1
local function boot(side, players, change)
    world = { exported = {}, events = {}, nui = {}, page = {}, sent = {}, commands = {}, threads = {}, now = 10000, kvp = {}, drawn = {}, notes = {}, printed = {}, players = players }
    for id, player in ipairs(players) do
        player.state = { name = player.name, group = player.group or "user", job = { name = player.job or "unemployed", grade = player.grade or 0 } }
        player.state.set = function(self, key, value) self[key] = value world.published = { id, value } end
    end
    GlobalState = {}
    Player = function(id) return { state = (world.players[tonumber(id)] or { state = {} }).state } end
    GetCurrentResourceName = function() return "raven_playersname" end
    GetInvokingResource = function() return world.invoking end
    GetResourceState = function() return "started" end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = AddEventHandler
    AddStateBagChangeHandler = function(_, _, fn) world.bag = fn end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    RegisterKeyMapping = function(name, _, _, key) world.key = { name, key } end
    TriggerServerEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    TriggerClientEvent = TriggerServerEvent
    TriggerEvent = function() end
    SetResourceKvpInt = function(key, value) world.kvp[key] = value end
    GetResourceKvpInt = function(key) return world.kvp[key] or 0 end
    GetGameTimer = function() return world.now end
    GetPlayers = function() return {} end
    GetPlayerName = function(id) return world.players[tonumber(id)] and "Account" .. tonumber(id) or nil end
    GetPlayerPing = function(id) return id * 10 end
    SetTimeout = function(ms, fn) if ms == 0 then fn() else world.later = fn end end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() coroutine.yield() end
    PlayerId = function() return 1 end
    PlayerPedId = function() return 101 end
    GetPlayerServerId = function(player) return player end
    GetPlayerFromServerId = function(id) return world.players[id] and id or -1 end
    GetActivePlayers = function()
        local list = {}
        for id in ipairs(world.players) do list[#list + 1] = id end
        table.sort(list)
        return list
    end
    local function of(ped) return world.players[ped - 100] or {} end
    GetPlayerPed = function(player) return player + 100 end
    GetEntityCoords = function(ped) return at(of(ped).x or 0.0) end
    GetPedBoneCoords = GetEntityCoords
    DoesEntityExist = function(ped) return world.players[ped - 100] and 1 or false end
    IsEntityVisible = function(ped) return not of(ped).invisible and 1 or false end
    HasEntityClearLosToEntity = function(_, ped) return not of(ped).wall and 1 or false end
    IsPedInAnyVehicle = function(ped) return of(ped).driving and 1 or false end
    GetPedStealthMovement = function(ped) return of(ped).sneaking and 1 or false end
    IsPlayerFreeAiming = function() return false end
    IsPauseMenuActive = function() return world.pause and 1 or false end
    GetPedDrawableVariation = function(ped) return of(ped).mask or 0 end
    GetEntityMaxHealth = function() return 200 end
    GetEntityHealth = function(ped) return of(ped).health or 200 end
    GetPedArmour = function(ped) return of(ped).armor or 0 end
    MumbleIsPlayerTalking = function(player) return world.players[player].talking and 1 or false end
    NetworkIsPlayerTalking = function() return false end
    IsPedDeadOrDying = function(ped) return of(ped).dead and 1 or false end
    GetAspectRatio = function() return 16 / 9 end
    GetFrameTime = function() return 0.1 end
    GetGameBuildNumber = function() return 3258 end
    CreateDui = function(url) world.url = url return 1 end
    GetDuiHandle = function() return "h" end
    CreateRuntimeTxd = function() return 1 end
    CreateRuntimeTextureFromDuiHandle = function() end
    SendDuiMessage = function(_, message) world.page[#world.page + 1] = message end
    json = { encode = function(value) return value end }
    SetDrawOrigin = function() end
    ClearDrawOrigin = function() end
    world.rects, world.texts, world.text = {}, {}, {}
    DrawRect = function(x, y, w, h, r, g, b, a)
        local round = function(value) return math.floor(value * 1080 + 0.5) end
        world.rects[#world.rects + 1] = { left = round((x - w / 2) * 16 / 9), right = round((x + w / 2) * 16 / 9), top = round(y - h / 2), bottom = round(y + h / 2), color = ("%02x%02x%02x"):format(r, g, b), alpha = a }
    end
    GetRenderedCharacterHeight = function(size) return size * 0.05 end
    SetTextFont = function(font) world.text.font = font end
    SetTextScale = function(_, size) world.text.size = size end
    SetTextCentre = function(centre) world.text.centre = centre end
    SetTextOutline = function() end
    SetTextColour = function(r, g, b) world.text.color = ("%02x%02x%02x"):format(r, g, b) end
    BeginTextCommandDisplayText = function() end
    AddTextComponentSubstringPlayerName = function(text) world.text.text = text end
    EndTextCommandDisplayText = function(x, y)
        world.texts[#world.texts + 1] = { text = world.text.text, color = world.text.color, centre = world.text.centre, x = x, y = y }
    end
    RegisterFontFile = function(file) world.fontFile = file end
    RegisterFontId = function() return 33 end
    Citizen = {
        ResultAsFloat = function() end,
        InvokeNative = function(hash, _, _, _, _, _, _, u, v, _, _, _, _, _, _, alpha)
            if hash == 0x95812F9B26074726 then
                world.drawn[#world.drawn + 1] = { u, v, alpha }
            elseif hash == 0x85F061DA64ED2F67 then
                return #world.text.text * 0.1
            end
        end,
    }
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "raven_notify" then
                return { push = function(_, options) world.notes[#world.notes + 1] = options.text end }
            end
            return { getFields = function(_, id)
                local player = world.players[id]
                return player and { name = player.name, group = player.state.group, job = player.state.job }
            end }
        end,
    })
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua",
        "raven_playersname/config/config.general.lua", "raven_playersname/config/config.parts.lua",
        "raven_playersname/config/config.look.lua", "raven_playersname/config/config.locale.lua",
        "raven_playersname/shared/domain/rules.lua", "raven_playersname/shared/domain/mode.lua",
        "raven_playersname/shared/domain/layers.lua",
        ("raven_playersname/config/functions/config.framework.%s.lua"):format(side),
        ("raven_playersname/config/functions/config.functions.%s.lua"):format(side),
    }) do
        load_module(path)
    end
    --@ What the page gets is easy to read here. The tests of the style "game" ask for it
    Config.Look.style = "plain"
    if change then change(Config) end
    if side == "client" then
        load_module("raven_playersname/shared/domain/label.lua")
        load_module("raven_playersname/shared/domain/slots.lua")
        load_module("raven_playersname/client/draw.lua")
        load_module("raven_playersname/client/main.lua")
        --@ What the page does when it opens
        world.open = function()
            world.nui.setup({}, function(setup) world.setup = setup end)
            world.nui.ready({}, function() end)
        end
        if world.nui.ready and not players.slowPage then world.open() end
    else
        load_module("raven_playersname/server/main.lua")
    end
end

local function fire(name, from, ...)
    source = from
    for _, fn in ipairs(world.events[name] or {}) do fn(...) end
end

--@ One look around and the frames after it
local function look(times, ms)
    for _ = 1, times or 1 do
        world.now = world.now + (ms or 1100)
        local list = world.threads
        world.threads = {}
        for _, thread in ipairs(list) do
            if coroutine.status(thread) == "suspended" then
                assert(coroutine.resume(thread))
                if coroutine.status(thread) == "suspended" then world.threads[#world.threads + 1] = thread end
            end
        end
    end
end

--@ { [place] = "11 Auto" } of what the page shows last
local function shown()
    local out = {}
    for _, message in ipairs(world.page) do
        local words = {}
        for _, line in ipairs(message.label.lines) do
            for _, part in ipairs(line) do words[#words + 1] = part.text end
        end
        out[message.place] = table.concat(words, " ")
    end
    return out
end

local function drawnNow()
    world.drawn = {}
    look()
    return #world.drawn
end

test("names_of_players_nearby_show", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 5.0, name = "Near" }, { x = 3.0, name = "Closer" }, { x = 90.0, name = "Far" } })
    eq({ world.setup.style, shown() }, { "plain", { [0] = "3 Closer", [1] = "2 Near" } })
    eq(drawnNow(), 2)
    eq(#world.page, 2, "nothing changed, nothing is sent")
    world.players[2].health = 150
    look()
    eq({ #world.page, world.page[3].label.health }, { 3, 50 })
end)

test("a_player_who_can_not_be_seen_has_no_name", function()
    boot("client", {
        { x = 0.0, name = "Me" }, { x = 1.0, name = "Ghost", invisible = true }, { x = 1.0, name = "Wall", wall = true },
        { x = 1.0, name = "Dead", dead = true }, { x = 1.0, name = "Driver", driving = true },
    }, function(config)
        config.HideWhen.dead, config.HideWhen.inVehicle = true, true
    end)
    eq({ shown(), drawnNow() }, { {}, 0 })
end)

test("staff_can_hide_from_everyone_but_staff", function()
    local function run(group)
        boot("client", { { x = 0.0, name = "Me", group = group }, { x = 1.0, name = "Boss", group = "admin" }, { x = 2.0, name = "Joe" } }, function(config)
            config.Hidden = { { of = config.Staff, see = config.Staff } }
        end)
        return shown()
    end
    eq(run("user"), { [0] = "3 Joe" })
    eq(run("admin"), { [0] = "2 Boss", [1] = "3 Joe" })
end)

test("parts_follow_the_job_of_the_viewer", function()
    local function run(job)
        boot("client", { { x = 0.0, name = "Me", job = job }, { x = 1.0, name = "Joe", job = "police" } }, function(config)
            config.Parts.health.see = { jobs = { "ambulance" } }
            config.Parts.job.see = { sameJob = true }
        end)
        return { shown()[0], world.page[1].label.health }
    end
    eq({ run("ambulance"), run("police"), run("mechanic") }, { { "2 Joe", 100 }, { "2 Joe Police" }, { "2 Joe" } })
end)

test("the_server_turns_names_off_or_for_staff_only", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    look()
    GlobalState.raven_names = NameMode.with(0, "staff")
    look(3)
    eq({ drawnNow(), world.exported.isShown() }, { 0, false })
    world.players[1].state.group = "admin"
    look(5)
    eq(drawnNow(), 1)
    GlobalState.raven_names = NameMode.withPart(0, "id", false)
    look(2)
    eq(shown()[0], "Joe")
end)

test("the_key_turns_names_off_and_it_is_remembered", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    world.commands.togglename()
    look(4)
    eq({ drawnNow(), world.kvp.names, world.notes }, { 0, 2, { "Names off" } })
    world.commands.togglename()
    look(2)
    eq({ drawnNow(), world.kvp.names }, { 1, 1 })
end)

test("names_can_show_only_while_the_key_is_held", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } }, function(config) config.Show = "hold" end)
    eq(world.exported.isShown(), false)
    world.commands["+togglename"]()
    look()
    eq(world.exported.isShown(), true)
    world.commands["-togglename"]()
    look()
    eq(world.exported.isShown(), false)
end)

test("scripts_hide_names_until_the_last_one_shows_them", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    world.invoking = "cutscene"
    world.exported.hide(true)
    world.invoking = "menu"
    world.exported.hide(true)
    world.exported.hide(false)
    look()
    eq(world.exported.isShown(), false)
    fire("onClientResourceStop", nil, "cutscene")
    look()
    eq(world.exported.isShown(), true)
end)

test("the_ping_comes_from_the_server_as_numbers", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" }, { x = 2.0, name = "Ann" } })
    eq(world.sent, { { "raven_playersname:pings", 1, { 2, 3 } } })
    fire("raven_playersname:pings", nil, 9, { 1, 1 })
    eq(world.exported.getPing(2), nil, "an answer to another question")
    fire("raven_playersname:pings", nil, 1, { 20, 230 })
    look()
    eq({ shown(), #world.sent }, { { [0] = "2 Joe 20 ms", [1] = "3 Ann 230 ms" }, 1 })
    look(8)
    eq(#world.sent, 2)
    world.commands.toggleping()
    look(12)
    eq({ shown()[0], #world.sent }, { "2 Joe", 2 })
end)

test("a_mask_takes_the_name", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe", mask = 12 } }, function(config) config.Mask.enable = true end)
    eq(shown()[0], "2 Unknown")
end)

test("what_a_script_set_shows", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    world.players[2].state.raven_name = { n = "Agent", t = "vip" }
    world.bag("player:2")
    look()
    eq({ shown()[0], world.exported.getName(2), world.exported.getName(2, "account") }, { "2 Agent VIP", "Agent", "Account2" })
    world.players[2].state.raven_name = { h = true }
    world.bag("player:2")
    look(3)
    eq(drawnNow(), 0)
end)

test("the_hook_changes_or_stops_a_label", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" }, { x = 2.0, name = "Ann" } }, function(config)
        config.Hooks.WillShowName = function(id, _, label)
            if id == 3 then return false end
            label.name = label.name:upper()
        end
    end)
    eq(shown(), { [0] = "2 JOE" })
end)

test("the_page_gets_everything_again_after_it_started_over", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    eq(#world.page, 1)
    world.nui.setup({}, function() end)
    eq(#world.page, 1, "nothing before the page has its settings")
    world.nui.ready({}, function() end)
    eq(#world.page, 2)
end)

test("names_go_while_the_pause_menu_is_open", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    eq(world.exported.isShown(), true)
    world.pause = true
    look(3)
    eq({ drawnNow(), world.exported.isShown() }, { 0, false })
    world.pause = false
    look(2)
    eq({ drawnNow(), world.exported.isShown() }, { 1, true })
end)

test("a_sneaking_player_can_be_left_out", function()
    local function run(leave)
        boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe", sneaking = true } }, function(config)
            config.HideWhen.sneaking = leave
        end)
        return drawnNow()
    end
    eq({ run(false), run(true) }, { 1, 0 })
end)

test("a_change_of_a_script_shows_at_once", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    world.players[2].state.raven_name = { n = "Agent" }
    look(1, 200)
    eq(shown()[0], "2 Joe", "what is known counts for a second")
    world.bag("player:2")
    look(1, 200)
    eq(shown()[0], "2 Agent")
end)

test("a_name_from_a_script_goes_before_the_account", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } }, function(config) config.Name = "account" end)
    eq(shown()[0], "2 Account2")
    world.players[2].state.raven_name = { n = "Agent" }
    world.bag("player:2")
    look()
    eq({ shown()[0], world.exported.getName(2, "account") }, { "2 Agent", "Account2" })
end)

test("a_script_can_keep_names_on_without_the_key", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } }, function(config) config.Show = "hold" end)
    world.exported.show(true)
    look()
    eq(world.exported.isShown(), true)
    world.exported.show(false)
    look()
    eq({ world.exported.isShown(), world.kvp.names }, { false })
end)

test("the_ping_stays_fresh_when_new_players_keep_coming", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" } })
    local asked = 0
    for i = 1, 30 do
        world.players[i + 2] = { x = 2.0, name = "New", state = { name = "New" } }
        world.sent = {}
        look()
        for _, message in ipairs(world.sent) do
            local answer = {}
            for n, id in ipairs(message[3]) do
                answer[n] = 50
                asked = asked + (id == 2 and 1 or 0)
            end
            fire("raven_playersname:pings", nil, message[2], answer)
        end
        world.players[i + 2].x = 90.0
    end
    eq({ asked >= 3, asked <= 6 }, { true, true }, "33 seconds, every 8 seconds once: " .. asked)
end)

--@ What the game drew in one frame
local function frame(player, change)
    boot("client", { { x = 0.0, name = "Me" }, player, slowPage = true }, function(config)
        config.Look.style, config.Look.scaleFar = "game", 1.0
        if change then change(config) end
    end)
    look()
    world.rects, world.texts, world.drawn = {}, {}, {}
    look()
end

test("the_game_draws_bars_in_a_black_frame_over_the_text", function()
    frame({ x = 1.0, name = "Auto Tune", health = 200, armor = 60 })
    local rects = world.rects
    eq({ #rects, rects[1].right - rects[1].left, rects[1].bottom - rects[1].top, rects[1].color, rects[1].alpha }, { 4, 68, 16, "000000", 255 })
    eq({ rects[2].color, rects[2].right - rects[2].left, rects[2].bottom - rects[2].top, rects[2].top - rects[1].top }, { "a4f362", 64, 6, 2 })
    eq({ rects[3].color, rects[3].right - rects[3].left, rects[3].alpha }, { "c8c8c8", 64, 51 }, "the empty part")
    eq({ rects[4].left, rects[4].right, rects[4].bottom - rects[4].top, rects[1].bottom - rects[4].bottom }, { -32, 6, 4, 2 })
    eq({ #world.texts, world.texts[1].text, world.texts[1].color, world.texts[1].centre }, { 1, "2 | Auto Tune", "ffffff", true })
    eq(world.texts[1].y * 1080 > rects[1].bottom, true)
    eq({ world.url, #world.page, #world.drawn }, { nil, 0, 0 }, "no page for the style of the game")
end)

test("a_player_without_armor_has_one_bar", function()
    frame({ x = 1.0, name = "A", health = 140 })
    eq({ #world.rects, world.rects[1].bottom - world.rects[1].top, world.rects[3].color }, { 3, 10, "e3b723" })
end)

test("bars_can_come_in_blocks_and_under_the_text", function()
    frame({ x = 1.0, name = "A", health = 150 }, function(config)
        config.Look.barStyle, config.Look.bars = "blocks", "below"
    end)
    eq(#world.rects, 5, "frame, empty part and 2.5 of 5 pieces")
    eq({ world.rects[1].bottom, world.texts[1].y * 1080 < world.rects[1].top }, { 0, true })
end)

test("parts_with_another_color_stand_next_to_each_other", function()
    frame({ x = 1.0, name = "Joe", job = "police" }, function(config)
        config.Parts.job.see = true
        config.Lines = { { "id", "name", "job" } }
    end)
    local first, second = world.texts[1], world.texts[2]
    eq({ first.text, second.text, first.centre }, { "2 | Joe | ", "Police", false })
    eq(math.abs(first.x + second.x + #second.text * 0.1 * 0.38) < 0.0001, true, "centred as a whole")
    eq(math.abs(second.x - first.x - #first.text * 0.1 * 0.38) < 0.0001, true)
end)

test("names_the_game_can_not_write_come_from_the_page", function()
    frame({ x = 1.0, name = "\u{0E01}\u{0E02}" })
    eq({ #world.texts, #world.rects > 0, #world.page }, { 0, true, 0 }, "the page is not there yet")
    eq(world.url ~= nil, true)
    world.open()
    look()
    eq({ world.setup.style, shown()[0], world.page[1].label.health, #world.drawn > 0 }, { "game", "2 \u{0E01}\u{0E02}", nil, true })
end)

test("a_font_of_the_server_writes_every_name", function()
    frame({ x = 1.0, name = "\u{0E01}" }, function(config) config.Game.font = { file = "thai", name = "Thai" } end)
    eq({ world.fontFile, world.text.font, world.texts[1].text, world.url }, { "thai", 33, "2 | \u{0E01}", nil })
end)

test("a_name_has_no_codes_of_the_game", function()
    frame({ x = 1.0, name = "~r~<b>Joe" })
    eq(world.texts[1].text, "2 | rbJoe")
end)

test("the_server_answers_pings_of_players_who_may_see_them", function()
    boot("server", { { name = "Me" }, { name = "Joe" } })
    fire("raven_playersname:pings", 1, 5, { 2, 77, "x" })
    eq(world.sent, { { "raven_playersname:pings", 1, 5, { 20, 0, 0 } } })
    fire("raven_playersname:pings", 1, 6, { 2 })
    eq(#world.sent, 1, "too soon")
    world.now = world.now + 1000
    Config.Parts.ping.see = Config.Staff
    fire("raven_playersname:pings", 1, 7, { 2 })
    world.now = world.now + 1000
    local many = {}
    for i = 1, 33 do many[i] = 2 end
    fire("raven_playersname:pings", 1, 8, many)
    fire("raven_playersname:pings", 1, "x", {})
    fire("raven_playersname:pings", 1, 9, nil)
    eq(#world.sent, 1)
    world.players[1].state.group = "admin"
    fire("raven_playersname:pings", 1, 10, { 2 })
    eq(#world.sent, 2)
end)

test("staff_changes_what_everyone_sees", function()
    boot("server", { { name = "Me" }, { name = "Boss", group = "admin" } })
    world.commands.names(1, { "off" })
    eq({ GlobalState.raven_names, world.sent[1][1] }, { 0, "raven_playersname:notice" })
    world.commands.names(2, { "STAFF" })
    world.commands.names(2, { "ping", "off" })
    eq({ world.exported.getMode(), NameMode.partOn(GlobalState.raven_names, "ping") }, { "staff", false })
    eq(world.kvp.mode, GlobalState.raven_names + 1)
    world.commands.names(2, { "ping", "maybe" })
    eq(GlobalState.raven_names + 1, world.kvp.mode)
    local kept = world.kvp.mode
    eq({ world.exported.setMode("x"), world.exported.setPart("ping", true), world.exported.setMode("off") }, { false, true, true })
    eq({ GlobalState.raven_names, world.kvp.mode }, { NameMode.with(0, "off"), kept }, "what a script set is not kept")
    world.commands.names(2, { "health", "off" })
    eq(world.kvp.mode - 1, NameMode.withPart(kept - 1, "health", false))
end)

test("a_permission_of_the_server_can_decide_who_uses_the_commands", function()
    boot("server", { { name = "Me" }, { name = "Joe" } }, function(config)
        config.Hooks.CanUse = function(playerId) return playerId == 1 and 1 or 0 end
    end)
    world.commands.names(2, { "off" })
    eq(world.exported.getMode(), "everyone")
    world.commands.names(1, { "off" })
    eq(world.exported.getMode(), "off")
end)

test("a_name_from_a_script_is_the_name_with_accounts_too", function()
    boot("server", { { name = "Me" } }, function(config) config.Name = "account" end)
    eq({ world.exported.getName(1), world.exported.getName(1, "character") }, { "Account1", "Me" })
    world.exported.set(1, { name = "Red 4" })
    eq({ world.exported.getName(1), world.exported.getName(1, "account") }, { "Red 4", "Account1" })
end)

test("staff_hides_a_name_and_shows_it_again", function()
    boot("server", { { name = "Me" }, { name = "Boss", group = "admin" } })
    world.commands.hidename(1, {})
    eq(world.published, nil)
    world.commands.hidename(2, {})
    eq({ world.published, world.exported.isHidden(2) }, { { 2, { h = true } }, true })
    world.commands.hidename(2, {})
    eq({ world.players[2].state.raven_name, world.exported.isHidden(2) }, { nil, false })
    world.commands.hidename(2, { "1" })
    eq(world.published, { 1, { h = true } })
    world.commands.hidename(2, { "99" })
    eq(world.published[1], 1)
end)

test("a_player_who_changes_their_own_label_gets_it_back", function()
    boot("server", { { name = "Me" }, { name = "Joe" } })
    world.exported.set(2, { tag = "vip" })
    local state = world.players[2].state
    world.bag("player:2", nil, state.raven_name)
    eq(world.later, nil, "what the server wrote itself stays")
    state.raven_name = { t = "staff", n = "Boss" }
    world.bag("player:2", nil, state.raven_name)
    world.later()
    eq(state.raven_name, { t = "vip" })
    state = world.players[1].state
    state.raven_name = "x"
    world.bag("player:1", nil, "x")
    world.later()
    eq(state.raven_name, nil)
end)

test("a_state_that_is_not_one_shows_the_real_name", function()
    boot("client", { { x = 0.0, name = "Me" }, { x = 1.0, name = "Joe" }, { x = 2.0, name = "Ann" } })
    world.players[2].state.raven_name = { n = {}, t = 5, c = true, h = "yes" }
    world.players[3].state.raven_name = 7
    world.bag("player:2")
    world.bag("player:3")
    look()
    eq(shown(), { [0] = "2 Joe", [1] = "3 Ann" })
end)

test("what_a_script_set_goes_when_it_stops", function()
    boot("server", { { name = "Me" }, { name = "Joe" } })
    world.invoking = "duel"
    eq({ world.exported.set(2, { name = "Red 1", color = "danger" }), world.exported.set(50, {}), world.exported.set(2, "x") }, { true, false, false })
    eq({ world.exported.getName(2), world.exported.getName(1), world.exported.getName(2, "account"), world.exported.getName(50) }, { "Red 1", "Me", "Account2" })
    fire("onResourceStop", nil, "duel")
    eq({ world.players[2].state.raven_name, world.exported.getName(2) }, { nil, "Joe" })
end)
