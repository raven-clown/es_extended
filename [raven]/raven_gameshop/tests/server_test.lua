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

function GetGameTimer() return world.time end
function GetConvar(_, default) return default end
function GetCurrentResourceName() return "raven_gameshop" end
function GetInvokingResource() return "my_script" end
function GetResourceState(name) return world.started[name] and "started" or "missing" end
function RegisterCommand(name, fn) world.commands[name] = fn end
function joaat(text) return #text end
GlobalState = { set = function() end }
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn) world.handlers[name] = fn end
RegisterNetEvent = AddEventHandler
function TriggerEvent() end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayers()
    local out = {}
    for id in pairs(world.players) do
        out[#out + 1] = tostring(id)
    end
    return out
end
function GetPlayerName(id) return world.players[id] and "Player" .. id end
function GetPlayerPed(id) return world.players[tonumber(id)] and tonumber(id) + 100 or 0 end
function GetEntityCoords(ped) return world.coords[ped - 100] end
function GetEntityHealth(ped) return world.dead[ped - 100] and 0 or 200 end
function GetPlayerRoutingBucket() return 0 end
function Player() return { state = {} } end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = {
    Await = function(p)
        while p.value == nil do
            coroutine.yield(0)
        end
        return p.value
    end,
    CreateThreadNow = function(fn)
        local thread = coroutine.create(fn)
        local ok, err = coroutine.resume(thread)
        if not ok then
            error(err)
        end
        if coroutine.status(thread) ~= "dead" then
            world.threads[#world.threads + 1] = thread
        end
    end,
}

--@ The fake database keeps the tables of things as they are, by a number
json = {
    encode = function(value)
        world.texts[#world.texts + 1] = value
        return tostring(#world.texts)
    end,
    decode = function(text)
        return text == "[]" and {} or world.texts[tonumber(text)]
    end,
}

MySQL = {
    ready = function(cb) Citizen.CreateThreadNow(cb) end,
    query = { await = function(sql, values)
        if world.dbDown then
            error("no database")
        end
        return sql:find("SELECT") and world.rows[values[1]] or {}
    end },
    scalar = { await = function(sql, values)
        if world.dbDown then
            error("no database")
        end
        if sql:find("users", 1, true) then
            return values[1]:find("^char:") and 1 or nil
        end
        return world.waiting[values[1]]
    end },
    update = { await = function(sql, values)
        if world.dbDown then
            error("no database")
        end
        if sql:find("_waiting", 1, true) then
            world.waiting[values[1]] = values[2]
        elseif sql:find("INSERT", 1, true) then
            for i = 1, #values, 4 do
                world.saves[values[i + 1]] = values[i + 2]
            end
        end
        return 1
    end },
    insert = { await = function(sql, values)
        world.vehicles[#world.vehicles + 1] = values
        return 1
    end },
}

local SPOT = { 10.0, 10.0, 30.0 }
local ITEMS = {
    box = { label = "Box", weight = 1 }, bread = { label = "Bread", weight = 1 }, gem = { label = "Gem", weight = 0 }, crown = { label = "Crown", weight = 0 },
    ring = { label = "Ring", weight = 0, limit = 2 }, coin = { label = "Coin", weight = 0 },
}

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = {}, money = {}, weapons = {}, max = 30 }
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return ITEMS[name] and { name = name, count = p.items[name] or 0 } or nil end
    p.addInventoryItem = function(name, n, _, force)
        local total = (p.items[name] or 0) + n
        if not force and ITEMS[name].limit and total > ITEMS[name].limit then
            return false
        end
        p.items[name] = total
        return true
    end
    p.removeInventoryItem = function(name, n)
        if p.keep == name or (p.items[name] or 0) < n then
            return false
        end
        p.items[name] = p.items[name] - n
        return true
    end
    p.getAccount = function(name) return { money = p.money[name] or 0 } end
    p.addAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) + n return true end
    p.removeAccountMoney = function(name, n)
        if world.onPay then
            world.onPay()
        end
        if p.keep == name then
            return false
        end
        p.money[name] = (p.money[name] or 0) - n
        return true
    end
    p.hasWeapon = function(name) return p.weapons[name] ~= nil end
    p.getWeapon = function(name) return 1, p.weapons[name] end
    p.addWeapon = function(name, ammo) p.weapons[name] = { ammo = ammo, components = {} } end
    p.removeWeapon = function(name) p.weapons[name] = nil end
    p.getWeight = function()
        local sum = 0
        for name, count in pairs(p.items) do
            sum = sum + ITEMS[name].weight * count
        end
        return sum
    end
    p.getMaxWeight = function() return p.max end
    return p
end

local ESX = {
    GetConfig = function() return { { name = "money" }, { name = "bank" } } end,
    GetItems = function() return ITEMS end,
    GetWeaponFromHash = function(name) return name ~= "WEAPON_NOTHING" and { name = name } or nil end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = { title, message } end,
    GetPlayerFromId = function(id) return world.players[id] end,
    GetPlayerIdFromIdentifier = function(identifier)
        for id, p in pairs(world.players) do
            if p.identifier == identifier then
                return id
            end
        end
    end,
    RegisterUsableItem = function(name, fn) world.usable[name] = fn end,
}

exports = setmetatable({
    raven_core = {
        flag = function() world.banned = true end,
        report = function(_, id, reason, detail)
            --@ An older core has only flag
            if world.oldCore then
                error("No such export report in resource raven_core")
            end
            world.flags = world.flags or {}
            table.insert(world.flags, { id, reason, detail })
            return true
        end,
        getSharedObject = function() return ESX end,
        meetsRequirement = function(_, id, require) return world.vip[id] == require.vip end,
        isReady = function() return true end,
        isItemGuarded = function(_, id) return world.guarded[id] == true end,
        generatePlate = function() return "ABC 123" end,
    },
    raven_garage = {
        newPlate = function(_, letters) return (letters or "RVN") .. " 100" end,
        addVehicle = function(_, owner, plate, props, vtype, garage, options)
            if world.garageFull then
                return false
            end
            world.vehicles[#world.vehicles + 1] = { owner, plate, options.modelName, vtype, garage }
            return true
        end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

Console = {}
for _, kind in ipairs({ "error", "warning", "cheat", "save" }) do
    Console[kind] = function(part, text, ...)
        world.console[#world.console + 1] = kind .. " " .. part .. " " .. text:format(...)
    end
end
function Console.time(ms) return ms end
function Console.loaded(count, what) world.loaded[what] = count end

local function run(manifest, block)
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        if path == "server/waiting.lua" and world.database then
            world.database()
        end
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" and not path:find("*", 1, true) and path ~= "config/config.lists.lua" and path ~= "config/config.machines.lua" then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_gameshop/" .. path)
        end
    end
end

local function step()
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            local ok, err = coroutine.resume(thread)
            if not ok then
                error(err)
            end
        end
    end
end

local function load(sets, machine, before, lists)
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, threads = {}, console = {}, loaded = {}, rows = {}, saves = {}, commands = {}, dead = {},
        guarded = {}, vip = {}, started = { raven_garage = true }, texts = {}, waiting = {}, vehicles = {}, usable = {},
        players = { [1] = player(1, "char:one"), [2] = player(2, "char:two") },
        coords = { [1] = vector3(table.unpack(SPOT)), [2] = vector3(table.unpack(SPOT)) },
    }
    if before then
        before()
    end
    Config, GameshopBook, GameshopRules, RavenPlaces, RavenStorageRules = nil, nil, nil, nil, nil
    local manifest = __read("raven_gameshop/fxmanifest.lua")
    --@ The sets have to be there before the book reads them
    local add = function()
        if lists then
            lists()
        end
        for _, set in ipairs(sets) do
            AddSet(set)
        end
        if machine then
            machine.name, machine.points = "gacha", machine.points or { { coords = vector3(table.unpack(SPOT)), radius = 1.5 } }
            AddMachine(machine)
        end
    end
    run(manifest, "shared_scripts")
    Config.Packages, Config.Promotions, Config.Store.sections, Config.Store.featured, Config.History.enable = {}, {}, {}, {}, false
    add()
    run(manifest, "server_scripts")
    world.roll = 0.5
    math.random = function(most) return most or world.roll end
    step()
end

--@ Runs what a net event does until it ends
local function fire(id, name, ...)
    world.time = world.time + 2000
    source = id
    local args = table.pack(...)
    local thread = coroutine.create(function()
        world.handlers["raven_gameshop:" .. name](table.unpack(args, 1, args.n))
    end)
    for _ = 1, 20 do
        local ok, err = coroutine.resume(thread)
        if not ok then
            error(err)
        end
        if coroutine.status(thread) == "dead" then
            return
        end
    end
    error(name .. " never ended")
end

local function use(id, item)
    world.time = world.time + 2000
    world.usable[item](id)
end

local function sent(name, id)
    local out = {}
    for _, row in ipairs(world.sent) do
        if row[1] == "raven_gameshop:" .. name and (not id or row[2] == id) then
            out[#out + 1] = row
        end
    end
    return out
end

local function told(id)
    local out = {}
    for _, row in ipairs(sent("notify", id or 1)) do
        out[#out + 1] = (RavenNotice.new(Config.Locale).read(table.unpack(row, 3)))
    end
    return out
end

local function open(id, item, count, picks)
    if item then
        use(id, item)
    end
    fire(id, "open", count or 1, picks or {})
end

local function box(more)
    local set = { name = "box", kind = "all", prizes = { { item = "bread", count = 3 }, { account = "money", count = 100 } } }
    for key, value in pairs(more or {}) do
        set[key] = value
    end
    return set
end

test("a_box_is_paid_when_it_opens_and_given_when_the_picture_is_over", function()
    load({ box() })
    local me = world.players[1]
    me.items.box = 2
    eq(world.loaded, { sets = 1, machines = 0, packages = 0 })
    use(1, "box")
    eq(sent("show", 1)[1], { "raven_gameshop:show", 1, 1, 0, 0, { left = {}, limits = {} } })
    fire(1, "open", 2, {})
    eq({ me.items.box, me.items.bread, #sent("drawn", 1) }, { 0, nil, 1 })
    fire(1, "seen")
    eq({ me.items.bread, me.money.money, sent("given", 1)[1][3] }, { 6, 200, 0 })
    fire(1, "seen")
    eq({ me.items.bread, world.logs[1] }, { 6, { "Opened", "Player1 [1] opened box x2: got bread x6, money x200, paid box x2\nSet: box (box), all, look panel\nWhere: from the bag\nPaid: box x2, 0 left\n"
        .. "Got: item bread x3 (Common)\naccount money x100 (Common)\nitem bread x3 (Common)\naccount money x100 (Common)" } })
end)

test("a_prize_comes_when_nobody_says_the_picture_is_over", function()
    load({ box() })
    local me = world.players[1]
    me.items.box = 1
    open(1, "box")
    step()
    eq(me.items.bread, nil)
    step()
    eq(me.items.bread, 3)
end)

test("only_what_was_shown_can_be_opened", function()
    load({ box() })
    world.players[1].items.box = 5
    fire(1, "open", 1, {})
    use(1, "box")
    for _, count in ipairs({ 0, -1, 1.5, 11, "1", 1e300 }) do
        fire(1, "open", count, {})
    end
    fire(1, "leave")
    fire(1, "open", 1, {})
    eq({ world.players[1].items.box, #sent("drawn") }, { 5, 0 })
end)

test("prizes_can_go_past_the_weight_and_the_limit", function()
    load({ box({ prizes = { { item = "ring", count = 5 }, { item = "bread", count = 40 } } }) })
    local me = world.players[1]
    me.items.box = 1
    open(1, "box")
    fire(1, "seen")
    eq({ me.items.ring, me.items.bread, sent("given", 1)[1][3] }, { 5, 40, 0 })
end)

test("with_check_a_draw_needs_room_for_everything_that_could_come", function()
    load({ box({ kind = "random", full = "check", prizes = { { item = "gem", weight = 99 }, { list = "rings", weight = 1 } } }) }, nil, nil, function()
        AddList({ name = "rings", prizes = { { item = "ring", count = { 1, 2 } } } })
    end)
    local me = world.players[1]
    me.items.box, me.items.ring = 2, 1
    open(1, "box")
    eq({ me.items.box, told()[1] }, { 2, "You have no room for ring" })
    me.items.ring = 0
    open(1, nil, 2)
    open(1, nil, 1)
    eq({ me.items.box, told()[2] }, { 1, "You have no room for ring" })
end)

test("a_box_with_known_things_needs_room_first", function()
    load({ box({ full = "check", prizes = { { item = "ring", count = 2 } } }) })
    local me = world.players[1]
    me.items.box, me.items.ring = 1, 1
    open(1, "box")
    eq({ me.items.box, me.items.ring, told()[1] }, { 1, 1, "You have no room for ring" })
end)

test("a_draw_without_room_waits_and_blocks_the_next_one", function()
    load({ box({ kind = "random", full = "wait", prizes = { { item = "ring", count = 3 } } }) })
    local me = world.players[1]
    me.items.box = 2
    open(1, "box")
    fire(1, "seen")
    eq({ me.items.ring, sent("given", 1)[1][3], world.texts[1][1].count }, { 2, 1, 1 })
    fire(1, "open", 1, {})
    eq({ me.items.box, told()[1] }, { 1, "Take what waits for you first" })
    fire(1, "take")
    eq({ me.items.ring, sent("taken", 1)[1][3] }, { 2, 1 })
    me.items.ring = 0
    fire(1, "take")
    eq({ me.items.ring, sent("taken", 1)[2][3], world.waiting["char:one"] }, { 1, 0, nil })
end)

test("a_player_who_leaves_gets_the_prize_before_the_core_saves", function()
    load({ box() })
    local me = world.players[1]
    me.items.box = 1
    open(1, "box")
    world.handlers[Config.EventRoute.playerDropped](1)
    eq(me.items.bread, 3)
    step()
    step()
    eq(me.items.bread, 3)
end)

test("a_player_who_is_already_gone_gets_it_the_next_time", function()
    load({ box() })
    world.players[1].items.box = 1
    open(1, "box")
    world.players[1] = nil
    source = 1
    world.handlers.playerDropped()
    eq({ #world.texts[1], world.texts[1][1].name }, { 2, "bread" })
end)

test("a_stop_of_the_resource_loses_nothing", function()
    load({ box({ prizes = { { item = "bread" }, { vehicle = "sultan" } } }) })
    world.players[1].items.box = 1
    open(1, "box")
    world.handlers.onResourceStop("raven_gameshop")
    eq({ world.players[1].items.bread, #world.vehicles, world.texts[1][1].name }, { 1, 0, "sultan" })
end)

test("the_only_one_on_the_server_comes_once", function()
    load({ box({ kind = "random", prizes = { { item = "crown", stock = 1 } } }) })
    world.players[1].items.box, world.players[2].items.box = 5, 5
    open(1, "box", 5)
    eq({ world.players[1].items.box, #sent("drawn", 1)[1][4] }, { 4, 4 })
    open(2, "box")
    eq({ world.players[2].items.box, told(2)[1] }, { 5, "There is nothing left in here" })
    step()
    eq({ world.saves["stock:box:item:crown"], world.api.getStock("box") }, { 1, { { name = "crown", key = "item:crown", stock = 1, left = 0 } } })
end)

test("the_server_keeps_its_stock_after_a_restart", function()
    load({ box({ kind = "random", prizes = { { item = "crown", stock = 2 } } }) }, nil, function()
        world.rows["#server"] = { { name = "stock:box:item:crown", points = 2, since = 1 } }
    end)
    world.players[1].items.box = 1
    use(1, "box")
    eq(sent("show", 1)[1][6].left, { 0 })
    fire(1, "open", 1, {})
    eq(world.players[1].items.box, 1)
end)

test("a_price_that_can_not_be_taken_counts_nothing", function()
    load({ box({ kind = "random", cost = { account = "money", count = 10 }, item = "box", guarantee = { after = 5, prizes = "crown" }, limit = { count = 3, hours = 1, per = "server" },
        prizes = { { item = "crown", stock = 1, weight = 0 }, { item = "bread" } } }) })
    local me = world.players[1]
    me.money.money, me.keep = 100, "money"
    world.onPay = function()
        world.onPay = nil
        --@ Somebody else opens one while this waits
        world.players[2].money.money = 10
        open(2, "box")
    end
    open(1, "box")
    use(1, "box")
    local numbers = sent("show", 1)[2][6]
    eq({ #sent("drawn", 1), #sent("drawn", 2), numbers.points, numbers.limits[1][1], numbers.left }, { 0, 1, 0, 1, { 1 } })
end)

test("a_guarantee_comes_on_time_and_starts_over", function()
    load({ box({ kind = "random", guarantee = { after = 3, prizes = "crown" }, prizes = { { item = "crown", weight = 0 }, { item = "gem" } } }) })
    local me = world.players[1]
    me.items.box = 7
    open(1, "box", 7)
    fire(1, "leave")
    eq({ me.items.crown, me.items.gem }, { 2, 5 })
    use(1, "box")
    eq(sent("show", 1)[2][6].points, 1)
    eq(world.api.reset("box", 1), 1)
end)

test("the_player_locks_the_guaranteed_prize", function()
    load({ box({ kind = "random", guarantee = { after = 1, prizes = { "crown", "ring" }, choose = true }, prizes = { { item = "crown", weight = 0 }, { item = "ring", weight = 0 }, { item = "gem" } } }) })
    world.players[1].items.box = 2
    use(1, "box")
    fire(1, "lock", 3)
    fire(1, "lock", 2)
    open(1)
    fire(1, "leave")
    use(1, "box")
    eq({ world.players[1].items.ring, sent("show", 1)[2][6].lock }, { 1, 2 })
end)

test("a_limit_ends_and_says_when", function()
    load({ box({ limit = { count = 2, hours = 1 } }) })
    world.players[1].items.box = 9
    open(1, "box", 3)
    eq(told()[1], "You can open only 2 more right now")
    open(1, nil, 2)
    open(1, nil, 1)
    eq({ world.players[1].items.box, told()[2] }, { 7, "You can open this again in 60 minutes" })
end)

test("the_player_takes_what_they_chose", function()
    load({ { name = "crate", item = "box", kind = "pick", pick = 2, prizes = { { item = "gem" }, { item = "bread" }, { weapon = "WEAPON_BAT" } } } })
    local me = world.players[1]
    me.items.box, me.weapons.WEAPON_BAT = 3, {}
    use(1, "box")
    for _, picks in ipairs({ { 1 }, { 1, 1 }, { 1, 9 }, { 1, 2, 3 }, "x", { 1.5, 2 } }) do
        fire(1, "open", 1, picks)
    end
    eq({ me.items.box, #sent("drawn") }, { 3, 0 })
    fire(1, "open", 1, { 1, 3 })
    eq({ me.items.box, told()[#told()] }, { 3, "There is nothing left in here" })
    fire(1, "open", 1, { 2, 1 })
    fire(1, "seen")
    eq({ me.items.box, me.items.gem, me.items.bread }, { 2, 1, 1 })
end)

test("a_vehicle_goes_to_the_garage_or_waits", function()
    load({ box({ kind = "random", prizes = { { vehicle = "sultan", garage = "north", plate = "WIN" } } }) })
    world.players[1].items.box = 2
    open(1, "box")
    fire(1, "seen")
    eq(world.vehicles, { { "char:one", "WIN 100", "sultan", "car", "north" } })
    world.garageFull = true
    open(1)
    fire(1, "seen")
    eq({ #world.vehicles, sent("given", 1)[2][3] }, { 1, 1 })
    world.garageFull = false
    fire(1, "take")
    eq(#world.vehicles, 2)
end)

local GACHA <const> = { name = "ball", kind = "random", item = false, cost = { account = "money", count = 10 }, prizes = { { item = "gem" } } }

test("a_machine_is_used_where_it_stands", function()
    load({ GACHA }, { sets = "ball" })
    local me = world.players[1]
    me.money.money = 100
    fire(1, "look", 1, 1, 1)
    fire(1, "open", 1, {})
    fire(1, "seen")
    eq({ me.money.money, me.items.gem }, { 90, 1 })
    world.coords[1] = vector3(200.0, 10.0, 30.0)
    fire(1, "open", 1, {})
    eq({ me.money.money, told()[1], world.console[1]:sub(1, 45) }, { 90, "You are too far away", "cheat open Player1 [1] used the machine gacha" })
    world.started.raven_core = true
    fire(1, "open", 1, {})
    eq({ #world.console, world.flags[1][2], world.flags[1][3]:sub(1, 27) }, { 1, "gameshop", "used the machine gacha from" })
    world.oldCore = true
    fire(1, "open", 1, {})
    eq({ #world.console, world.banned }, { 2 })
    for _, row in ipairs({ { 9, 1, 1 }, { 1, 9, 1 }, { 1, 1, 9 }, { "1", 1, 1 }, {} }) do
        fire(1, "look", row[1], row[2], row[3])
    end
    eq(#sent("show", 1), 1)
end)

test("one_at_a_time_and_the_next_one_waits_in_line", function()
    load({ GACHA }, { sets = "ball", people = 1, queue = { open = true } })
    fire(1, "look", 1, 1, 1)
    fire(2, "look", 1, 1, 1)
    eq({ #sent("show", 2), told(2)[1], world.api.getQueue("gacha") }, { 0, "This is in use, you are number 1 in line. Stay close", { users = { 1 }, line = { 2 } } })
    fire(1, "leave")
    eq({ sent("turn", 2)[1], world.api.getQueue("gacha").users }, { { "raven_gameshop:turn", 2, 1, 1 }, { 2 } })
    fire(1, "look", 1, 1, 1)
    eq(told(1)[1], "This is in use, you are number 1 in line. Stay close")
end)

test("a_machine_without_a_line_only_says_that_it_is_in_use", function()
    load({ GACHA }, { sets = "ball", people = 1, queue = false })
    fire(1, "look", 1, 1, 1)
    fire(2, "look", 1, 1, 1)
    eq({ told(2)[1], world.api.getQueue("gacha").line }, { "Somebody is using this, try again in a moment", {} })
end)

test("the_time_at_a_machine_is_over_while_others_wait", function()
    load({ GACHA }, { sets = "ball", people = 1, time = { seconds = 30, waiting = true } })
    fire(1, "look", 1, 1, 1)
    world.time = world.time + 60000
    fire(2, "look", 1, 1, 1)
    step()
    eq(#sent("late", 1), 0)
    world.time = world.time + 30000
    step()
    eq({ sent("late", 1)[1], #sent("turn", 2) }, { { "raven_gameshop:late", 1, true }, 1 })
end)

test("players_close_by_see_the_machine_work", function()
    load({ GACHA }, { sets = "ball", effects = { start = "coin", won = "shine" } })
    world.players[1].money.money = 100
    fire(1, "look", 1, 1, 1)
    fire(1, "open", 1, {})
    fire(1, "seen")
    eq({ sent("nearby", 2)[1], sent("nearby", 2)[2][6] }, { { "raven_gameshop:nearby", 2, 1, 1, 1, 0 }, 1 })
end)

test("everybody_hears_about_a_big_one", function()
    load({ box({ kind = "random", announce = "legendary", prizes = { { item = "crown", rarity = "legendary" } } }) })
    world.players[1].items.box = 1
    open(1, "box")
    eq(#sent("announce"), 0)
    fire(1, "seen")
    eq({ sent("announce")[1], world.logs[1][1] }, { { "raven_gameshop:announce", -1, "Player1", 1, 1, 1 }, "Big prize" })
end)

test("the_dead_and_the_guarded_open_nothing", function()
    load({ box() })
    world.players[1].items.box = 1
    world.dead[1] = true
    use(1, "box")
    world.dead[1], world.guarded[1] = nil, true
    use(1, "box")
    eq({ #sent("show"), told() }, { 0, { "You can not open this right now", "You can not open this right now" } })
end)

test("without_the_database_nothing_is_taken", function()
    load({ box() })
    world.players[1].items.box, world.dbDown = 1, true
    use(1, "box")
    fire(1, "open", 1, {})
    eq({ world.players[1].items.box, #sent("show"), told()[1] }, { 1, 0, "That did not work, try again in a moment" })
end)

test("a_set_with_something_unknown_is_off", function()
    load({ box({ prizes = { { item = "bread" }, { item = "unicorn" }, { weapon = "WEAPON_NOTHING" } } }) })
    use(1, "box")
    eq({ #sent("show"), world.console[1] }, { 0, "warning config set box is off, the server does not know WEAPON_NOTHING, unicorn" })
end)

test("a_script_opens_a_set_for_free_so_many_times", function()
    load({ box({ limit = { count = 1, hours = 1 } }) })
    eq(world.api.open(1, "box", { free = 2 }), true)
    fire(1, "open", 3, {})
    fire(1, "open", 1, {})
    fire(1, "open", 1, {})
    fire(1, "open", 1, {})
    fire(1, "leave")
    eq({ world.players[1].items.bread, #sent("drawn", 1), world.api.open(1, "nothing") }, { 6, 2, false })
end)

test("a_script_gives_a_set_while_the_player_opens_one", function()
    load({ box(), box({ name = "gift", item = false, free = true, prizes = { { item = "gem" } } }) })
    local me = world.players[1]
    me.items.box = 1
    open(1, "box")
    eq(world.api.give(1, "gift", 2), { { kind = "item", name = "gem", count = 2 } })
    eq({ me.items.gem, me.items.bread, #sent("drawn", 1) }, { 2, 3, 1 })
    world.api.give(1, "gift", 1, { show = true })
    eq({ me.items.gem, #sent("drawn", 1) }, { 2, 2 })
    fire(1, "seen")
    eq({ me.items.gem, world.api.give(1, "gift", 0), world.api.give(9, "gift") }, { 3, nil })
end)

test("another_script_adds_a_set_and_takes_it_away_when_it_stops", function()
    load({ box() })
    eq({ world.api.addSet(box({ name = "coin", prizes = { { item = "gem" } } })), world.api.addSet(box()) }, { true, false })
    world.players[1].items.coin = 1
    open(1, "coin")
    fire(1, "leave")
    eq({ world.players[1].items.gem, #sent("add") }, { 1, 1 })
    fire(2, "ready")
    eq({ #sent("sets", 2)[1][3], world.api.setEnabled("coin", false) }, { 1, true })
    use(1, "coin")
    eq(told()[1], "This is not available right now")
    world.handlers.onResourceStop("my_script")
    eq({ sent("gone")[1], #world.api.getSets() }, { { "raven_gameshop:gone", -1, "coin" }, 1 })
end)

test("a_set_of_another_script_with_something_unknown_is_off", function()
    load({ box() })
    eq(world.api.addSet(box({ name = "coin", item = "coin", prizes = { { item = "ghost" } } })), true)
    local sets = world.api.getSets()
    eq({ sets[1].enabled, sets[2].enabled }, { true, false })
end)

test("a_hook_stops_an_opening_and_says_why", function()
    load({ box() })
    world.players[1].items.box = 1
    use(1, "box")
    Config.Hooks.WillOpen = function(_, opening)
        eq({ opening.set, opening.count }, { "box", 1 })
        return false, "Come back tomorrow"
    end
    fire(1, "open", 1, {})
    eq({ world.players[1].items.box, told()[1] }, { 1, "Come back tomorrow" })
end)

test("the_command_shows_and_resets_the_stock", function()
    load({ box({ kind = "random", prizes = { { item = "crown", stock = 1 } } }) })
    world.players[1].items.box = 1
    open(1, "box")
    world.commands.shopreset(2, { "box" })
    eq(sent("x"), {})
    eq(world.sent[#world.sent][3].args[2], "item:crown: 0 of 1 left")
    world.commands.shopreset(2, { "box", "all" })
    eq({ world.sent[#world.sent][3].args[2], world.api.getStock("box")[1].left }, { "1 counters of box started over", 1 })
end)

--@ A garage that takes a while, and a source that is only there until the handler waits, like on a real server
local function slow(name, id, ...)
    local real = exports.raven_garage.addVehicle
    exports.raven_garage.addVehicle = function(...)
        coroutine.yield(0)
        return real(...)
    end
    world.time = world.time + 2000
    local args = table.pack(...)
    local thread = coroutine.create(function()
        world.handlers[name](table.unpack(args, 1, args.n))
    end)
    source = id
    assert(coroutine.resume(thread))
    source = nil
    return function()
        while coroutine.status(thread) ~= "dead" do
            assert(coroutine.resume(thread))
        end
        exports.raven_garage.addVehicle = real
    end
end

local CAR <const> = { name = "ball", kind = "random", item = false, cost = { account = "money", count = 10 }, prizes = { { vehicle = "sultan" } } }

test("the_next_one_does_not_wait_for_the_vehicle_of_the_last", function()
    load({ CAR }, { sets = "ball", people = 1 })
    world.players[1].money.money = 100
    fire(1, "look", 1, 1, 1)
    fire(1, "open", 1, {})
    local finish = slow("raven_gameshop:leave", 1)
    fire(2, "look", 1, 1, 1)
    eq(world.api.getQueue("gacha"), { users = { 2 }, line = {} })
    finish()
    eq({ #world.vehicles, world.api.getQueue("gacha").users }, { 1, { 2 } })
end)

test("what_waited_stays_when_a_vehicle_is_refused_after_the_player_left", function()
    load({ box({ prizes = { { vehicle = "sultan" } } }) }, nil, function()
        world.texts[1] = { { kind = "item", name = "crown", count = 1 } }
        world.waiting["char:one"] = "1"
    end)
    world.garageFull = true
    local gift = coroutine.create(function() world.api.give(1, "box", 1) end)
    local real = exports.raven_garage.addVehicle
    exports.raven_garage.addVehicle = function(...)
        coroutine.yield(0)
        return real(...)
    end
    assert(coroutine.resume(gift))
    world.handlers[Config.EventRoute.playerDropped](1)
    world.players[1] = nil
    while coroutine.status(gift) ~= "dead" do
        assert(coroutine.resume(gift))
    end
    exports.raven_garage.addVehicle = real
    local list = world.texts[tonumber(world.waiting["char:one"])]
    eq({ #list, list[1].name, list[2].name }, { 2, "crown", "sultan" })
end)

test("a_stop_while_a_vehicle_is_given_keeps_the_others", function()
    load({ box({ prizes = { { vehicle = "sultan" }, { vehicle = "adder" } } }) })
    world.players[1].items.box = 1
    open(1, "box")
    slow("raven_gameshop:seen", 1)
    world.handlers.onResourceStop("raven_gameshop")
    eq({ #world.texts[1], world.texts[1][1].name }, { 1, "adder" })
    eq(world.console[#world.console]:find("sultan", 1, true) ~= nil, true)
end)

test("a_place_is_free_again_when_the_database_did_not_answer", function()
    load({ CAR }, { sets = "ball", people = 1 })
    world.dbDown = true
    fire(1, "look", 1, 1, 1)
    world.dbDown = false
    eq({ told(1)[1], world.api.getQueue("gacha").users }, { "That did not work, try again in a moment", {} })
end)

test("what_could_not_be_taken_still_waits", function()
    load({ box({ kind = "random", full = "wait", prizes = { { item = "ring", count = 3 } } }) })
    local me = world.players[1]
    me.items.box = 1
    open(1, "box")
    fire(1, "seen")
    me.items.ring, world.dbDown = 0, true
    fire(1, "take")
    eq({ sent("taken", 1)[1][3] > 0, me.items.ring }, { true, 0 })
end)

test("a_set_that_is_off_is_not_given_either", function()
    load({ box() })
    world.api.setEnabled("box", false)
    eq(world.api.give(1, "box", 1), nil)
end)

local function shop(more)
    local set = { name = "shop", item = "box", cost = {}, kind = "pick", prizes = {
        { item = "gem", count = 2, cost = { points = 30 } }, { item = "bread", cost = { points = 10 }, limit = { count = 1, ever = true } }, { item = "ring", cost = { points = 5 }, once = 0 },
    } }
    for key, value in pairs(more or {}) do
        set[key] = value
    end
    return set
end

test("a_second_one_is_points_and_the_points_buy_something", function()
    load({ box({ kind = "random", prizes = { { item = "ring", once = 40 } } }), shop({ item = "coin" }) })
    local me = world.players[1]
    me.items.box = 2
    open(1, "box")
    fire(1, "seen")
    eq({ me.items.ring, world.api.getPoints(1) }, { 1, 0 })
    me.items.ring = nil
    open(1, "box")
    eq(world.api.getPoints(1), 0)
    fire(1, "seen")
    eq({ me.items.ring, world.api.getPoints(1), sent("given", 1)[2][4] }, { nil, 40, { points = 40 } })
    use(1, "coin")
    eq(sent("show", 1)[3][6].customs, { points = 40 })
    fire(1, "open", 1, { 1 })
    fire(1, "seen")
    eq({ me.items.gem, world.api.getPoints(1) }, { 2, 10 })
    fire(1, "open", 1, { 1 })
    eq({ me.items.gem, world.api.getPoints(1), #told() }, { 2, 10, 1 })
end)

test("what_is_sold_once_is_sold_once", function()
    load({ shop() })
    local me = world.players[1]
    eq({ world.api.addPoints(1, 100), world.api.addPoints(1, -5), world.api.takePoints(1, 500), world.api.getPoints(1) }, { true, false, false, 100 })
    for _, place in ipairs({ 2, 3 }) do
        use(1, "box")
        fire(1, "open", 5, { place })
        fire(1, "seen")
        fire(1, "open", 1, { place })
        fire(1, "seen")
    end
    eq({ me.items.bread, me.items.ring, world.api.getPoints(1) }, { 1, 1, 85 })
end)

test("a_price_nobody_paid_uses_up_nothing", function()
    load({ shop() })
    world.api.addPoints(1, 10)
    Config.CustomActions.points.take = function() return false end
    open(1, "box", 1, { 2 })
    eq({ world.players[1].items.bread, #told() }, { nil, 1 })
    use(1, "box")
    eq(sent("show", 1)[2][6].uses, { 1 })
end)

test("the_offer_a_player_looks_at_has_to_be_the_one_of_now", function()
    load({ shop({ rotate = { show = 2, hours = 1 } }) })
    world.api.addPoints(1, 500)
    use(1, "box")
    local numbers = sent("show", 1)[1][6]
    local shut = numbers.closed[1]
    local good = shut == 1 and 2 or 1
    eq({ #numbers.closed, math.type(numbers.over) }, { 1, "integer" })
    fire(1, "open", 1, { good }, numbers.term - 3600)
    eq({ told()[1], #sent("show", 1) }, { "This is not offered any more, look at what is there now", 2 })
    fire(1, "open", 1, { shut }, numbers.term)
    eq({ #sent("drawn", 1), world.api.getPoints(1) }, { 0, 500 })
    fire(1, "open", 1, { good }, numbers.term)
    eq(#sent("drawn", 1), 1)
end)

test("a_stop_while_waiting_things_are_saved_keeps_them_once", function()
    load({ box({ full = "wait", prizes = { { item = "ring", count = 5 } } }) })
    world.players[1].items.box = 1
    open(1, "box")
    world.stuck = true
    source = 1
    local thread = coroutine.create(world.handlers["raven_gameshop:seen"])
    assert(coroutine.resume(thread))
    world.stuck = nil
    world.handlers.onResourceStop("raven_gameshop")
    local list = world.texts[tonumber(world.waiting["char:one"])]
    eq({ #list, list[1].name, list[1].count + world.players[1].items.ring }, { 1, "ring", 5 })
end)

test("a_second_way_to_pay_is_only_taken_when_it_is_there", function()
    load({ box({ item = "box", ways = { { item = "box" }, { donate = 40 } } }), box({ name = "plain", item = "coin", cost = { item = "coin" } }) })
    local me = world.players[1]
    world.api.addPoints(1, 100, "donate")
    me.items.box = 1
    use(1, "box")
    me.items.box = 0
    eq(sent("show", 1)[1][6].customs, { donate = 100 })
    fire(1, "open", 1, {}, nil, 2)
    fire(1, "seen")
    eq({ me.items.bread, world.api.getPoints(1, "donate"), world.api.getPoints(1) }, { 3, 60, 0 })
    local text = world.logs[#world.logs][2]
    eq({ text:find("Paid: donate x40, 60 left", 1, true) ~= nil, text:find("item bread x3 (Common)", 1, true) ~= nil }, { true, true })
    fire(1, "open", 1, {})
    eq({ #sent("drawn", 1), told()[1] }, { 1, "You need 1 more box" })
    me.items.coin = 1
    use(1, "coin")
    for _, way in ipairs({ 2, 3, 0, 1.5, "2" }) do
        fire(1, "open", 1, {}, nil, way)
    end
    eq({ #sent("drawn", 1), world.api.getPoints(1, "donate") }, { 1, 60 })
end)

test("a_crate_opens_only_at_its_machine", function()
    load({ box({ atMachine = true }) }, { label = "Stand", sets = "box" })
    world.players[1].items.box = 1
    use(1, "box")
    eq({ #sent("show", 1), told()[1] }, { 0, "You can only open this here: Stand" })
    fire(1, "look", 1, 1, 1)
    eq(#sent("show", 1), 1)
end)

test("a_refused_price_puts_back_every_part_of_it", function()
    load({ shop({ prizes = { { item = "ring", cost = { { points = 5 }, { item = "coin" } }, once = 0, limit = { count = 1, ever = true } }, { item = "gem", cost = { points = 1 } } } }) })
    local me = world.players[1]
    world.api.addPoints(1, 10)
    me.items.coin, me.keep = 1, "coin"
    open(1, "box", 1, { 1 })
    eq({ #sent("drawn", 1), world.api.getPoints(1), me.items.coin }, { 0, 10, 1 })
    me.keep = nil
    open(1, nil, 1, { 1 })
    fire(1, "seen")
    eq({ world.api.getPoints(1), me.items.coin, me.items.ring }, { 5, 0, 1 })
end)

test("the_window_hears_about_points_that_come_while_it_is_open", function()
    load({ shop() })
    world.api.addPoints(1, 3)
    eq(#sent("counted"), 0)
    use(1, "box")
    world.api.addPoints(1, 4)
    world.api.addPoints(2, 4)
    eq({ #sent("counted"), sent("counted", 1)[1][3] }, { 1, { points = 7 } })
end)

test("the_new_offer_is_shown_before_the_reason", function()
    load({ shop({ rotate = { show = 2, hours = 1 } }) })
    world.api.addPoints(1, 500)
    use(1, "box")
    fire(1, "open", 1, { 1 }, 5)
    local last = #world.sent
    eq({ world.sent[last][1], sent("show", 1)[2] ~= nil }, { "raven_gameshop:notify", true })
end)

test("what_is_won_once_is_only_started_over_when_asked_for", function()
    load({ box({ prizes = { { item = "ring", once = 5 } } }), box({ name = "other", item = "coin", prizes = { { item = "ring", once = 5 } } }) })
    local me = world.players[1]
    me.items.box = 5
    open(1, "box")
    fire(1, "seen")
    me.items.ring = 0
    world.api.reset("box")
    open(1, "box")
    fire(1, "seen")
    eq({ me.items.ring, world.api.getPoints(1) }, { 0, 5 })
    world.api.reset("box", nil, true)
    open(1, "box")
    fire(1, "seen")
    eq({ me.items.ring, world.api.getPoints(1) }, { 1, 5 })
end)

test("a_machine_with_a_price_nobody_can_pay_is_off", function()
    load({ box() }, { sets = { "box" }, cost = { item = "ghost" } })
    fire(1, "look", 1, 1, 1)
    eq({ #sent("show", 1), #told() }, { 0, 1 })
end)

test("points_do_not_go_to_somebody_who_does_not_exist", function()
    load({ box() })
    eq({ world.api.addPoints("Jhon Smith", 50, "donate"), world.api.addPoints("char:far", 50, "donate") }, { false, true })
end)

test("points_go_to_somebody_who_is_not_here_as_well", function()
    load({ box() })
    local api = world.api
    eq({ api.addPoints("char:far", 50, "donate"), api.getPoints("char:far", "donate"), api.getPoints("char:far") }, { true, 50, 0 })
    eq({ api.addPoints("77", 50, "donate"), api.addPoints(77, 50, "donate"), api.addPoints("2", 5, "donate"), api.getPoints("char:two", "donate") }, { false, false, true, 5 })
    eq({ api.addPoints(1, 50, "gold"), api.addPoints(1, 0), api.addPoints(1, 1.5), api.getPoints(1, "gold") }, { false, false, false, nil })
    local said = {}
    local before = print
    print = function(text) said[#said + 1] = text end
    world.commands.shoppoints(0, { "char:far", "donate", "-20" })
    world.commands.shoppoints(0, { "char:far", "donate", "-999" })
    world.commands.shoppoints(0, {})
    print = before
    eq({ said[1], said[2]:find("nothing changed") ~= nil, said[3]:sub(1, 11) }, { "char:far has 30 donate", true, "/shoppoints" })
end)

--@ The orders as the database keeps them. A number of a transfer can be there once
local function till()
    local rows, points = {}, {}
    world.orders, world.points = rows, points
    local function copy(row)
        local out = {}
        for key, value in pairs(row or {}) do
            out[key] = value
        end
        return row and out or nil
    end
    local function find(test, most)
        local out = {}
        for i = #rows, 1, -1 do
            if test(rows[i]) and #out < most then
                out[#out + 1] = copy(rows[i])
            end
        end
        return out
    end
    function Config.DatabaseCreateOrders() end
    function Config.DatabaseFreeOrders() end
    function Config.DatabaseLateOrders() end
    function Config.DatabaseOwedOrders() return find(function(row) return row.status == 3 and row.given == 0 end, 100) end
    function Config.DatabaseAddOrder(order)
        local row = copy(order)
        row.id = #rows + 1
        rows[row.id] = row
        return row.id
    end
    function Config.DatabaseOrder(id)
        if world.readDown then
            error("no database")
        end
        return copy(rows[id])
    end
    function Config.DatabaseOpenOrder(identifier) return find(function(row) return row.identifier == identifier and row.status < 3 end, 1)[1] end
    function Config.DatabaseOrders(identifier, status, most)
        return find(function(row) return (not identifier or row.identifier == identifier) and (not status or row.status == status) end, most)
    end
    function Config.DatabaseOrderOf(ref) return find(function(row) return row.ref == ref end, 1)[1] end
    function Config.DatabaseMoveOrder(id, from, set)
        if world.ordersDown then
            error("no database")
        end
        if rows[id].status ~= from then
            return 0
        end
        for _, row in ipairs(rows) do
            if set.ref and row.id ~= id and row.ref == set.ref then
                error("Duplicate entry")
            end
        end
        for key, value in pairs(set) do
            rows[id][key] = value or nil
        end
        return 1
    end
    function Config.DatabaseGiveOrder(id, identifier, name, count)
        if world.giving then
            world.giving()
        end
        if world.giveDown then
            return false
        end
        if rows[id].given == 0 and rows[id].status == 3 then
            points[identifier .. " " .. name] = (points[identifier .. " " .. name] or 0) + count
        end
        rows[id].given = 1
        if world.answerDown then
            error("connection lost")
        end
        return true
    end
    function Config.DatabaseProofOf(proof, id)
        local other = find(function(row) return row.proof == proof and row.id ~= id end, 1)[1]
        return other and other.id
    end
    function Config.DatabaseByHand(received, since)
        if world.handDown then
            error("no database")
        end
        local other = find(function(row) return row.status == 3 and row.received == received and row.paid >= since and row.byhand == 1 end, 1)[1]
        return other and other.id
    end
    function Config.SlipServices.test(channel, proof)
        world.asked = (world.asked or 0) + 1
        if world.slip then
            return world.slip(channel, proof)
        end
    end
    Config.SlipService, Config.VoucherPhone = "test", "0800000000"
    function Config.RedeemVoucher(hash)
        return world.gift(hash)
    end
end

local QR <const> = { name = "qr", kind = "promptpay", account = "0812345678", names = { "Ann" } }
local GIFT <const> = { name = "gift", kind = "voucher" }

local function slip(more)
    return function()
        local out = { ref = "T1", amount = 10000, time = os.time(), account = "xxx-xxx-5678", names = { "MS. ANN B" }, sender = "Bob" }
        for key, value in pairs(more or {}) do
            out[key] = value
        end
        return out
    end
end

local function shop(more, sets)
    load(sets or { box({ item = false, cost = { points = 1 }, token = true }) }, nil, function()
        world.database = till
    end, function()
        Config.Store = { enable = true, purse = { "donate" }, sections = { { name = "boxes", sets = "box" } } }
        Config.Topup = { enable = true, custom = "donate", rate = 1, own = { least = 20, most = 5000 }, channels = { QR, GIFT }, checks = { count = 4, minutes = 30 }, reviews = 1 }
        Config.Packages = {
            { name = "hundred", price = 100, points = 100, first = 50 }, { name = "boxes", price = 50, gives = { { box = "box", count = 3 }, { item = "bread", count = 2 } }, limit = { count = 1, ever = true } },
        }
        for key, value in pairs(more or {}) do
            Config[key] = value
        end
    end)
    fire(1, "enter")
end

local CODE <const> = "0041000600000101030140220014242082547BPM049885102TH91049C30"

local function points(id, name)
    return (GameshopPurse.get(id or 1, name or "donate"))
end

test("the_shop_sends_only_numbers", function()
    shop()
    local numbers = sent("store", 1)[1][3]
    eq({ numbers.packages, numbers.channels, numbers.order, numbers.sets }, { { 1, 10000, 100, 50, -1, 0, 2, 5000, 0, 0, 1, 0 }, { 1, 2 }, nil, {} })
end)

test("a_package_is_paid_with_a_slip_and_given_once", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    eq({ world.orders[1].amount, world.orders[1].status, sent("order", 1)[1][4] }, { 10000, 1, true })
    world.slip = slip()
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].status, world.orders[1].given, points(), world.points["char:one purse:donate"], world.orders[1].ref }, { 3, 1, 150, 150, "slip:T1" })
    --@ The same money again, in a new order and by somebody else
    fire(1, "buy", 1, nil, 1)
    fire(1, "proof", 1, CODE)
    fire(2, "enter")
    fire(2, "buy", 1, nil, 1)
    fire(2, "proof", 1, CODE)
    eq({ world.orders[2].status, world.orders[3].status, points(), points(2), told(2)[1] }, { 1, 1, 150, 0, "This slip was used already" })
    eq(world.console[#world.console]:find("cheat topup Player2", 1, true), 1)
    world.started.raven_core = true
    local lines = #world.console
    fire(2, "proof", 1, CODE)
    eq({ #world.console, world.flags }, { lines, { { 2, "gameshop", "sent the slip slip:T1, it was used by char:one" } } })
    --@ The first time is over
    world.slip = slip({ ref = "T2" })
    fire(1, "proof", 1, CODE)
    eq(points(), 250)
end)

test("a_slip_that_does_not_fit_leaves_the_order_open", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    for _, row in ipairs({ { { account = "xxx-xxx-9999" }, "This money went to somebody else" }, { { names = { "BOB" } }, "This money went to somebody else" }, { { time = os.time() - 90000 }, "This slip is not from the time of your order" } }) do
        world.slip = slip(row[1])
        fire(1, "proof", 1, CODE)
        local said = told(1)
        eq({ world.orders[1].status, said[#said] }, { 1, row[2] })
    end
    world.slip = function() return nil, "slip_wait" end
    fire(1, "proof", 1, CODE)
    world.asked = 0
    world.slip = slip()
    fire(1, "proof", 1, CODE)
    local said = told(1)
    eq({ world.asked, points(), (said[#said]:find("Too many tries", 1, true)) }, { 0, 0, 1 })
    fire(1, "proof", 1, "nonsense")
    fire(1, "proof", 3, CODE)
    eq(points(), 0)
end)

test("another_amount_brings_what_it_is_worth", function()
    shop()
    fire(1, "buy", 2, nil, 1)
    world.slip = slip({ amount = 3000 })
    fire(1, "proof", 1, CODE)
    eq({ points(), points(1, "box_box"), world.players[1].items.bread }, { 30, 0, nil })
    --@ It was not the whole package, so it can still be bought
    fire(1, "buy", 2, nil, 1)
    world.slip = slip({ ref = "T2", amount = 6000 })
    fire(1, "proof", 1, CODE)
    eq({ points(), points(1, "box_box"), world.players[1].items.bread }, { 40, 3, 2 })
    fire(1, "buy", 2, nil, 1)
    local said = told(1)
    eq({ #world.orders, said[#said] }, { 2, "You bought this as often as you can" })
end)

test("an_amount_of_their_own", function()
    shop()
    for _, satang in ipairs({ 100, 600000, 50.5, "5000" }) do
        fire(1, "buy", 0, satang, 1)
    end
    eq(#world.orders, 0)
    fire(1, "buy", 0, 5050, 1)
    eq({ world.orders[1].amount, world.orders[1].points }, { 5050, 50 })
    fire(1, "buy", 1, nil, 1)
    eq({ #world.orders, told(1)[#told(1)] }, { 1, "Finish or cancel your other order first" })
    fire(1, "cancel")
    fire(1, "buy", 1, nil, 1)
    eq({ world.orders[1].status, #world.orders }, { 6, 2 })
end)

test("a_gift_link_is_taken_once_and_doubt_goes_to_the_staff", function()
    shop()
    fire(1, "buy", 0, 5000, 2)
    world.gift = function() return nil, "gift_bad", "VOUCHER_NOT_FOUND" end
    fire(1, "proof", 3, "https://gift.truemoney.com/campaign/?v=AbC123def456")
    eq({ world.orders[1].status, world.orders[1].ref }, { 1, nil })
    world.gift = function() return 7500 end
    fire(1, "proof", 3, "https://gift.truemoney.com/campaign/?v=AbC123def456")
    eq({ points(), world.orders[1].received, world.orders[1].ref }, { 75, 7500, "gift:AbC123def456" })
    fire(1, "buy", 0, 5000, 2)
    fire(1, "proof", 3, "AbC123def456")
    eq({ points(), world.orders[2].status }, { 75, 1 })
    world.gift = function() error("timeout") end
    fire(1, "proof", 3, "Xyz123def456")
    eq({ world.orders[2].status, points() }, { 4, 75 })
    --@ One is enough for the staff
    fire(1, "buy", 0, 5000, 2)
    eq({ #world.orders, told(1)[#told(1)] }, { 2, "The staff still looks at your other orders" })
    world.commands.shoporders(0, { "2", "ok", "60" })
    world.commands.shoporders(0, { "2", "ok", "60" })
    eq({ world.orders[2].status, points() }, { 3, 135 })
end)

test("the_staff_decides_without_a_slip_service", function()
    shop()
    Config.SlipService = "manual"
    fire(1, "buy", 1, nil, 1)
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].status, world.orders[1].ref, points(), told(1)[1] }, { 4, "slip:014242082547BPM04988", 0, "The staff looks at your order now" })
    world.commands.shoporders(0, { "1", "no" })
    eq({ world.orders[1].status, points() }, { 5, 0 })
    world.commands.shoporders(0, { "1", "ok" })
    eq({ world.orders[1].status, points() }, { 3, 150 })
end)

test("a_web_shop_gives_a_package_once_also_to_who_is_away", function()
    shop()
    world.commands.shoppackage(0, { "char:away", "hundred", "8841" })
    world.commands.shoppackage(0, { "char:away", "hundred", "8841" })
    world.commands.shoppackage(0, { "nobody", "hundred", "8842" })
    eq({ points("char:away"), #world.orders, (world.api.grantPackage("char:away", "ghost")) }, { 150, 1, false })
    world.api.grantPackage("char:away", "boxes", "8844")
    eq({ points("char:away", "box_box"), #world.orders }, { 3, 2 })
    local id = world.api.grantPackage(2, "boxes", "8843")
    eq({ id, points(2, "box_box"), world.players[2].items.bread }, { 3, 3, 2 })
end)

test("what_was_paid_is_handed_over_later_when_the_database_fails", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.slip, world.giveDown = slip(), true
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].status, world.orders[1].given, points() }, { 3, 0, 0 })
    world.giveDown = false
    step()
    step()
    eq({ world.orders[1].given, points() }, { 1, 150 })
    step()
    eq(points(), 150)
end)

test("the_database_fails_before_the_money_counts", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.slip = function()
        world.ordersDown = true
        return slip()()
    end
    fire(1, "proof", 1, CODE)
    eq({ points(), world.orders[1].status }, { 0, 2 })
    world.ordersDown, world.slip = false, slip()
    fire(1, "proof", 1, CODE)
    eq({ points(), world.orders[1].status }, { 150, 3 })
end)

test("less_money_than_ordered_brings_no_gifts", function()
    shop({ Promotions = { { name = "gifts", gives = { { box = "box", count = 5 } } } } })
    fire(1, "buy", 0, 2000, 1)
    world.slip = slip({ amount = 1 })
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].status, points(1, "box_box") }, { 4, 0 })
    world.commands.shoporders(0, { "1", "no" })
    fire(1, "buy", 0, 2000, 1)
    world.slip = slip({ ref = "T2", amount = 1900 })
    fire(1, "proof", 1, CODE)
    eq({ world.orders[2].status, points(), points(1, "box_box") }, { 3, 19, 0 })
    fire(1, "buy", 0, 2000, 1)
    world.slip = slip({ ref = "T3", amount = 2000 })
    fire(1, "proof", 1, CODE)
    eq({ points(), points(1, "box_box") }, { 39, 5 })
end)

test("points_are_only_there_once_the_database_has_them", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    local during
    world.slip, world.giveDown = slip(), true
    world.giving = function() during = points() end
    fire(1, "proof", 1, CODE)
    eq({ during, points(), world.orders[1].given }, { 0, 0, 0 })
    world.giveDown = false
    GameshopTill.give(Config.DatabaseOrder(1))
    --@ A row that was read before
    local old = Config.DatabaseOrder(1)
    old.given = 0
    eq({ GameshopTill.give(old), points(), world.points["char:one purse:donate"] }, { false, 150, 150 })
end)

test("an_amount_nobody_can_read_pays_nothing", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    for _, amount in ipairs({ "1,0", "1,000.00", 0, -5, "x", false }) do
        eq({ world.api.completeOrder(1, amount, "T1") }, { false, "bad amount" })
    end
    eq({ world.orders[1].status, points() }, { 1, 0 })
    eq({ world.api.completeOrder(1, 100, "T1") }, { true })
    eq({ world.orders[1].ref, points() }, { "slip:T1", 150 })
    fire(1, "buy", 1, nil, 1)
    world.slip = slip()
    fire(1, "proof", 1, CODE)
    eq({ world.orders[2].status, points() }, { 1, 150 })
end)

test("money_accepted_without_a_number_does_not_count_again_by_itself", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.api.completeOrder(1, 100)
    eq({ world.orders[1].status, world.orders[1].ref, points() }, { 3, "staff:1", 150 })
    fire(2, "enter")
    fire(2, "buy", 1, nil, 1)
    --@ The clock of the bank is ahead
    world.slip = slip({ time = os.time() + 30 })
    fire(2, "proof", 1, CODE)
    eq({ world.orders[2].status, points(2), (world.orders[2].note:find("order 1 over the same money was accepted by hand", 1, true)) }, { 4, 0, 1 })
end)

test("a_wrong_number_from_a_script_is_no_better_than_none", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.api.completeOrder(1, 100, "SMS-778")
    fire(1, "buy", 1, nil, 1)
    world.slip, world.handDown = slip(), true
    fire(1, "proof", 1, CODE)
    eq({ world.orders[2].status, points() }, { 1, 150 })
    world.handDown = false
    fire(1, "proof", 1, CODE)
    eq({ world.orders[2].status, points() }, { 4, 150 })
    --@ The staff looked at the slip, its number is right
    world.commands.shoporders(0, { "2", "ok" })
    eq({ world.orders[2].status, world.orders[2].byhand, world.orders[2].ref }, { 3, 0, "slip:T1" })
end)

test("an_order_stays_accepted_by_hand_when_the_first_amount_was_too_small", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.api.completeOrder(1, 0.5, "SMS-778")
    eq({ world.orders[1].status, world.orders[1].byhand }, { 4, 1 })
    world.api.completeOrder(1, 100)
    eq({ world.orders[1].status, world.orders[1].byhand, points() }, { 3, 1, 150 })
    fire(1, "buy", 1, nil, 1)
    world.slip = slip()
    fire(1, "proof", 1, CODE)
    eq({ world.orders[2].status, points() }, { 4, 150 })
end)

test("a_hand_over_nobody_heard_back_from_is_finished_later", function()
    shop()
    fire(1, "buy", 2, nil, 1)
    world.slip = slip({ amount = 6000 })
    world.answerDown, world.readDown = true, true
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].given, points(), points(1, "box_box") }, { 1, 0, 0 })
    world.answerDown, world.readDown = false, false
    for _ = 1, 3 do
        step()
    end
    eq({ points(), points(1, "box_box"), world.players[1].items.bread }, { 10, 3, 2 })
end)

test("a_used_slip_without_a_number_is_refused_in_a_shared_account", function()
    shop()
    Config.SlipShared = true
    fire(1, "buy", 1, nil, 1)
    world.slip = function() return nil, "slip_used" end
    fire(1, "proof", 2, "https://example.com/slip.png")
    eq(world.orders[1].status, 1)
    fire(1, "proof", 1, CODE)
    eq(world.orders[1].status, 4)
end)

test("the_staff_sees_a_proof_that_came_before", function()
    shop()
    Config.SlipService = "manual"
    for _ = 1, 2 do
        fire(1, "buy", 1, nil, 1)
        fire(1, "proof", 2, "https://example.com/slip.png")
        world.commands.shoporders(0, { tostring(#world.orders), "no" })
    end
    fire(1, "buy", 1, nil, 1)
    fire(1, "proof", 2, "https://example.com/slip.png")
    eq((world.orders[3].note:find("order 2 came with the same proof", 1, true)), 1)
    world.commands.shoporders(0, { "3", "ok", "100", "T7" })
    eq({ world.orders[3].ref, points() }, { "slip:T7", 150 })
end)

test("orders_that_wait_count_for_the_limit_of_a_package", function()
    shop()
    Config.SlipService, Config.Topup.reviews = "manual", 3
    fire(1, "buy", 2, nil, 1)
    fire(1, "proof", 1, CODE)
    fire(1, "buy", 2, nil, 1)
    eq({ #world.orders, told(1)[#told(1)] }, { 1, "The staff still looks at your other orders" })
    fire(1, "buy", 1, nil, 1)
    eq(#world.orders, 2)
end)

test("two_players_never_share_the_last_package", function()
    shop({ Packages = { { name = "last", price = 100, points = 100, limit = { count = 1, ever = true, per = "server" } } } })
    fire(2, "enter")
    fire(1, "buy", 1, nil, 1)
    fire(2, "buy", 1, nil, 1)
    world.slip = slip()
    fire(1, "proof", 1, CODE)
    world.slip = slip({ ref = "T2" })
    fire(2, "proof", 1, CODE)
    eq({ world.orders[1].status, points(1), world.orders[2].status, points(2) }, { 3, 100, 4, 0 })
end)

test("a_decided_order_leaves_the_page", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    local before = #sent("order", 1)
    world.api.completeOrder(1, 100, "T1")
    local rows = sent("order", 1)
    eq({ #rows, rows[#rows][3] }, { before + 1, nil })
    fire(1, "buy", 1, nil, 1)
    world.commands.shoporders(0, { "2", "no" })
    rows = sent("order", 1)
    eq(rows[#rows][3], nil)
end)

test("the_money_of_a_gift_link_is_kept_when_the_database_fails", function()
    shop()
    fire(1, "buy", 0, 5000, 2)
    world.gift = function()
        world.ordersDown = true
        return 100
    end
    fire(1, "proof", 3, "AbC123def456")
    local said = told(1)
    eq({ world.orders[1].status, points(), said[#said] }, { 2, 0, Config.Locale and Config.Locale.try_later or said[#said] })
    local logged = false
    for _, row in ipairs(world.logs) do
        logged = logged or row[1] == "Gift link"
    end
    eq(logged, true)
    world.ordersDown = false
    GameshopTill.forget("char:one")
    fire(1, "proof", 3, "AbC123def456")
    eq({ world.orders[1].status, world.orders[1].received, points() }, { 3, 100, 1 })
end)

test("a_gift_link_without_an_amount_needs_one_from_the_staff", function()
    shop()
    fire(1, "buy", 0, 5000, 2)
    world.gift = function() return nil, "review", "timeout" end
    fire(1, "proof", 3, "AbC123def456")
    world.commands.shoporders(0, { "1", "ok" })
    eq({ world.orders[1].status, points() }, { 4, 0 })
    world.commands.shoporders(0, { "1", "ok", "1" })
    eq({ world.orders[1].status, points() }, { 3, 1 })
end)

test("a_lost_answer_does_not_block_the_next_order", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.orders[1].status = 6
    fire(1, "cancel")
    fire(1, "buy", 1, nil, 1)
    eq({ #world.orders, world.orders[2] and world.orders[2].status }, { 2, 1 })
end)

test("a_promotion_that_is_off_changes_nothing", function()
    shop({ Promotions = { { name = "broken", bonus = 100, off = 50, gives = { { item = "no_such_item", count = 1 } } } } })
    local numbers = sent("store", 1)[1][3]
    eq({ numbers.promos, numbers.packages[2], numbers.packages[4] }, { {}, 10000, 50 })
end)

test("orders_can_not_be_started_all_day", function()
    shop()
    for _ = 1, 12 do
        world.time = world.time + 60000
        fire(1, "buy", 1, nil, 1)
        fire(1, "cancel")
    end
    eq(#world.orders, 10)
end)

test("a_slip_the_service_saw_goes_to_the_staff", function()
    shop()
    fire(1, "buy", 1, nil, 1)
    world.slip = slip({ used = true })
    fire(1, "proof", 1, CODE)
    eq({ world.orders[1].status, world.orders[1].received, points() }, { 4, 10000, 0 })
end)

test("the_shop_hears_about_what_a_box_cost", function()
    shop()
    world.api.addPoints(1, 2, "box_box")
    fire(1, "visit", 1)
    eq(sent("show", 1)[1][6].store, true)
    local before = #sent("stocked", 1)
    fire(1, "open", 1, {}, nil, 1)
    fire(1, "seen")
    local rows = sent("stocked", 1)
    eq({ #rows > before, rows[#rows][3].customs }, { true, { box_box = 1 } })
end)

test("a_box_of_the_shop_needs_no_item", function()
    shop()
    world.api.addPoints(1, 2, "box_box")
    fire(1, "visit", 1)
    fire(1, "open", 1, {}, nil, 1)
    fire(1, "seen")
    eq({ points(1, "box_box"), world.players[1].items.bread }, { 1, 3 })
    fire(1, "open", 1, {}, nil, 2)
    eq({ points(1, "box_box"), world.players[1].items.bread }, { 1, 3 })
end)

test("nobody_opens_a_box_from_a_shop_they_are_not_in", function()
    shop(nil, { box({ item = false, cost = { points = 1 } }), box({ name = "secret", item = false, cost = { points = 1 } }) })
    world.api.addPoints(1, 9)
    fire(2, "visit", 1)
    fire(1, "visit", 2)
    eq({ #sent("show", 1), #sent("show", 2) }, { 0, 0 })
    fire(1, "visit", 1)
    fire(1, "exit")
    fire(1, "open", 1, {}, nil, 1)
    eq({ #sent("show", 1), points(1, "points") }, { 1, 9 })
end)

test("a_shop_at_a_counter_is_only_there", function()
    shop({ Store = { enable = true, anywhere = false, sections = {} } })
    eq({ #sent("store", 1), told(1)[1] }, { 0, "The shop is somewhere in the city" })
end)
