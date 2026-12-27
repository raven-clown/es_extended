--@ Every call to the gang system goes through this file. It is written for raven_gangsystem 1.7.0. For another one change the functions
--@ here: tickets, rights, signatures and the store stay over there, raven_market only shows them and hands out what it sells

local RESOURCE <const> = "raven_gangsystem"
--@ Exports that came with 1.7.0. An older one counts as not there
local NEEDED <const> = "marketGangs"

local told = false

--@ What it answers, or nothing when it is not there or failed
---@return boolean answered, any ...
local function ask(name, ...)
    local out = table.pack(Config.Call(RESOURCE, name, ...))
    if not out[1] then
        if out[2] and (name ~= NEEDED or not told) then
            told = told or name == NEEDED
            Console.error("gangs", "%s of %s failed, version 1.7.0 is needed: %s", name, RESOURCE, tostring(out[2]))
        end
        return false
    end
    return table.unpack(out, 1, out.n)
end

--@ Why not, as a key of config.locale.lua. A reason this file does not know is a plain no
local function reason(why, otherwise)
    if why == nil then
        return otherwise or "failed"
    end
    return type(Config.Locale[why]) == "string" and why or "refused"
end

--@ The window of raven_gangsystem hides what a popup here does, until raven_market stops. Return without doing anything to keep both ways.
--@ A version that can not do it keeps its own pages, that does no harm
---@param part string "shop", "welfare" or "rewards"
function Config.GangTakeOver(part)
    pcall(function()
        exports[RESOURCE]:takeOver(part)
    end)
end

--@ Calls run() when the gang system is there, and every time it starts again
---@param run fun() called when the gang system is there
function Config.GangReady(run)
    AddEventHandler(Config.EventRoute.gangsReady, run)
    local ok, ready = pcall(function()
        return GetResourceState(RESOURCE) == "started" and exports[RESOURCE]:isReady()
    end)
    if ok and ready then
        run()
    end
end

--@ The gangs of a player: { { id, type, name, tag, color, shape, logo, tier, shop, tickets, on = { shop, welfare, rewards },
--@ may = { shop, welfare, rewards } }, ... }. shop is the level its tier reaches
---@param playerId integer the server id of the player
---@return table[]|nil gangs nil when nobody can say it now
function Config.GangsOf(playerId)
    local ok, list = ask("marketGangs", playerId)
    return ok and type(list) == "table" and list or nil
end

--@ Takes tickets. The same ref never takes twice
---@param playerId integer the server id of the player
---@param gangId integer the id of the gang
---@param price integer the tickets it costs
---@param thing table { kind, name, count, ammo, type, label }
---@param ref string the same one never pays twice
---@return boolean|nil paid nil when nobody knows
---@return string|nil why A key of config.locale.lua
function Config.GangPay(playerId, gangId, price, thing, ref)
    local ok, paid, why = ask("payTickets", playerId, gangId, price, thing, ref)
    if not ok or not paid and (why == nil or why == "failed") then
        return nil
    elseif why == "counted" then
        --@ An older purchase had this ref, so nothing was taken for this one
        return false, "refused"
    elseif not paid then
        return false, reason(why)
    end
    return true
end

--@ Gives the tickets of a ref back, once
---@param ref string the one GangPay got
---@return boolean|nil back true when they are back, false when there is nothing to give back or no gang any more, nil when nobody knows
function Config.GangReturn(ref)
    local ok, back, why = ask("returnTickets", ref)
    if ok and back then
        return true
    elseif ok and (why == "no_ref" or why == "bad_ref" or why == "no_gang") then
        return false
    end
    return nil
end

--@ A new vehicle for the gang
---@param playerId integer the server id of the player
---@param gangId integer the id of the gang
---@param model string the name of the model
---@param opts table { type, garage, plate }
---@return boolean|nil done nil when nobody knows, then the garage is asked for the plate
---@return string|nil why "buyer" with done when the gang could not have it and the buyer got it. Without one next to nil it can still
--- be on its way
---@return string|nil plate
function Config.GangVehicle(playerId, gangId, model, opts)
    local ok, plate, why = ask("giveGangVehicle", playerId, gangId, model, opts)
    if not ok or not plate and (why == nil or why == "failed") then
        return nil
    elseif why == "not_handed" then
        return nil, why
    elseif not plate then
        return false, reason(why)
    end
    return true, why, type(plate) == "string" and plate or nil
end

---@param playerId integer the server id of the player
---@param gangId integer the id of the gang
---@return table|nil welfare { levels, signs, till, days, why, names, store, mine, how }
function Config.GangWelfare(playerId, gangId)
    local ok, page = ask("getWelfare", playerId, gangId)
    return ok and type(page) == "table" and page or nil
end

---@param playerId integer the server id of the player
---@param gangId integer the id of the gang
---@return boolean done, string|nil why
function Config.GangSign(playerId, gangId)
    local ok, done, why = ask("signWelfare", playerId, gangId)
    return ok and done and true or false, reason(why)
end

--@ raven_gangsystem hands it over itself, all of it or nothing
---@param playerId integer the server id of the player
---@param gangId integer the id of the gang
---@param kind string "item", "account" or "weapon"
---@param name string its name
---@param count integer how many
---@return boolean done, string|nil why
function Config.GangTake(playerId, gangId, kind, name, count)
    local ok, done, why = ask("takeWelfare", playerId, gangId, kind, name, count)
    return ok and done and true or false, reason(why)
end

--@ The names of the types of gangs. A board has the type of its gangs
---@return table<string, string> labels
function Config.GangTypes()
    local ok, list = ask("getTypes")
    local out = {}
    for _, kind in ipairs(ok and type(list) == "table" and list or {}) do
        out[kind.name] = kind.label
    end
    return out
end

---@param playerId integer the server id of the player
---@param gangId integer|nil nil for what the player won without a gang
---@return table[]|nil rows { { id, thing, month, board, place, why, at, till }, ... }. month is 202611, board a type of gangs or "*" for
--- the citizens
function Config.GangRewards(playerId, gangId)
    local ok, list = ask("getRewards", playerId, gangId)
    return ok and type(list) == "table" and type(list.rows) == "table" and list.rows or nil
end

--@ raven_gangsystem hands it over itself. What does not fit stays
---@param playerId integer the server id of the player
---@param gangId integer|nil nil for what the player won without a gang
---@param id integer the number of the reward
---@return boolean done, string|nil why
function Config.GangReward(playerId, gangId, id)
    local ok, done, why = ask("takeReward", playerId, gangId, id)
    return ok and done and true or false, reason(why)
end

--@ Calls run(gangId, playerId) when something changed: the tickets, the welfare or the rewards of a gang, or without a gang the rewards of
--@ one player
---@param run fun(gangId: integer|nil, playerId: integer|nil)
function Config.GangWatch(run)
    AddEventHandler(Config.EventRoute.market, function(gangId, _, playerId)
        run(tonumber(gangId), tonumber(playerId))
    end)
end
