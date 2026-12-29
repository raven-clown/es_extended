GardenHands = {}

--@ What the player does: asks the server, shows the work while it lasts, and says when it is over

local Hands, Field, Plate, Ground, Wire = GardenHands, GardenField, GardenPlate, GardenGround, GardenWire
local settings <const>, features <const> = Field.settings, Field.settings.features
--@ How long an answer of the server is waited for
local PATIENCE <const>, LATE <const>, GAME_LATE <const> = 5000, 10000, 300000

--@ { action, at, asked, token, act }
local job = nil

local notice <const> = RavenNotice.new(Config.Locale)

---@param why string|nil a key of config.locale.lua, or a text of a hook
function Hands.tell(why, kind, ...)
    if why then
        local text = Config.Locale[why]
        RavenHooks.run("Notify", text and select("#", ...) > 0 and text:format(...) or text or why, kind or "error", text and why or nil)
    end
end

function Hands.notify(value, ...)
    local text, kind, code = notice.read(value, ...)
    if text then
        RavenHooks.run("Notify", text, kind, code)
    end
end

---@return string|nil action
function Hands.busy()
    return job and Wire.NAMES[job.action]
end

---@param at table { x, y, z } where the plate stands meanwhile
---@return boolean asked
local function ask(action, at, ...)
    if job and (job.token or GetGameTimer() - job.asked < PATIENCE) then
        return false
    end
    local name = Wire.NAMES[action]
    local allowed, why = RavenHooks.allow("WillWork", name)
    if not allowed then
        Hands.tell(why or "failed")
        return false
    end
    job = { action = action, at = at, asked = GetGameTimer() }
    TriggerServerEvent("raven_garden:begin", action, ...)
    return true
end

---@param index integer of settings.kinds
---@return boolean asked
function Hands.plant(index)
    local kind = settings.kinds[index]
    if not kind then
        return false
    end
    local spot, why = Ground.spot()
    if not spot then
        Hands.tell(why)
        return false
    elseif not settings.ground[GardenCheck.ground(spot.ground)] then
        --@ Only a field may take any ground, and the server is the one who decides. This only spares asking for the street
        local field = GardenZones.at(settings.zones, spot.x / 100, spot.y / 100, spot.z / 100)
        if not (field and field.anyGround) then
            Hands.tell("ground")
            return false
        end
    end
    return ask(Wire.PLANT, { x = spot.x / 100, y = spot.y / 100, z = spot.z / 100 }, index, spot.x, spot.y, spot.z, spot.ground)
end

local function plantHere()
    local target = Plate.target()
    if target and target.plant then
        return target.plant
    end
    Hands.tell("no_plant")
end

---@param uses integer|nil which can
---@return boolean asked
function Hands.water(uses)
    local plant = plantHere()
    return plant ~= nil and ask(Wire.WATER, plant, plant.id, uses)
end

---@param index integer|nil of settings.foods, the first one the player has without it
---@return boolean asked
function Hands.feed(index)
    if not features.fertiliser then
        Hands.tell("off")
        return false
    end
    local plant = plantHere()
    if not plant then
        return false
    end
    index = index or Plate.food()
    if not index then
        Hands.tell("no_food")
        return false
    end
    return ask(Wire.FEED, plant, plant.id, index)
end

---@return boolean asked
function Hands.harvest()
    local plant = plantHere()
    return plant ~= nil and ask(Wire.HARVEST, plant, plant.id)
end

---@param uses integer|nil which can
---@return boolean asked
function Hands.refill(uses)
    local coords = GetEntityCoords(PlayerPedId())
    local place = Plate.placeAt(coords)
    if place then
        return ask(Wire.REFILL, place, place.index, uses)
    elseif features.natural and Ground.water() then
        return ask(Wire.REFILL, { x = coords.x, y = coords.y, z = coords.z - 1.0 }, 0, uses)
    end
    Hands.tell("no_water")
    return false
end

--@ An item was used from the bag
function Hands.use(action, value)
    if action == Wire.PLANT then
        Hands.plant(value)
    elseif action == Wire.WATER then
        --@ Away from a plant a can that is not full can be filled up
        local target = Plate.target()
        if not (target and target.plant) and (Plate.placeAt(GetEntityCoords(PlayerPedId())) or features.natural and Ground.water()) then
            Hands.refill(value)
        else
            Hands.water(value)
        end
    elseif action == Wire.FEED then
        Hands.feed(value)
    elseif action == Wire.REFILL then
        Hands.refill(value)
    end
end

--@ The key: whatever comes next here
function Hands.next()
    local target = Plate.target()
    if not target or not target.use then
        return
    elseif target.use == Wire.HARVEST then
        Hands.harvest()
    elseif target.use == Wire.WATER then
        Hands.water()
    else
        Hands.refill()
    end
end

local function finish(mine)
    if job ~= mine then
        return
    end
    job = nil
    if mine.act then
        mine.act.stop()
        Plate.free()
        if mine.bar then
            RavenHooks.run("StopProgress")
        end
        RavenHooks.run("WorkEnded", Wire.NAMES[mine.action])
    end
end

--@ The bar of the plate, for whoever has no raven_notify
local function own(mine, label, duration)
    Plate.work(label, duration, mine.at)
    local ends = GetGameTimer() + duration
    while job == mine and GetGameTimer() < ends do
        Wait(50)
    end
    return job == mine
end

--@ The server answered. duration is what it measures
function Hands.work(token, action, duration)
    if token == 0 then
        if job and not job.token then
            job = nil
        end
        return
    end
    local mine = job
    if not mine or mine.action ~= action or mine.token then
        --@ Nobody waits for it any more
        TriggerServerEvent("raven_garden:stop")
        return
    end
    mine.token = token
    local name = Wire.NAMES[action]
    Plate.away()
    mine.act = RavenAct.start(settings.work[name].act, -1)
    local label = Config.Locale["work_" .. name]
    mine.bar = true
    local done = RavenHooks.ask("Progress", nil, label, duration)
    mine.bar = nil
    if job ~= mine then
        return
    elseif done == nil then
        done = own(mine, label, duration)
    end
    if job ~= mine then
        return
    elseif not done then
        return Hands.stop()
    end
    TriggerServerEvent("raven_garden:done", token)
    --@ The core lets nothing through from somebody who is frozen, so an answer may never come. A game can take long
    Wait(features.games and features.games[name] and GAME_LATE or LATE)
    if job == mine then
        TriggerServerEvent("raven_garden:stop")
        finish(mine)
        Hands.tell("failed")
    end
end

function Hands.stop()
    local mine = job
    if not mine then
        return false
    end
    TriggerServerEvent("raven_garden:stop")
    finish(mine)
    Hands.tell("stopped", "info")
    return true
end

---@param token integer|nil of the work that is over, any without it
function Hands.over(token)
    if job and (not token or job.token == token) then
        finish(job)
    end
end

--@ Whoever goes down lets go of everything
function Hands.watch()
    if job and job.token and (IsEntityDead(PlayerPedId()) == 1 or IsEntityDead(PlayerPedId()) == true) then
        Hands.stop()
    end
end

return Hands
