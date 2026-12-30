--@ Offers to rent on the server, when one of the two leaves the character

local world

local function nothing() end

local place = {}
place.__index = place
place.__sub = function(a, b) return setmetatable({ x = a.x - b.x }, place) end
place.__len = function(a) return math.abs(a.x) end

local function player(id)
    return { source = id, identifier = "char1:" .. id, name = function() return "Player" .. id end, money = function() return 100000 end }
end

local function boot()
    world = { handlers = {}, sent = {}, notes = {}, late = {} }
    CreateThread, RegisterNetEvent, exports = nothing, nothing, setmetatable({}, { __call = nothing })
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    SetTimeout = function(_, fn) world.late[#world.late + 1] = fn end
    TriggerClientEvent = function(name, target, id) world.sent[#world.sent + 1] = { (name:gsub("raven_garage:", "")), target, type(id) == "table" and id.id or id } end
    GetGameTimer = function() return 100000 end
    GetPlayerPed = function(id) return id end
    GetPlayerRoutingBucket = function() return 0 end
    GetEntityCoords = function(id) return setmetatable({ x = id * 1.0 }, place) end
    Vehicles = { busy = {}, say = nothing }
    Config = {
        EventRoute = { playerDropped = "esx:playerDropped" },
        Rent = { enabled = true, fee = 0, feePercent = 0, maxHours = 168, maxPrice = 1000000, blacklist = {}, distance = 10.0, timeout = 30, account = "money" },
        FrameworkPlayer = player,
        FrameworkNotify = function(id, key) world.notes[#world.notes + 1] = { id, key } end,
        FrameworkLog = nothing,
        FrameworkMoneyText = tostring,
    }
    load_module("raven_garage/server/rent_rules.lua")
    load_module("raven_garage/server/rentals.lua")
end

local function offer(owner, target, plate)
    local row = { plate = plate, owner = "char1:" .. owner, stored = true, parking = "main", props = { model = 7 } }
    Rentals.offer(owner, player(owner), "main", row, { target = target, hours = 24, price = 5000 })
end

test("garage offers: who leaves the character takes the offer along, whichever of the two it is", function()
    for who, closed in pairs({ [1] = { { "rentOffered", 2, 1 }, { "rentClosed", 2, 1 } }, [2] = { { "rentOffered", 2, 1 } } }) do
        boot()
        offer(1, 2, "AAA 111")
        eq(world.notes, { { 1, "rent_offer_sent" } })
        world.handlers["esx:playerDropped"](who, "esx_player_logout")
        eq(world.sent, closed)
        world.notes = {}
        --@ The time of the old offer runs out for nobody
        world.late[1]()
        eq({ world.sent, world.notes }, { closed, {} })
        offer(3, 2, "CCC 333")
        offer(1, 4, "AAA 111")
        eq(world.notes, { { 3, "rent_offer_sent" }, { 1, "rent_offer_sent" } }, "neither the player nor the vehicle waits for the old one")
    end
end)

test("garage offers: an offer between two others stays", function()
    boot()
    offer(1, 2, "AAA 111")
    world.handlers["esx:playerDropped"](5, "esx_player_logout")
    world.notes = {}
    offer(3, 2, "CCC 333")
    eq(world.notes, { { 3, "rent_pending" } })
end)
