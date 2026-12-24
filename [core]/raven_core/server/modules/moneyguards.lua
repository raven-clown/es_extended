---@ Milliseconds an answer is waited for. After that the money stays, and a guard that did it so many times in a row is left out for a while
local PATIENCE <const> = 10000
local MISSES <const> = 3
local REST <const> = 60000

---@ Resources that asked for it while they run: { resource, export }, one for each resource. Replaced, never changed in place
local registered = {}
---@ Guards that did not answer: how often in a row, and when they are asked again
local missed, resting = {}, {}
---@ Players whose question is not answered yet: { [playerId] = question }
local asking = {}

---Adds the guards of a list that can be asked now, each resource with an export only once
local function add(guards, seen, list)
    for i = 1, #list do
        local guard = list[i]

        if type(guard) == "table" and type(guard.resource) == "string" and type(guard.export) == "string" then
            local name = guard.resource .. ":" .. guard.export

            if not seen[name] and GetResourceState(guard.resource) == "started" and GetGameTimer() >= (resting[guard.resource] or 0) then
                seen[name] = true
                guards[#guards + 1] = guard
            end
        end
    end
end

local function ask(guard, playerId, account, amount, target)
    local proxy = exports[guard.resource]
    return proxy[guard.export](proxy, playerId, account, amount, target)
end

---@return boolean blocked, string|nil text
local function askAll(guards, playerId, account, amount, target)
    local waiting, current, since, over, blocked, text = nil, nil, 0, false, false, nil

    local function finish(isBlocked, why)
        over, blocked, text = true, isBlocked, why

        if waiting then
            waiting:resolve(true)
        end
    end

    --@ Every guard has its own time
    local function watch()
        if over then
            return
        end

        local now, name = GetGameTimer(), current.resource

        if now - since < PATIENCE then
            return SetTimeout(PATIENCE - (now - since), watch)
        end

        missed[name] = (missed[name] or 0) + 1

        if missed[name] >= MISSES then
            resting[name] = now + REST
            Console.warning("money", "%s did not answer %s %d times in a row and is not asked for %d s", name, current.export, missed[name], REST // 1000)
        end

        finish(true)
    end

    Citizen.CreateThreadNow(function()
        for i = 1, #guards do
            current, since = guards[i], GetGameTimer()

            if GetResourceState(current.resource) == "started" then
                local ok, isBlocked, why = pcall(ask, current, playerId, account, amount, target)

                if over then
                    return
                end

                missed[current.resource] = nil

                if ok and isBlocked == true then
                    return finish(true, type(why) == "string" and why ~= "" and why or nil)
                end
            end
        end

        finish(false)
    end)

    if not over then
        waiting = promise.new()

        SetTimeout(PATIENCE, watch)
        Citizen.Await(waiting)
    end

    return blocked, text
end

---Whether a started guard says that this money may not leave the player now. See Config.MoneyGuards.
---A guard that is stopped, missing or throws an error never blocks.
---@param playerId number
---@param account string
---@param amount number
---@param target number? who gets it, nil when it is dropped
---@return boolean blocked, string|nil text, boolean asked false when there was nobody to ask, then no time went by
function Core.MoneyGuarded(playerId, account, amount, target)
    local listed = Config.MoneyGuards

    if listed == false then
        return false, nil, false
    end

    listed = type(listed) == "table" and listed or {}

    if not listed[1] and not registered[1] then
        return false, nil, false
    end

    local guards, seen = {}, {}
    add(guards, seen, listed)
    add(guards, seen, registered)

    if not guards[1] then
        return false, nil, false
    end

    --@ While a guard thinks, a second amount could leave that it does not know of
    if asking[playerId] then
        return true, nil, true
    end

    local question = {}
    asking[playerId] = question
    local blocked, text = askAll(guards, playerId, account, amount, target)

    if asking[playerId] ~= question then
        return true, nil, true
    end

    asking[playerId] = nil
    return blocked, text, true
end

AddEventHandler("playerDropped", function()
    asking[source] = nil
end)

---Asks the resource that calls before a player gives or drops money, like an entry of Config.MoneyGuards.
---@param export string? name of the export, nil to be asked no more
---@return boolean ok, string|nil why "off" | "bad"
exports("setMoneyGuard", function(export)
    local resource = GetInvokingResource()

    if export ~= nil and (type(export) ~= "string" or export == "") then
        return false, "bad"
    end

    local list = {}

    for i = 1, #registered do
        if registered[i].resource ~= resource then
            list[#list + 1] = registered[i]
        end
    end

    registered, missed[resource], resting[resource] = list, nil, nil

    if not export then
        return true
    end

    if Config.MoneyGuards == false then
        return false, "off"
    end

    list[#list + 1] = { resource = resource, export = export }
    return true
end)

---The same question for resources that move money of a player on their own.
---@return boolean blocked, string|nil text
exports("isMoneyGuarded", function(playerId, account, amount, target)
    playerId, amount = tonumber(playerId), Core.ToMoney(amount)

    if not playerId or type(account) ~= "string" or not amount then
        return false
    end

    local blocked, text = Core.MoneyGuarded(playerId, account, amount, tonumber(target))
    return blocked, text
end)
