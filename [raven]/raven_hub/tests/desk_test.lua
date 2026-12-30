--@ The server with stand-ins for the core and the other scripts

local world

function AddEventHandler(name, fn) world.handlers[name] = fn end
function CreateThread(fn) fn() end
function GetGameTimer() return world.now end
function GetConvar(_, usual) return usual end
function GetConvarInt() return 2048 end
function GetNumPlayerIndices() world.asked.players = (world.asked.players or 0) + 1 return world.count end
function GetPlayerTimeOnline(id) return world.ready[id] and 125.9 or 0 end
function GetResourceState(name) return world.runs[name] and "started" or "missing" end
function LoadResourceFile(_, file) return world.files[file] end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function vector3(x, y, z) return { x = x, y = y, z = z } end

local function count(name, value)
    return function(...)
        world.asked[name] = (world.asked[name] or 0) + 1
        return type(value) == "function" and value(...) or value
    end
end

local function boot(change, runs)
    world = { handlers = {}, sent = {}, now = 1000, count = 12, ready = { [1] = true, [2] = true }, runs = runs or {}, files = {}, asked = {}, errors = {}, out = {}, warned = {}, police = { "on", "on", "off" } }
    Console = {
        loaded = function(many, what) world.loaded = { many, what } end, error = function(_, text, ...) world.errors[#world.errors + 1] = text:format(...) end,
        warning = function(_, text, ...) world.warned[#world.warned + 1] = text:format(...) end,
    }
    exports = setmetatable({
        raven_core = {
            getSharedObject = function()
                return {
                    GetPlayerFromId = function(id) return world.ready[id] and { identifier = "char1:" .. id, dropping = world.leaves == id } or nil end,
                    GetExtendedPlayers = function(_, name)
                        world.asked.jobs = (world.asked.jobs or 0) + 1
                        local out = {}
                        for i, state in ipairs(name == "police" and world.police or {}) do
                            out[i] = { getJob = function() return { name = "police", onDuty = state == "on" } end }
                        end
                        return out
                    end,
                }
            end,
            secureEvent = function(_, name, rules, fn)
                world.rules = rules
                world.handlers[name] = fn
                return true
            end,
        },
        raven_police = { countPolice = count("police", 7) },
        raven_phone = { getNumber = count("number", function(_, id) return id == 1 and "0811112222" or nil end), formatNumber = function(_, number) return number:sub(1, 3) .. " " .. number:sub(4) end },
        raven_rewards = {
            getProgress = function(_, id) return id == 1 and { seconds = 4000, still = false } or nil end,
            getToday = function() return { { minutes = 60, state = "taken", things = { { kind = "item", name = "bread", count = 3 } } }, { minutes = 90, state = "open", things = {} } } end,
        },
        raven_battleworld = { getSchedule = count("schedule", function() return world.plan end) },
    }, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "buttons", "banners", "schedule", "news" }) do
        load_module("raven_hub/config/config." .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "shared/domain/features", "shared/domain/book", "shared/domain/wire", "config/functions/config.framework.server", "config/functions/config.services.server", "server/desk", "server/main" }) do
        load_module("raven_hub/" .. file .. ".lua")
    end
end

local function look(id, request)
    world.sent = {}
    world.handlers["raven_hub:look"](id, request or 1)
    local last = world.sent[1]
    return last and HubWire.unpack(last[4]), last
end

test("alone it answers with what it knows itself", function()
    boot()
    local page, sent = look(1, 9)
    eq({ sent[1], sent[2], sent[3] }, { "raven_hub:answer", 1, 9 })
    eq({ page.players, page.most, page.duty, page.session, page.number, page.rewards, page.battles }, { 12, 2048, { 2, 0, 0 }, 125, nil, nil, {} })
    assert(page.clock >= 0 and page.clock < 604800)
    eq({ world.errors, world.warned, world.loaded[2] }, { {}, {}, "buttons" })
end)

