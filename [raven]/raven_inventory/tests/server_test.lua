local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

local world
local BAT <const> = "WEAPON_POOLCUE_LV3"

function GetHashKey(name) return name end
function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_inventory" end
function GetResourceState(name) return name == "raven_police" and world.police and "started" or "missing" end
function GetPlayerPed(id) return world.players[id] and id + 100 or 0 end
function GetPlayerRoutingBucket() return 7 end
function GetEntityCoords(ped) return world.players[ped - 100].at end
function GetEntityHealth(ped) return world.players[ped - 100].dead and 0 or 200 end
function GetSelectedPedWeapon(ped) return world.players[ped - 100].weapon end
function GetVehiclePedIsIn() return 0 end
function Player(id)
    local state = world.players[id].state
    state.set = function(_, name, value) state[name] = value end
    return { state = state }
end
function AddStateBagChangeHandler() end
function SetTimeout(_, fn) fn() end
function CreateThread(fn) world.thread = coroutine.create(fn) end
function Wait() coroutine.yield() end
function AddEventHandler(name, fn) world.handlers[name] = fn end
RegisterNetEvent = AddEventHandler
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name:gsub("raven_inventory:", ""), target, ... } end

local function person(id, job, onDuty)
    return { job = { name = job, grade = 0, onDuty = onDuty }, at = vector3(id * 1.0, 0.0, 0.0), state = {} }
end

