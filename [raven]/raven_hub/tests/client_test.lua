--@ The client with stand-ins for the natives: what the page gets, what a press does, and what other scripts can add

local world

function GetCurrentResourceName() return "raven_hub" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function TriggerEvent(name, ...) world.did[#world.did + 1] = { "event", name, ... } end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function SetTimeout(ms, fn) world.late[#world.late + 1] = { world.now + ms, fn } end
function GetGameTimer() return world.now end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box.value, box.count
    end
end
function GetResourceState(name) return world.runs[name] and "started" or "missing" end
function GetConvar(_, usual) return usual end
function GetPlayerServerId() return 44 end
function PlayerId() return 0 end
function IsPauseMenuActive() return world.paused == true end
function joaat(text) return #text end
function GetControlInstructionalButton() return world.bound end
function PlayerPedId() return 1 end
function RegisterPedheadshotTransparent() world.faces = (world.faces or 0) + 1 return world.faces end
function IsPedheadshotReady() return world.drawn == true end
function IsPedheadshotValid() return true end
function GetPedheadshotTxdString() return "head_1" end
function Wait() coroutine.yield() end
function ExecuteCommand(text) world.did[#world.did + 1] = { "command", text } end
function SetNewWaypoint(x, y) world.did[#world.did + 1] = { "waypoint", x, y } end
function UnregisterPedheadshot(handle) world.did[#world.did + 1] = { "face", handle } end
function vector3(x, y, z) return { x = x, y = y, z = z } end

local function pass(ms)
    local till = world.now + ms
    while true do
        local best
        for i, entry in ipairs(world.late) do
            if entry[1] <= till and (not best or entry[1] < world.late[best][1]) then
                best = i
            end
        end
        if not best then
            break
        end
        local entry = table.remove(world.late, best)
        world.now = math.max(world.now, entry[1])
        entry[2]()
    end
    world.now = till
end

local function boot(change, shipped)
    world = { threads = {}, handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, notes = {}, keys = {}, commands = {}, did = {}, now = 5000, ready = true, runs = { shop = true, raven_admin = true }, me = { name = "Anna", job = "police", grade = 2 } }
    exports = setmetatable({
        shop = { open = function(self, ...) world.did[#world.did + 1] = { "open", self, ... } end, broken = function() error("gone wrong") end },
        raven_hud = { getMode = function() return world.mode end, setMode = function(_, value) if world.locked then return false end world.mode = value end },
        raven_travel = { isAnywhere = function() return world.anywhere == true end, open = function() world.did[#world.did + 1] = { "travel" } end },
        raven_rewards = { open = function() world.did[#world.did + 1] = { "rewards" } end },
    }, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "buttons", "banners", "schedule", "news" }) do
        load_module("raven_hub/config/config." .. file .. ".lua")
    end
    local own = { Categories = Config.Categories, Banners = Config.Banners, Schedule = Config.Schedule, News = Config.News }
    Config.Categories = {
        {
            name = "shops", label = "Shops", buttons = {
                { name = "shop", label = "Shop", icon = "bag", resource = "shop", export = "open", args = { "main", 2 } }, { name = "bad", label = "Bad", resource = "shop", export = "broken" },
                { name = "gone", label = "Gone", resource = "not_here", export = "open" }, { name = "chief", label = "Chief", jobs = { police = 3 }, event = "x:open", args = { 5 } }, { name = "read", label = "Read", page = "news" },
            },
        },
        { name = "empty", label = "Empty", buttons = {} },
    }
    Config.Banners = { { title = "One", page = "news" }, { title = "Two", resource = "not_here", export = "open" }, { title = "Three" } }
    Config.Schedule = { { label = "Race", times = "18:00", waypoint = vector3(1.0, 2.0, 3.0) }, { label = "Other", times = "18:00", resource = "not_here" } }
    Config.News = { { title = "Hi", button = "Go", command = "shop" }, { title = "No button", command = "shop" } }
    if shipped then
        for key, value in pairs(own) do
            Config[key] = value
        end
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "features", "book", "wire" }) do
        load_module("raven_hub/shared/domain/" .. file .. ".lua")
    end
    load_module("raven_hub/config/functions/config.functions.client.lua")
    load_module("raven_hub/config/functions/config.services.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.FrameworkLoaded = function() return world.ready end
    Config.FrameworkMe = function() return world.me end
    Config.FrameworkLabel = function(name) return "The " .. name end
    for _, name in ipairs({ "buttons", "window", "main" }) do
        load_module(("raven_hub/client/%s.lua"):format(name))
    end
end

local PAGE <const> = { clock = 100, duty = { 1, 2, 3 }, battles = {}, players = 5, most = 48, rewards = { seconds = 60, list = { { minutes = 60, state = "open", kind = "item", name = "bread", count = 2 } } } }

local function answer(page)
    world.handlers["raven_hub:answer"](world.sent[#world.sent][2], page == nil and HubWire.pack(PAGE) or page)
end

local function open(at)
    world.out.open(at)
    answer()
    return world.page[#world.page]
end

local function ids(list)
    local out = {}
    for i, entry in ipairs(list) do
        out[i] = entry.id
    end
    return out
end

test("the key opens it once the server has answered, and closes it again", function()
    boot()
    eq(world.keys, { hub = "I" })
    world.commands.hub()
    world.commands.hub()
    eq({ #world.sent, #world.page, world.out.isOpen() }, { 1, 0, false })
    answer()
    local first = world.page[1]
    eq({ first.action, world.focus, world.out.isOpen(), first.page.players, first.page.rewards.list[1].label, first.words.id, first.words.key, first.parts.me.name }, { "open", true, true, 5, "The bread", 44, "I", "Anna" })
    world.commands.hub()
    eq({ world.page[2].action, world.focus, world.out.isOpen() }, { "close", false, false })
end)

test("it stays closed without a character, in the pause menu, and while a hook or a script says no", function()
    boot()
    for _, key in ipairs({ "ready", "paused" }) do
        local before = world[key]
        world[key] = key == "paused"
        eq({ world.out.open(), #world.sent }, { false, 0 })
        world[key] = before
    end
    world.caller = "arena"
    world.out.block(true)
    eq(world.out.open(), false)
    world.caller = "other"
    world.out.block(false)
    eq(world.out.open(), false)
    world.handlers.onClientResourceStop("arena")
    eq(world.out.open(), true)
    answer()
    world.out.block(true)
    eq(world.out.isOpen(), false)
    boot()
    Config.Hooks.CanOpen = function() return false, "marked" end
    eq({ world.out.open(), world.notes }, { false, { { "Marked on your map", "error", "marked" } } })
    Config.Hooks.CanOpen = function() return false, "Not in this place" end
    world.out.open()
    eq(world.notes[2], { "Not in this place", "error" })
end)

test("a server that does not answer is said once, and a late answer opens nothing", function()
    boot()
    world.out.open()
    pass(15000)
    eq(world.notes, { { "That did not work, try again", "error", "no_answer" } })
    answer()
    eq({ #world.page, world.out.isOpen() }, { 0, false })
    world.out.open()
    answer(false)
    eq({ #world.notes, world.out.isOpen() }, { 2, false })
    world.handlers["raven_hub:answer"](99, HubWire.pack(PAGE))
    eq(#world.page, 0)
end)

test("a player who leaves while it is asked does not get the window", function()
    boot()
    world.out.open()
    world.ready = false
    answer()
    eq(world.out.isOpen(), false)
end)

test("only what runs and what the job may see is shown", function()
    boot()
    local parts = open().parts
    eq({ ids(parts.categories[1].buttons), #parts.categories[2].buttons, ids(parts.banners), ids(parts.events), ids(parts.rail) }, { { "shop", "bad", "read" }, 0, { "banner:1", "banner:3" }, { "event:1" }, { "home", "news", "report" } })
    eq({ parts.banners[1].does, parts.banners[2].does, parts.news[1].button, parts.news[2].button, parts.events[1].does }, { true, false, "Go", nil, "waypoint" })
    world.me = { name = "Anna", job = "police", grade = 3 }
    world.runs.raven_travel, world.anywhere, world.runs.raven_hud, world.mode, world.runs.raven_admin = true, true, true, "middle", nil
    world.handlers["esx:setJob"]()
    world.handlers.onClientResourceStart("raven_hud")
    pass(200)
    eq(#world.page, 2)
    parts = world.page[2].parts
    eq({ ids(parts.categories[1].buttons), ids(parts.rail) }, { { "shop", "bad", "chief", "read" }, { "home", "news", "own:travel", "settings" } })
    eq({ parts.settings[1].id, parts.settings[1].value, parts.settings[1].choices }, { "set:hud", 2, { "Corner", "Middle" } })
end)

test("a press closes the window and does its work, a page only turns", function()
    boot()
    open()
    eq({ world.nui.press({ id = "read" }), world.out.isOpen() }, { { ok = true, at = "news" }, true })
    eq({ world.nui.press({ id = "shop" }) }, { { ok = true }, 1 })
    eq({ world.out.isOpen(), world.did }, { false, { { "open", nil, "main", 2 } } })
    open()
    world.nui.press({ id = "event:1" })
    eq({ world.did[2], world.notes[1][3] }, { { "waypoint", 1.0, 2.0 }, "marked" })
    open()
    world.nui.press({ id = "news:1" })
    eq(world.did[3], { "command", "shop" })
end)

test("a script that fails is said, and leaves the window closed", function()
    boot()
    open()
    world.nui.press({ id = "bad" })
    eq({ world.out.isOpen(), world.notes }, { false, { { "This is not possible now", "error", "refused" } } })
end)

test("the page can not press what is not shown", function()
    boot()
    open()
    for _, id in ipairs({ "gone", "chief", "nothing", "banner:2", "banner:3", "banner:9", "event:2", "news:2", "own:travel", "own:set", "own:home", "match:gangs", "match:nothing", "set:hud", "rail:shop", "home", "x:1", "" }) do
        eq(world.nui.press({ id = id }).ok, false, id)
    end
    for _, data in ipairs({ {}, { id = 5 }, { id = {} }, "x" }) do
        eq(world.nui.press(data).ok, false)
    end
    Config.Hooks.CanSee = function(name) return name ~= "shop" end
    eq(world.nui.press({ id = "shop" }).ok, false)
    Config.Hooks.CanSee = nil
    Config.Hooks.WillUse = function() return false, "marked" end
    eq(world.nui.press({ id = "shop" }), { ok = false, text = "Marked on your map" })
    eq({ world.did, world.out.isOpen() }, { {}, true })
    world.nui.close()
    Config.Hooks.WillUse = nil
    eq(world.nui.press({ id = "shop" }).ok, false)
end)

test("travel and the rewards open the script they belong to", function()
    boot()
    world.runs.raven_travel, world.runs.raven_rewards, world.anywhere = true, true, true
    open()
    local asked = {}
    Config.Hooks.WillUse = function(name) asked[#asked + 1] = name end
    world.nui.press({ id = "own:travel" })
    open()
    world.nui.press({ id = "own:rewards" })
    eq({ world.did, asked }, { { { "travel" }, { "rewards" } }, { "travel", "rewards" } })
    world.anywhere = false
    open()
    eq(world.nui.press({ id = "own:travel" }).ok, false)
end)

test("two things with one name each open their own", function()
    local function opens(name)
        return { name = "phone", label = "Phone", resource = "shop", export = "open", args = { name } }
    end
    boot(function(config)
        config.Categories[1].buttons = { opens("app"), { name = "battle", label = "Battles", resource = "shop", export = "open", args = { "rooms" } }, { name = "travel", label = "Trips", resource = "shop", export = "open", args = { "trips" } } }
        config.Rail = { "home", "travel", opens("rail") }
        config.Settings = { opens("settings") }
        config.Battles.join = { resource = "shop", export = "open", args = { "schedule" } }
    end)
    world.runs.raven_travel, world.anywhere = true, true
    local asked = {}
    Config.Hooks.WillUse = function(name) asked[#asked + 1] = name end
    local parts = open().parts
    eq({ parts.categories[1].buttons[1].id, parts.rail[3].id, parts.settings[1].id, parts.battles.gangs.does }, { "phone", "rail:phone", "set:phone", "look" })
    for i, id in ipairs({ "phone", "rail:phone", "set:phone", "match:gangs", "battle", "travel", "own:travel" }) do
        pass(2000)
        open()
        world.nui.press({ id = id })
        eq(#world.did, i, id)
    end
    eq(world.did, { { "open", nil, "app" }, { "open", nil, "rail" }, { "open", nil, "settings" }, { "open", nil, "schedule" }, { "open", nil, "rooms" }, { "open", nil, "trips" }, { "travel" } })
    eq(asked, { "phone", "phone", "set:phone", "match:gangs", "battle", "travel", "travel" })
end)

test("everything in the shipped config opens what is written there", function()
    boot(nil, true)
    world.runs = setmetatable({}, { __index = function() return true end })
    world.anywhere, world.mode = true, "corner"
    world.me = { name = "Anna", job = "police", grade = 4 }
    for _, name in ipairs({ "raven_gangsystem", "raven_battleworld", "raven_gameshop", "raven_billing", "raven_alljob", "raven_agency", "raven_police", "raven_ambulance", "raven_phone", "raven_rewards" }) do
        exports[name] = setmetatable({}, { __index = function(_, export)
            return function(_, ...) world.did[#world.did + 1] = table.concat({ name, export, ... }, " ") end
        end })
    end
    local parts, all = open().parts, {}
    for _, page in ipairs(parts.categories) do
        for _, id in ipairs(ids(page.buttons)) do
            all[#all + 1] = id
        end
    end
    for _, list in ipairs({ parts.banners, parts.events }) do
        for _, entry in ipairs(list) do
            all[#all + 1] = entry.does and entry.id or nil
        end
    end
    for mode in pairs(parts.battles) do
        eq(HubButtons.press("match:" .. mode).args, { "schedule" })
    end
    for _, id in ipairs(all) do
        eq(HubButtons.press(id) ~= false, true, id)
    end
    assert(#all >= 15, #all)
    for _, case in ipairs({ { "battle", "raven_battleworld open rooms" }, { "match:gangs", "raven_battleworld open schedule" }, { "phone", "raven_phone open" }, { "set:phone", "raven_phone openApp settings" }, { "own:rewards", "raven_rewards open" } }) do
        world.did = {}
        pass(2000)
        open()
        world.nui.press({ id = case[1] })
        eq(world.did, { case[2] })
    end
end)

test("a way to a page that is not there is not shown, and can not be pressed", function()
    boot(function(config)
        config.Categories = {
            { name = "a", label = "A", buttons = { { name = "to_b", label = "B", page = "b" }, { name = "to_staff", label = "Staff", page = "report" }, { name = "to_home", label = "Home", page = "home" } } },
            { name = "b", label = "B", buttons = { { name = "to_c", label = "C", page = "c" } } },
            { name = "c", label = "C", buttons = { { name = "back", label = "B", page = "b" } } },
        }
        config.Features.news = false
        config.News[1] = { title = "Hi" }
        config.Settings = {}
    end)
    world.runs.raven_admin = nil
    local parts = open().parts
    eq({ ids(parts.categories[1].buttons), #parts.categories[2].buttons, #parts.categories[3].buttons, parts.banners[1].does }, { { "to_home" }, 0, 0, false })
    for _, id in ipairs({ "to_b", "to_staff", "to_c", "banner:1" }) do
        eq(world.nui.press({ id = id }).ok, false, id)
    end
    world.caller, world.runs.club = "club", true
    eq(world.out.addButton("c", { name = "club", label = "Club", export = "open" }), true)
    pass(200)
    parts = world.page[#world.page].parts
    eq({ ids(parts.categories[1].buttons), ids(parts.categories[2].buttons), ids(parts.categories[3].buttons) }, { { "to_b", "to_home" }, { "to_c" }, { "back", "club" } })
    world.runs.raven_admin = true
    eq(world.nui.press({ id = "to_staff" }), { ok = true, at = "report" })
end)

test("jobs hide banners, events, announcements and settings as they hide buttons", function()
    boot(function(config)
        local chief = { police = 3 }
        config.Banners = { { title = "One", jobs = chief, page = "news" }, { title = "Two" } }
        config.Schedule = { { label = "Race", times = "18:00", jobs = chief, command = "race" } }
        config.News = { { title = "Hi", button = "Go", command = "shop", jobs = chief } }
        config.Settings[1].jobs = chief
    end)
    world.runs.raven_hud, world.mode = true, "corner"
    local parts = open().parts
    eq({ ids(parts.banners), #parts.events, #parts.news, #parts.settings }, { { "banner:2" }, 0, 0, 0 })
    for _, id in ipairs({ "banner:1", "event:1", "news:1" }) do
        eq(world.nui.press({ id = id }).ok, false, id)
    end
    eq({ world.nui.set({ name = "set:hud", value = 2 }).ok, world.mode }, { false, "corner" })
    world.me.grade = 3
    eq({ world.nui.set({ name = "set:hud", value = 2 }).ok, world.mode }, { true, "middle" })
    eq(world.nui.press({ id = "event:1" }).ok, true)
end)

test("a config or a function of the owner that fails does not leave it half open", function()
    boot(function(config) config.Report = nil end)
    eq(ids(open().parts.rail), { "home", "news" })
    eq(world.nui.report({ text = "somebody is stuck" }).ok, false)
    boot()
    Config.ServiceReports = function() error("gone wrong") end
    eq(ids(open().parts.rail), { "home", "news" })
    boot()
    local whole = Config.FrameworkMe
    Config.FrameworkMe = function() error("gone wrong") end
    world.out.open()
    eq(pcall(answer), false)
    eq({ world.out.isOpen(), world.focus, #world.page }, { false, nil, 0 })
    Config.FrameworkMe = whole
    open()
    eq(world.out.isOpen(), true)
end)

test("the pause menu that opens while it is asked keeps it closed", function()
    boot()
    world.out.open()
    world.paused = true
    answer()
    eq({ world.out.isOpen(), #world.page }, { false, 0 })
end)

test("the page closes with the key the player has set", function()
    for _, case in ipairs({ { "t_K", "K" }, { "b_1000", "" }, { nil, "I" }, { "", "I" } }) do
        boot()
        world.bound = case[1]
        eq(open().words.key, case[2])
    end
end)

test("the picture of the character is given back, also when the resource stops before it is there", function()
    boot()
    open()
    local shot = world.threads[1]
    assert(coroutine.resume(shot))
    world.handlers.onResourceStop("raven_hub")
    eq(world.did, { { "face", 1 } })
    boot()
    open()
    world.drawn = true
    assert(coroutine.resume(world.threads[1]))
    eq({ world.page[2].action, world.page[2].url:match("^https://nui%-img/head_1/head_1") ~= nil }, { "face", true })
    world.nui.close()
    eq(world.did, { { "face", 1 } })
    boot()
    open()
    shot = world.threads[1]
    assert(coroutine.resume(shot))
    world.nui.close()
    assert(coroutine.resume(shot))
    eq({ world.did, #world.page }, { { { "face", 1 } }, 2 })
end)

test("a setting is changed in the script it belongs to", function()
    boot()
    world.runs.raven_hud, world.mode = true, "corner"
    open()
    eq({ world.nui.set({ name = "set:hud", value = 2 }).ok, world.mode }, { true, "middle" })
    world.locked = true
    eq({ world.nui.set({ name = "set:hud", value = 1 }).ok, world.mode }, { false, "middle" })
    world.locked = false
    for _, data in ipairs({ { name = "set:hud", value = 3 }, { name = "set:hud", value = "x" }, { name = "set:hud", value = 1.5 }, { name = "set:phone", value = 1 }, { name = "hud", value = 1 }, { value = 1 }, "x" }) do
        eq(world.nui.set(data).ok, false)
    end
    world.runs.raven_hud = nil
    eq(world.nui.set({ name = "set:hud", value = 1 }).ok, false)
end)

test("a message to the staff is one line of a command and nothing else", function()
    boot()
    open()
    for _, text in ipairs({ "", "    ", "abcd", " a  b ", ("a"):rep(301), "\n\n;;;;;", "\255\255\255\255\255\255", 5, {} }) do
        eq(world.nui.report({ text = text }).ok, false)
    end
    eq({ world.did, world.out.isOpen() }, { {}, true })
    eq(world.nui.report({ text = " somebody\nis stuck;quit \r here " }).ok, true)
    eq({ world.did, world.out.isOpen() }, { { { "command", "report somebody is stuck quit here" } }, false })
    eq(open().parts.again, 60)
    eq(world.nui.report({ text = "once more please" }).ok, false)
    pass(60000)
    eq(world.nui.report({ text = "ช่วยด้วยครับ" }).ok, true)
    open()
    pass(60000)
    world.runs.raven_admin = nil
    eq({ world.nui.report({ text = "nobody is there" }).ok, #world.did }, { false, 2 })
end)

test("other scripts add buttons, and lose them when they stop", function()
    boot()
    world.runs.club, world.caller = true, "club"
    local add = world.out.addButton
    eq({ add("empty", { name = "club", label = "Club", icon = "star", export = "open" }) }, { true })
    eq(ids(open().parts.categories[2].buttons), { "club" })
    eq({ add("empty", { name = "club", label = "The club", event = "club:open" }) }, { true })
    pass(200)
    eq(world.page[#world.page].parts.categories[2].buttons[1].label, "The club")
    world.nui.press({ id = "club" })
    eq(world.did[1], { "event", "club:open" })
    local wrong = {
        { "nowhere", { name = "a", label = "A", event = "x" }, "there is no page nowhere" }, { "empty", 5, "has to be a table" }, { "empty", { name = "a", label = "A" }, "a: it does nothing, write export, event, command, waypoint or page" },
        { "empty", { name = "shop", label = "A", event = "x" }, "there is another button shop" },
        { "empty", { name = "news:1", label = "A", event = "x" }, "news:1: a name can not have a :" }, { "empty", { name = "a", label = "A", page = "nowhere" }, "there is no page nowhere" },
    }
    for _, case in ipairs(wrong) do
        eq({ add(case[1], case[2]) }, { false, case[3] })
    end
    world.caller = "other"
    eq({ add("empty", { name = "club", label = "Mine", event = "x" }) }, { false, "there is another button club" })
    eq({ world.out.removeButton("club"), world.out.removeButton(nil) }, { false, false })
    world.handlers.onClientResourceStop("club")
    eq(#open().parts.categories[2].buttons, 0)
end)

test("a second page is only turned to while it is open", function()
    boot()
    eq({ open("news").at, world.out.open("settings"), world.page[2], world.out.open(), #world.page }, { "news", true, { action = "turn", at = "settings" }, false, 2 })
end)

test("the page asks for new numbers, and too many wait their turn", function()
    boot()
    open()
    pass(10000)
    local before = #world.sent
    for _ = 1, 5 do
        world.nui.look()
    end
    eq(#world.sent - before, 3)
    pass(3000)
    eq(#world.sent - before, 5)
    world.nui.close()
    eq({ world.nui.look() }, { { ok = false }, 1 })
end)

test("closing answers what is still asked, and leaving closes it", function()
    boot()
    open()
    local got = 0
    HubWindow.ask(function(page) got = got + 1 eq(page, nil) end)
    world.handlers["esx:onPlayerLogout"]()
    pass(20000)
    eq({ got, world.out.isOpen(), world.focus }, { 1, false, false })
end)
