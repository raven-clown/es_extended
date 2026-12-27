Config.Hooks = Config.Hooks or {}

--@ Who the gangs with an account are and what their members may do there. Out of the box these are the gangs of raven_gangsystem.
--@ For another gang or family script change the functions here, nothing else has to change. An id is a whole number that is never
--@ used again for another gang

local RESOURCE <const> = "raven_gangsystem"

---@return boolean answered, any value
local function reach(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return false
    end
    local args = table.pack(...)
    return pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end)
end

local function ask(...)
    local answered, value = reach(...)
    if answered then
        return value
    end
end

--@ Whether every gang is known by now. Until then nobody gets at an account of a gang, and no gang counts as gone
---@return boolean
Config.Hooks.GangsReady = function()
    return ask("isReady") == true
end

--@ The gangs somebody is in, here or not
---@param identifier string the identifier of the character
---@return integer[]
Config.Hooks.GangsOf = function(identifier)
    local first, out = ask("getGang", identifier), {}
    if not first then
        return out
    end
    local seen = { [first.id] = true }
    out[1] = first.id
    for _, kind in ipairs(ask("getTypes") or {}) do
        local gang = kind.name ~= first.type and ask("getGang", identifier, kind.name)
        if gang and not seen[gang.id] then
            seen[gang.id], out[#out + 1] = true, gang.id
        end
    end
    return out
end

--@ What a gang is called and who leads it. false says that there is no such gang (any more), and after a while its money goes to the
--@ last leader. When it can not be said right now it has to be nil, then everything waits
---@param id integer the id of the gang
---@return table|false|nil gang { name, leader = identifier, type }
Config.Hooks.Gang = function(id)
    local answered, gang = reach("getInfo", id)
    if not answered then
        return nil
    end
    return gang and { name = gang.name, leader = gang.leader, type = gang.type } or false
end

--@ What a member may do with the account of their gang. It is asked for every request
---@param identifier string the identifier of the character
---@param id integer the id of the gang
---@return table|false|nil may { see, put, out, manage, bill, rank = 1 is the leader, type }, false for somebody who is not in it and
---@   nil when it can not be said right now
Config.Hooks.GangMay = function(identifier, id)
    local answered, gang = reach("getGang", identifier)
    if answered and gang and gang.id ~= id then
        local info
        answered, info = reach("getInfo", id)
        gang = nil
        if answered and info then
            answered, gang = reach("getGang", identifier, info.type)
        end
    end
    if not answered then
        return nil
    end
    if not gang or gang.id ~= id then
        return false
    end
    local may = { rank = gang.rank, type = gang.type }
    for name, right in pairs({ see = "bank_see", put = "bank_in", out = "bank_out", manage = "bank_manage", bill = "bank_bill" }) do
        local known, has = reach("hasRightIn", identifier, id, right)
        if not known then
            return nil
        end
        may[name] = has == true
    end
    return may
end

--@ The ids of the members who are on the server
---@param id integer the id of the gang
---@return integer[]
Config.Hooks.GangOnline = function(id)
    return ask("getOnline", id) or {}
end

--@ raven_banking gives you functions to call: member(id, identifier, playerId) when somebody joined, left or got another rank,
--@ changed(id) when the name or the rights of a gang changed, disbanded(id, leader) when it can still come back, restored(id),
--@ removed(id) when it is gone for good, and ready() once the functions above can answer. They only tell it to look again
---@param on table the functions to call: member, changed, disbanded, restored, removed and so on
Config.Hooks.WatchGangs = function(on)
    for _, name in ipairs({ "joined", "left", "rankChanged" }) do
        AddEventHandler(("%s:%s"):format(RESOURCE, name), function(gang, identifier, playerId)
            on.member(gang.id, identifier, playerId)
        end)
    end
    AddEventHandler(RESOURCE .. ":disbanded", function(gang)
        on.disbanded(gang.id, gang.leader)
    end)
    for _, name in ipairs({ "changed", "restored", "removed" }) do
        AddEventHandler(("%s:%s"):format(RESOURCE, name), function(gang)
            on[name](gang.id)
        end)
    end
    AddEventHandler(RESOURCE .. ":ready", on.ready)
end
