--@ The damage is worked out on the client of the driver. The server only tells mistakes in the config, and pauses a vehicle for everyone

local STATE <const> = "raven_breakdown_off"
local OWN <const> = GetCurrentResourceName()

local function say(text, ...)
    Console.warning("config", text, ...)
end

local settings <const> = BreakdownSettings.read(Config, say)
BreakdownSpeed.read(Config.TopSpeed, joaat, say)
local holds <const> = BreakdownHolds.new()

---@return integer|nil entity nil when it is no vehicle
local function vehicleOf(entity)
    entity = math.tointeger(tonumber(entity))
    if entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 2 then
        return entity
    end
end

local function write(entity)
    Entity(entity).state:set(STATE, holds.held(entity) or nil, true)
end

--@ For every player, until the same resource calls it with false or stops
---@param entity integer the handle of the vehicle on the server
---@param on boolean
---@return boolean done false when there is no such vehicle
exports("pause", function(entity, on)
    local owner = GetInvokingResource() or OWN
    entity = vehicleOf(entity)
    if not entity then
        return false
    end
    local before = holds.held(entity)
    if holds.set(entity, owner, on == true) ~= before then
        write(entity)
    end
    return true
end)

---@param entity integer the handle of the vehicle on the server
---@return boolean
exports("isPaused", function(entity)
    entity = vehicleOf(entity)
    return entity ~= nil and holds.held(entity)
end)

--@ The server does not know the class of a vehicle, so it answers for all of them by the engine alone
---@param entity integer the handle of the vehicle on the server
---@return boolean
exports("isBroken", function(entity)
    entity = vehicleOf(entity)
    if not entity or holds.held(entity) or not settings.features.stall and not settings.features.limp then
        return false
    end
    return BreakdownDamage.looksDead(GetVehicleEngineHealth(entity), settings.health.floor)
end)

--@ Its number goes to another vehicle later
AddEventHandler("entityRemoved", function(entity)
    holds.forget(entity)
end)

AddEventHandler("onResourceStop", function(name)
    for _, entity in ipairs(name == OWN and holds.all() or holds.drop(name)) do
        if vehicleOf(entity) then
            holds.forget(entity)
            write(entity)
        end
    end
end)

local count = 0
for _, factor in pairs(settings.classes) do
    count = count + (factor and 1 or 0)
end
Console.loaded(count, "vehicle classes")
