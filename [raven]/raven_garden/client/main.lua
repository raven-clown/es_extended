local Field, Draw, Plate, Hands, Ground = GardenField, GardenDraw, GardenPlate, GardenHands, GardenGround
local settings <const> = Field.settings
local OWN <const>, STEP <const>, FAST <const> = GetCurrentResourceName(), 500, 45.0
--@ Metres over the edge of a square until the next one counts, so nobody who walks along an edge asks all the time
local EDGE <const>, AGAIN <const>, ELSEWHERE <const> = 8.0, 3000, 15000

--@ elsewhere: in another dimension, where nothing grows. Not everything that brings a player back tells the server, so it is asked again
local loaded, elsewhere, askedAt = false, false, -AGAIN

--@ Tells the server which square the player is in, when it is another one
local function look(ped, coords)
    local grid, now = Field.grid, GetGameTimer()
    local same = Field.cx and grid.gap(coords.x, coords.y, Field.cx, Field.cy) <= EDGE
    if same and not (elsewhere and now - askedAt >= ELSEWHERE) or now - askedAt < AGAIN then
        return
    elseif GetEntitySpeed(ped) > FAST then
        return
    end
    askedAt = now
    TriggerServerEvent("raven_garden:look", grid.cell(coords.x, coords.y))
end

--@ On its own, a model that loads holds nothing else up
CreateThread(function()
    while true do
        if loaded and (next(Field.plants) or Draw.count() > 0) then
            Draw.update(GetEntityCoords(PlayerPedId()))
        end
        Wait(STEP)
    end
end)

CreateThread(function()
    while true do
        if loaded then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            look(ped, coords)
            if GetVehiclePedIsIn(ped, false) == 0 then
                Plate.update(coords)
            else
                Plate.update(nil)
            end
            Hands.watch()
        end
        Wait(STEP)
    end
end)

local function leave()
    loaded, elsewhere = false, false
    Hands.over()
    Plate.clear()
    Draw.clear()
    Field.clear()
end

--@ Also after another character: nothing of the last one stays
local function enter()
    leave()
    loaded, askedAt = true, -AGAIN
    Plate.keys()
end

RegisterNetEvent(Config.EventRoute.playerLogout, leave)
RegisterNetEvent(Config.EventRoute.playerLoaded, enter)
if Config.FrameworkLoaded() then
    enter()
end

RegisterNetEvent("raven_garden:ready", function()
    --@ The server started again and knows nobody
    Hands.over()
    Field.clear()
    askedAt = -AGAIN
end)
RegisterNetEvent("raven_garden:area", function(cx, cy, now, since, me, data)
    if loaded then
        Field.area(cx, cy, now, since, me, data)
        --@ A square later the next one may be asked for at once
        askedAt = -AGAIN
        elsewhere = me == 0
        if elsewhere then
            askedAt = GetGameTimer()
            Field.cx, Field.cy = Field.grid.cell(GetEntityCoords(PlayerPedId()).x, GetEntityCoords(PlayerPedId()).y)
        end
    end
end)
RegisterNetEvent("raven_garden:plant", function(now, since, data)
    if loaded then
        Field.plant(now, since, data)
    end
end)
RegisterNetEvent("raven_garden:gone", function(id)
    Field.gone(id)
    Draw.gone(id)
end)
RegisterNetEvent("raven_garden:rain", Field.rain)
RegisterNetEvent("raven_garden:notify", Hands.notify)
RegisterNetEvent("raven_garden:work", Hands.work)
RegisterNetEvent("raven_garden:over", Hands.over)
RegisterNetEvent("raven_garden:use", Hands.use)

--@ With + the settings of the game show the command as a key, and a key that is held down does it once
local function key(name, run)
    local own = Config.Keys[name]
    RegisterCommand("+" .. own.command, function()
        if loaded and not (IsPauseMenuActive() == true or IsPauseMenuActive() == 1) then
            run()
        end
    end, false)
    RegisterCommand("-" .. own.command, function()
    end, false)
    RegisterKeyMapping("+" .. own.command, Config.Locale["key_" .. name], "keyboard", own.key)
end

key("use", function()
    if not Hands.busy() then
        Hands.next()
    end
end)
if settings.features.fertiliser then
    key("feed", function()
        local target = Plate.target()
        if target and target.feed and not Hands.busy() then
            Hands.feed()
        end
    end)
end
key("stop", function()
    if Hands.busy() then
        Hands.stop()
    end
end)

if Config.ShowGround then
    RegisterCommand("gardenground", function()
        Hands.tell("ground_number", "info", tostring(Ground.material() or "?"))
    end, false)
end

AddEventHandler("onResourceStop", function(name)
    if name == OWN then
        Hands.over()
        Draw.clear()
    end
end)

--@ For other resources

---@return table|nil { id, kind, label, coords, mine, percent, grown, water, left, fertiliser }
exports("getTarget", function()
    local target = Plate.target()
    return target and target.plant and Field.view(target.plant) or nil
end)

---@param radius number|nil
---@return table[]
exports("getNear", function(radius)
    local at, out = GetEntityCoords(PlayerPedId()), {}
    Field.grid.near(at.x, at.y, at.z, tonumber(radius) or 10.0, function(plant)
        out[#out + 1] = Field.view(plant)
    end)
    return out
end)

---@param kind string a name in config.plants.lua
---@return boolean asked
exports("plant", function(kind)
    return Hands.plant(settings.kindOf[kind])
end)
exports("water", function()
    return Hands.water()
end)
---@param item string|nil one of Config.Fertilisers, the first one the player has without it
exports("fertilise", function(item)
    return Hands.feed(settings.foodOf[item or ""])
end)
exports("harvest", Hands.harvest)
exports("refill", function()
    return Hands.refill()
end)
---@return string|nil "plant", "water", "feed", "harvest" or "refill"
exports("getWork", Hands.busy)
exports("stopWork", Hands.stop)
