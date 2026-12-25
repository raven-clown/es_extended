--@ Every call to the gang system goes through this file. It is written for raven_gangsystem 1.7.0. For another one change the functions
--@ here: tickets, rights, signatures and the store stay over there, raven_market only shows them and hands out what it sells

local RESOURCE <const> = "raven_gangsystem"
--@ Exports that came with 1.7.0. An older one counts as not there
local NEEDED <const> = "marketGangs"

local told = false

--@ What it answers, or nothing when it is not there or failed
---@return boolean answered, any ...
local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return false
    end
    local args = table.pack(...)
    local out = table.pack(pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end))
    if not out[1] then
        if name ~= NEEDED or not told then
            told = told or name == NEEDED
            Console.error("gangs", "%s of %s failed, version 1.7.0 is needed: %s", name, RESOURCE, tostring(out[2]))
        end
        return false
    end
    return true, table.unpack(out, 2, out.n)
end

--@ The gangs of a player: { { id, type, name, tag, color, shape, logo, tier, shop, tickets, on = { shop, welfare, rewards },
--@ may = { shop, welfare, rewards } }, ... }. shop is the level its tier reaches
---@return table[]|nil gangs nil when nobody can say it now
function Config.GangsOf(playerId)
    local ok, list = ask("marketGangs", playerId)
    return ok and type(list) == "table" and list or nil
end

--@ Takes tickets. The same ref never takes twice
---@param thing table { kind, name, count, ammo, type, label }
---@return boolean|nil paid nil when nobody knows
---@return string|nil why A key of config.locale.lua
function Config.GangPay(playerId, gangId, price, thing, ref)
    local ok, paid, why = ask("payTickets", playerId, gangId, price, thing, ref)
    if not ok or not paid and (why == nil or why == "failed") then
        return nil
    end
    return paid and true or false, why
end

--@ Gives the tickets of a ref back, once
---@return boolean|nil back true when they are back, false when this ref never took any, nil when nobody knows
function Config.GangReturn(ref)
    local ok, back, why = ask("returnTickets", ref)
    if not ok then
        return nil
    elseif back then
        return true
    elseif why == "no_ref" then
        return false
    end
    return nil
end

--@ A new vehicle for the gang
---@param opts table { type, garage, plate }
---@return boolean|nil done nil when nobody knows, then the garage is asked for the plate
---@return string|nil why
function Config.GangVehicle(playerId, gangId, model, opts)
    local ok, plate, why = ask("giveGangVehicle", playerId, gangId, model, opts)
    if not ok or not plate and (why == nil or why == "failed") then
        return nil
    end
    return plate and true or false, why, type(plate) == "string" and plate or nil
end

---@return table|nil welfare { levels, signs, till, days, why, names, store, mine, how }
function Config.GangWelfare(playerId, gangId)
    local ok, page = ask("getWelfare", playerId, gangId)
    return ok and type(page) == "table" and page or nil
end

---@return boolean done, string|nil why
function Config.GangSign(playerId, gangId)
    local ok, done, why = ask("signWelfare", playerId, gangId)
    return ok and done and true or false, why or "failed"
end

--@ raven_gangsystem hands it over itself, all of it or nothing
---@return boolean done, string|nil why
function Config.GangTake(playerId, gangId, kind, name, count)
    local ok, done, why = ask("takeWelfare", playerId, gangId, kind, name, count)
    return ok and done and true or false, why or "failed"
end

---@return table[]|nil rows { { id, thing, month, board, place, why, at, till }, ... }
function Config.GangRewards(playerId, gangId)
    local ok, list = ask("getRewards", playerId, gangId)
    return ok and type(list) == "table" and type(list.rows) == "table" and list.rows or nil
end

--@ raven_gangsystem hands it over itself. What does not fit stays
---@return boolean done, string|nil why
function Config.GangReward(playerId, gangId, id)
    local ok, done, why = ask("takeReward", playerId, gangId, id)
    return ok and done and true or false, why or "failed"
end

--@ Calls run(gangId, what) when something changed. what is "tickets", "welfare" or "rewards"
function Config.GangWatch(run)
    AddEventHandler(Config.EventRoute.market, function(gangId, what)
        run(tonumber(gangId), what)
    end)
end