test("the other scripts fill in the rest", function()
    boot(nil, { raven_police = true, raven_phone = true, raven_rewards = true, raven_battleworld = true })
    local now = os.time()
    world.plan = { { at = now + 60, mode = "gangs", note = "Final", a = "x", code = 5 }, { at = now - 5, mode = "gangs" }, { at = now + 90, mode = "open", note = "" }, { at = "x", mode = "open" }, { at = now + 99 } }
    local page = look(1)
    eq({ page.duty[1], page.number }, { 7, "081 1112222" })
    eq(page.rewards, { seconds = 4000, still = false, list = { { minutes = 60, state = "taken", kind = "item", name = "bread", count = 3 }, { minutes = 90, state = "open", count = 1 } } })
    eq({ #page.battles, page.battles[1].mode, page.battles[1].note, page.battles[2].note }, { 2, "gangs", "Final", nil })
    assert(page.battles[1].left >= 59 and page.battles[1].left <= 60)
    page = look(2)
    eq({ page.number, page.rewards }, { nil, nil })
end)

test("a premium reward is locked for somebody without premium", function()
    boot(nil, { raven_rewards = true })
    local pass
    exports.raven_rewards.getProgress = function() return { seconds = 9000, premium = pass, still = false } end
    exports.raven_rewards.getToday = function() return { { minutes = 60, premium = true, state = "open", things = {} }, { minutes = 90, premium = true, state = "taken", things = {} }, { minutes = 120, state = "ready", things = {} } } end
    local function states()
        local out = {}
        for i, entry in ipairs(look(1).rewards.list) do
            out[i] = entry.state
        end
        return out
    end
    pass = false
    eq(states(), { "locked", "taken", "ready" })
    pass = true
    eq(states(), { "open", "taken", "ready" })
end)

test("no more rounds of a mode than the config says", function()
    boot(function(config) config.Battles.most = 2 end, { raven_battleworld = true })
    world.plan = {}
    for i = 1, 5 do
        world.plan[i] = { at = os.time() + i * 100, mode = "gangs" }
    end
    eq(#look(1).battles, 2)
end)

test("nobody without a character gets an answer with numbers, and a request is a number", function()
    boot()
    local _, sent = look(5, 3)
    eq({ sent[3], sent[4] }, { 3, false })
    world.leaves = 1
    _, sent = look(1, 4)
    eq(sent[4], false)
    for _, request in ipairs({ "1", 1.5, {}, true }) do
        world.sent = {}
        world.handlers["raven_hub:look"](2, request)
        eq(world.sent, {})
    end
    world.handlers["raven_hub:look"](2)
    eq(world.sent, {})
end)

test("the event is guarded, and somebody who lies on the ground can still look", function()
    boot()
    eq({ world.rules.rate, world.rules.alive, world.rules.notFrozen, world.rules.payload.args }, { Config.RateLimit, false, nil, 2 })
end)

test("what is hidden in raven_hud is hidden here, and is never sent", function()
    local file = "config/config.features.lua"
    local function duty(text, hud)
        boot(function(config) config.Features.duty.hud = hud end, { raven_hud = true, raven_police = true })
        world.files[file] = text
        return look(1).duty, world.asked.police
    end
    eq({ duty("Config = Config or {}\nConfig.Features = { duty = { police = false } }") }, { { false, 0, 0 }, nil })
    eq({ duty("Config.Features = { duty = false }") }, { { false, false, 0 } })
    eq({ duty("Config.Features = { duty = false }", false) }, { { 7, 0, 0 }, 1 })
    for _, text in ipairs({ "this is no lua", "error('x')", "Config.Features = 5", "Config.Features = {}" }) do
        eq((duty(text)), { 7, 0, 0 })
    end
    eq({ duty(nil) }, { { 7, 0, 0 }, 1 })
end)

test("a script that fails counts as if it was not there, and says so once", function()
    boot(nil, { raven_police = true, raven_battleworld = true })
    exports.raven_police.countPolice = function() error("broken") end
    exports.raven_battleworld.getSchedule = function() error("broken too") end
    for _ = 1, 3 do
        eq(look(1).duty[1], 2)
        world.now = world.now + 60000
    end
    eq(#world.errors, 2)
end)

test("a full server that opens it at once asks everybody else one time", function()
    boot(nil, { raven_police = true, raven_battleworld = true, raven_phone = true, raven_rewards = true })
    world.plan = {}
    for i = 1, 8 do
        world.plan[i] = { at = os.time() + i * 600, mode = "gangs", note = "Round " .. i }
    end
    for id = 1, 2000 do
        world.ready[id] = true
    end
    local from, bytes = os.clock(), 0
    for id = 1, 2000 do
        world.handlers["raven_hub:look"](id, 1)
    end
    print(("2000 at once: %.1f ms"):format((os.clock() - from) * 1000))
    eq({ #world.sent, world.asked.players, world.asked.police, world.asked.schedule, world.asked.jobs }, { 2000, 1, 1, 1, 2 })
    world.now = world.now + 4999
    look(1)
    eq(world.asked.police, 1)
    world.now = world.now + 1
    look(1)
    eq(world.asked.police, 2)
    world.handlers.onResourceStop("raven_battleworld")
    look(1)
    eq(world.asked.police, 3)
end)

test("what is switched off is not asked for", function()
    boot(function(config)
        config.Features = { players = false, duty = false, rewards = false, profile = { phone = false }, events = { battles = false } }
    end, { raven_police = true, raven_battleworld = true, raven_phone = true, raven_rewards = true })
    local page = look(1)
    eq({ page.players, page.duty, page.session, page.number, page.rewards, page.battles }, { nil, {}, nil, nil, nil, {} })
    eq(world.asked, {})
end)

test("other scripts open and close it for a player", function()
    boot()
    eq({ world.out.open(1, "news"), world.out.open("2"), world.out.open(9), world.out.open(nil), world.out.close(1), world.out.close(9) }, { true, true, false, false, true, false })
    eq(world.sent, { { "raven_hub:open", 1, "news" }, { "raven_hub:open", 2 }, { "raven_hub:close", 1 } })
end)
