Config.Hooks = Config.Hooks or {}

--@ Who the groups with vehicles of their own are. Out of the box these are the gangs of raven_gangsystem. For another gang or
--@ family script change the functions here, nothing else has to change. An id is a text of your own such as "gang:12"

local RESOURCE <const> = "raven_gangsystem"

local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local ok, value, why = pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end)
    if ok then
        return value, why
    end
end

local function numberOf(group)
    return tonumber(type(group) == "string" and group:match("^gang:(%d+)$"))
end

--@ Asked once when raven_garage starts. false: there are no groups on this server, and a lent vehicle is a vehicle like any other
---@return boolean false when there are no groups on this server
Config.Hooks.HasGroups = function()
    return GetResourceState(RESOURCE) ~= "missing"
end

---@param identifier string the identifier of the character
---@return table[]|nil groups { { id, name, tag, type } }, nil while nobody can say it. Nobody takes out a vehicle of a group then
Config.Hooks.GroupsOf = function(identifier)
    local list = ask("getCarGangs", identifier)
    if type(list) ~= "table" then
        return nil
    end
    local out = {}
    for i, gang in ipairs(list) do
        out[i] = { id = "gang:" .. gang.id, name = gang.name, tag = gang.tag, type = gang.type }
    end
    return out
end

--@ May this member take the vehicle out, collect it at the pound, refuel and repair it? Return false and a text to say why not
---@param identifier string the identifier of the character
---@param group string the id of the group
---@param plate string the plate of the vehicle
---@return boolean false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.MayTake = function(identifier, group, plate)
    local ok, why = ask("mayTakeCar", numberOf(group), identifier, plate)
    return ok == true, why
end

--@ raven_garage gives you three functions to call: changed(identifier) when somebody joined, left(group, identifier) when somebody
--@ is gone, and ready() once GroupsOf can answer. They only tell it to look again
---@param changed fun(identifier: string) call it when somebody joined
---@param left fun(group: string, identifier: string) call it when somebody is gone
---@param ready fun() call it once GroupsOf can answer
Config.Hooks.WatchGroups = function(changed, left, ready)
    AddEventHandler("raven_gangsystem:joined", function(_, identifier)
        changed(identifier)
    end)
    AddEventHandler("raven_gangsystem:left", function(gang, identifier)
        left("gang:" .. gang.id, identifier)
    end)
    AddEventHandler("raven_gangsystem:ready", ready)
end
