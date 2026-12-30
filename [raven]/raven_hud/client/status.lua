HudStatus = {}

--@ Everything that is about the player and not about a vehicle

local Status, Page = HudStatus, HudPage
local features <const>, set <const> = Page.features, Page.set
local yes <const>, Values <const> = Page.yes, HudValues

local food, water, breath = nil, nil, 0

local function needs(values)
    local wanted = features.needs
    food, water = Config.FrameworkNeeds(values)
    food = wanted.food and food and Values.share(food, 100) or nil
    water = wanted.water and water and Values.share(water, 100) or nil
end

--@ The longest breath seen so far, a script can give a player more of it
local function air(player, ped)
    if not yes(IsPedSwimmingUnderWater(ped)) then
        breath = 0
        return false
    end
    local left = GetPlayerUnderwaterTimeRemaining(player)
    breath = math.max(breath, left, 1.0)
    return Values.share(left, breath)
end

function Status.look(ped)
    local player = PlayerId()
    local status, wanted = features.status, features.needs
    local values = {}
    if status then
        values.hp = status.health and Values.health(GetEntityHealth(ped), GetEntityMaxHealth(ped))
        values.armour = status.armour and Values.share(GetPedArmour(ped), math.max(100, GetPlayerMaxArmour(player)))
        values.run = status.stamina and 100 - Values.share(GetPlayerSprintStaminaRemaining(player), 100)
        values.id = status.id and GetPlayerServerId(player)
        values.clock = status.clock and Values.clock(GetClockHours(), GetClockMinutes(), set.clock12)
        if status.date then
            local year, month, day = GetLocalTime()
            values.date = Values.date(set.date, year, month, day)
        else
            values.date = false
        end
    end
    if wanted then
        values.food, values.water = food or false, water or false
        values.air = wanted.air and air(player, ped)
    end
    Page.put("me", values)
end

if features.needs then
    needs(nil)
    AddEventHandler(Config.EventRoute.needs, needs)
end

if features.voice then
    local voice = { range = false }
    local function show()
        Page.put("voice", voice)
    end
    Config.FrameworkVoice(function(range, name)
        voice = { range = range or false, name = name or false }
        show()
        Page.flush()
    end)
    Page.onReady(show)
end

if features.duty then
    local function show(value)
        value = type(value) == "table" and value or GlobalState.hudDuty
        if type(value) == "table" then
            Page.put("duty", { police = features.duty.police and value[1], medics = features.duty.medics and value[2] })
        end
    end
    AddStateBagChangeHandler("hudDuty", "global", function(_, _, value)
        show(value)
        Page.flush()
    end)
    Page.onReady(show)
end