local function start(job, onDuty, older)
    world = { time = 100000, handlers = {}, sent = {}, api = {}, cases = {}, cuffed = {}, police = true,
        players = { person(1, job, onDuty), person(2, "unemployed") } }
    Config = { HiddenAccounts = {}, HandsUp = { enabled = true } }
    exports = setmetatable({ raven_police = {
        isCuffed = function(_, id) return world.cuffed[id] == true end,
        addCase = function(_, ...) world.cases[#world.cases + 1] = { ... } end,
    } }, { __call = function(_, name, fn) world.api[name] = fn end })
    for _, file in ipairs({ "search", "rob", "locale", "events" }) do
        load_module(("raven_inventory/config/config.%s.lua"):format(file))
    end
    if older then
        Config.EventRoute.serverPlayerLogout = nil
    end
    Config.Search.adminCommand = nil
    Config.FrameworkLog = function() end
    Config.FrameworkMessage = function(key) return key end
    Config.FrameworkNotify = function(id, key) world.sent[#world.sent + 1] = { "notify", id, key } end
    Config.FrameworkCanGive = function() return true end
    Config.FrameworkPlayer = function(id)
        local p = world.players[id]
        local none = function() return {} end
        return p and { source = id, job = p.job, name = function() return "P" .. id end, admin = function() return false end,
            accounts = none, items = none, weapons = none }
    end
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_lib/shared/domain/robrules.lua")
    load_module("raven_inventory/config/functions/config.functions.server.lua")
    load_module("raven_inventory/server/robbans.lua")
    load_module("raven_inventory/server/main.lua")
end

local function fire(id, name, ...)
    source = id
    world.handlers["raven_inventory:" .. name](...)
end

local function told()
    local out = {}
    for _, line in ipairs(world.sent) do
        out[#out + 1] = line[1] == "notify" and line[3] or line[1]
    end
    world.sent = {}
    return out
end

local function second()
    world.time = world.time + 1000
    assert(coroutine.resume(world.thread))
end

local function rob()
    world.players[1].weapon = BAT
    fire(1, "robStart", 2)
    world.time = world.time + 7000
    fire(1, "robFinish")
end

test("a_job_searches_on_duty_only_and_the_search_ends_with_the_duty", function()
    start("police", false)
    fire(1, "search", 2)
    eq(told(), { "search_duty" })
    world.players[1].job.onDuty = true
    world.time = world.time + 5000
    fire(1, "search", 2)
    eq(told(), { "searchOpen" })
    second()
    second()
    eq(told(), {})
    world.players[1].job.onDuty = false
    second()
    eq(told(), { "searchClosed" })
end)

test("without_duty_in_the_config_or_in_the_core_a_job_always_searches", function()
    start("council", nil)
    fire(1, "search", 2)
    eq(told(), { "searchOpen" })
    start("police", false)
    Config.Search.duty = nil
    fire(1, "search", 2)
    eq(told(), { "searchOpen" })
end)

test("police_rob_nobody_on_duty_and_may_off_duty", function()
    start("police", true)
    fire(2, "handsUp", true)
    rob()
    eq(told(), { "rob_job" })
    world.players[1].job.onDuty = false
    world.time = world.time + 5000
    rob()
    eq(told(), { "robProgress", "rob_target", "searchOpen" })
end)

test("the_next_character_does_not_start_with_the_hands_up", function()
    for _, older in ipairs({ false, true }) do
        start("unemployed", nil, older)
        fire(2, "handsUp", true)
        eq({ world.players[2].state.handsUp, world.api.isHandsUp(2) }, { true, true })
        world.handlers["esx:playerLogout"](2)
        eq({ world.players[2].state.handsUp, world.api.isHandsUp(2) }, { false, false })
        world.handlers["esx:playerLogout"](1)
        eq(world.players[1].state.handsUp, nil, "nothing is sent about who never had them up")
    end
end)

test("a_robbery_ends_at_once_when_one_of_the_two_leaves_the_character", function()
    for who = 1, 2 do
        start("unemployed")
        fire(2, "handsUp", true)
        rob()
        eq(told(), { "robProgress", "rob_target", "searchOpen" })
        world.handlers["esx:playerLogout"](who)
        eq({ told(), world.api.isRobbing(1), world.players[2].state.searched, world.players[2].state.handsUp }, { { "searchClosed" }, false, false, false })
    end
    start("unemployed")
    fire(2, "handsUp", true)
    world.players[1].weapon = BAT
    fire(1, "robStart", 2)
    world.handlers["esx:playerLogout"](2)
    eq({ told(), world.api.isRobbing(1) }, { { "robProgress", "rob_target", "robStopped" }, false })
end)

test("a_ban_on_robbing_belongs_to_the_script_that_made_it_and_stays", function()
    start("unemployed")
    GetInvokingResource = function() return "event" end
    world.api.forbidRob(2, true)
    world.handlers["esx:playerLogout"](2)
    world.cuffed[2] = true
    rob()
    eq(told(), { "rob_refused" })
end)

test("somebody_in_handcuffs_can_be_robbed_and_it_is_a_case_on_the_board", function()
    start("unemployed")
    rob()
    eq(told(), { "rob_not_helpless" })
    eq(world.cases, {})
    world.cuffed[2] = true
    world.time = world.time + 5000
    rob()
    eq(told(), { "robProgress", "rob_target", "searchOpen" })
    eq(world.cases, { { "rob", vector3(2.0, 0.0, 0.0), { by = 2, weapon = BAT, bucket = 7 } } })
end)

test("who_nobody_may_rob_is_not_robbed_in_handcuffs_either", function()
    start("unemployed")
    GetInvokingResource = function() return "event" end
    world.cuffed[2] = true
    world.api.forbidRob(2, true)
    rob()
    eq({ told(), #world.cases }, { { "rob_refused" }, 0 })
    world.api.forbidRob(2, false)
    world.time = world.time + 5000
    rob()
    eq({ told(), #world.cases }, { { "robProgress", "rob_target", "searchOpen" }, 1 })
end)

test("who_nobody_may_rob_is_not_searched_by_a_job_either", function()
    start("police", true)
    GetInvokingResource = function() return "match" end
    world.api.forbidRob(2, true)
    fire(1, "search", 2)
    world.api.searchPlayer(1, 2)
    eq({ told(), world.api.isSearched(2) }, { { "search_refused", "search_refused" }, false })
    world.api.searchPlayer(1, 2, true)
    eq({ told(), world.api.isSearched(2) }, { { "searchOpen" }, true })
    world.api.forbidRob(2, true)
    second()
    eq(told(), {})
    world.api.endSearch(1)
    world.api.forbidRob(2, false)
    told()
    world.api.searchPlayer(1, 2)
    eq(told(), { "searchOpen" })
end)

test("a_search_ends_when_the_player_becomes_somebody_nobody_may_rob", function()
    start("police", true)
    GetInvokingResource = function() return "match" end
    world.api.searchPlayer(1, 2)
    told()
    world.api.forbidRob(2, true)
    eq({ told(), world.api.isSearched(2) }, { { "searchClosed" }, false })

    start("police", true)
    Config.Hooks.CanSearch = function()
        world.api.forbidRob(2, true)
        return true
    end
    world.api.searchPlayer(1, 2)
    eq({ told(), world.api.isSearched(2) }, { { "search_refused" }, false })
end)

test("without_raven_police_nobody_is_cuffed_and_a_robbery_goes_on", function()
    start("unemployed")
    world.police = false
    world.cuffed[2] = true
    eq({ world.api.isLocked(2) }, { false, Config.Locale.GAME.locked })
    fire(2, "handsUp", true)
    rob()
    eq({ told(), #world.cases }, { { "robProgress", "rob_target", "searchOpen" }, 0 })
end)

test("somebody_in_handcuffs_searches_robs_and_raises_nothing", function()
    start("police", true)
    world.cuffed[1] = true
    eq((world.api.isLocked(1)), true)
    fire(1, "search", 2)
    eq(told(), { "locked" })
    fire(1, "handsUp", true)
    eq(world.api.isHandsUp(1), false)
    world.players[1].job = { name = "unemployed", grade = 0 }
    fire(2, "handsUp", true)
    rob()
    eq(told(), { "rob_refused" })
end)

--@ Two bags with pieces. The main name answers the way the core does: it counts every piece, takes any and gives full ones
local function withPieces()
    local bags = { {}, { can__0_1 = 2, bread = 3 } }
    local plain = Config.FrameworkPlayer
    Config.FrameworkPlayer = function(id)
        local player, bag = plain(id), bags[id]
        player.count = function(name) return name == "can" and (bag.can__0_1 or 0) or bag[name] or 0 end
        player.piece = function(name) return name:find("^can") and "can" or nil, name == "can" end
        player.canCarry = function() return true end
        player.flush = function() end
        player.removeItem = function(name, amount)
            if world.stuck then
                return false
            end
            name = name == "can" and "can__0_1" or name
            bag[name] = bag[name] - amount
        end
        player.addItem = function(name, amount)
            name = name == "can" and "can__0_5" or name
            bag[name] = (bag[name] or 0) + amount
            return true
        end
        return player
    end
    return bags
end

test("a_search_moves_one_piece_as_it_is_and_never_the_main_name", function()
    start("police", true)
    Config.Search.jobs.police.confiscate = false
    local bags = withPieces()
    world.api.searchPlayer(1, 2, true)
    fire(1, "searchAction", "take", "items", "can", 1)
    eq(bags, { {}, { can__0_1 = 2, bread = 3 } })
    world.time = world.time + 1000
    fire(1, "searchAction", "take", "items", "can__0_1", 1)
    eq(bags, { { can__0_1 = 1 }, { can__0_1 = 1, bread = 3 } })
end)

test("what_could_not_be_taken_is_not_given", function()
    start("police", true)
    local bags = withPieces()
    world.stuck = true
    world.api.searchPlayer(1, 2, true)
    fire(1, "searchAction", "take", "items", "bread", 1)
    eq(bags, { {}, { can__0_1 = 2, bread = 3 } })
end)

test("a_rule_with_the_main_name_holds_for_its_pieces", function()
    start("unemployed")
    Config.Rob.take = { items = { type = "blacklist", list = { "Can" } } }
    load_module("raven_inventory/server/main.lua")
    local bags = withPieces()
    world.cuffed[2] = true
    rob()
    told()
    fire(1, "searchAction", "take", "items", "can__0_1", 1)
    world.time = world.time + 1000
    fire(1, "searchAction", "take", "items", "bread", 1)
    eq(bags, { { bread = 1 }, { can__0_1 = 2, bread = 2 } })
end)

test("both_are_saved_together_after_a_move_and_not_after_one_that_failed", function()
    start("police", true)
    local together, held = {}, { 500, 0 }
    Config.FrameworkSaveTogether = function(one, other) together[#together + 1] = { one, other } end
    local plain = Config.FrameworkPlayer
    Config.FrameworkPlayer = function(id)
        local player = plain(id)
        player.money = function() return held[id] end
        player.removeMoney = function(_, amount) held[id] = held[id] - amount return true end
        player.addMoney = function(_, amount) held[id] = held[id] + amount return true end
        return player
    end
    held = { 0, 500 }
    Config.Search.jobs.police.take = true
    fire(1, "search", 2)
    fire(1, "searchAction", "take", "accounts", "black_money", 200)
    eq(held, { 200, 300 })
    eq(together, { { 1, 2 } })
    world.time = world.time + 1000
    fire(1, "searchAction", "take", "accounts", "black_money", 900)
    eq(#together, 1)
end)
