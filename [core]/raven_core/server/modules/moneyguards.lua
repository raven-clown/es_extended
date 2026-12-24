---@ Milliseconds after that a question nobody answered counts as refused, and the player can try again
local PATIENCE <const> = 10000

---@ Resources that asked for it while they run: { resource, export }, one for each resource
local registered = {}
---@ Players whose last question is not answered yet: { [playerId] = { at } }
local asking = {}

local function ask(guard, playerId, account, amount, target)
    local proxy = exports[guard.resource]
    return proxy[guard.export](proxy, playerId, account, amount, target)
end

local function askAll(guards, playerId, account, amount, target)
    local asked = false

    for i = 1, #guards do
        local guard = guards[i]

        if type(guard) == "table" and type(guard.resource) == "string" and type(guard.export) == "string" and GetResourceState(guard.resource) == "started" then
            asked = true
            local ok, blocked, text = pcall(ask, guard, playerId, account, amount, target)

            if ok and blocked == true then
                return true, type(text) == "string" and text ~= "" and text or nil, true
            end
        end
    end

    return false, nil, asked
end

---Whether a started guard says that this money may not leave the player now. See Config.MoneyGuards.
---A guard that is stopped, missing or throws an error never blocks.
---@param playerId number
---@param account string
---@param amount integer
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

    --@ While a guard thinks, a second amount could leave that it does not know of
    local now, open = GetGameTimer(), asking[playerId]
    if open and now - open.at < PATIENCE then
        return true, nil, true
    end

    local question = { at = now }
    asking[playerId] = question
    local blocked, text, asked = askAll(listed, playerId, account, amount, target)

    if not blocked then
        local more
        blocked, text, more = askAll(registered, playerId, account, amount, target)
        asked = asked or more
    end

    if asking[playerId] ~= question then
        return true, nil, true
    end

    asking[playerId] = nil
    return blocked, text, asked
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

    for i = #registered, 1, -1 do
        if registered[i].resource == resource then
            table.remove(registered, i)
        end
    end

    if not export then
        return true
    end

    if Config.MoneyGuards == false then
        return false, "off"
    end

    registered[#registered + 1] = { resource = resource, export = export }
    return true
end)

---The same question for resources that move money of a player on their own.
---@return boolean blocked, string|nil text
exports("isMoneyGuarded", function(playerId, account, amount, target)
    playerId, amount = tonumber(playerId), Core.ToCount(amount)

    if not playerId or type(account) ~= "string" or not amount then
        return false
    end

    local blocked, text = Core.MoneyGuarded(playerId, account, amount, tonumber(target))
    return blocked, text
end)
