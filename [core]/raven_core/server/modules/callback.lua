---@diagnostic disable: duplicate-set-field

-- =============================================
-- MARK: Variables
-- =============================================

Callbacks = {}

Callbacks.requests = {}
Callbacks.storage = {}
Callbacks.missing = {}
Callbacks.missingCount = 0
Callbacks.id = 0

-- =============================================
-- MARK: Internal Functions
-- =============================================

function Callbacks:Register(name, resource, cb)
    self.storage[name] = {
        resource = resource,
        cb = cb
    }
end

function Callbacks:Execute(name, cb, ...)
    local success, errorString = pcall(cb, ...)

    if not success then
        Console.error("callbacks", "callback %s failed: %s", tostring(name), tostring(errorString))
    end
end

function Callbacks:Trigger(player, event, cb, invoker, ...)
    self.requests[self.id] = {
        player = tonumber(player),
        name = event,
        await = type(cb) == "boolean",
        cb = cb or promise:new()
    }
    local table = self.requests[self.id]

    TriggerClientEvent("esx:triggerClientCallback", player, event, self.id, invoker, ...)

    self.id = self.id + 1

    return table.cb
end

function Callbacks:ServerRecieve(player, event, requestId, invoker, ...)
    if not self.storage[event] then
        local name = tostring(event):sub(1, 64)

        if not self.missing[name] and self.missingCount < 64 then
            self.missing[name] = true
            self.missingCount = self.missingCount + 1
            Console.warning("callbacks", "%s asked for %s, which no resource registered (player %s)", tostring(invoker):sub(1, 64), name, tostring(player))
        end

        return
    end

    local returnCb = function(...)
        TriggerClientEvent("esx:serverCallback", player, requestId, invoker, ...)
    end
    local callback = self.storage[event].cb

    self:Execute(event, callback, player, returnCb, ...)
end

function Callbacks:RecieveClient(player, requestId, invoker, ...)
    local callback = self.requests[requestId]

    if not callback or callback.player ~= player then
        return
    end

    self.requests[requestId] = nil
    if callback.await then
        callback.cb:resolve({ ... })
    else
        self:Execute(callback.name, callback.cb, ...)
    end
end

-- =============================================
-- MARK: ESX Functions
-- =============================================

---@param player number playerId
---@param eventName string
---@param callback function
---@param ... any
function ESX.TriggerClientCallback(player, eventName, callback, ...)
    local invokingResource = GetInvokingResource()
    local invoker = (invokingResource and invokingResource ~= "Unknown") and invokingResource or GetCurrentResourceName()

    Callbacks:Trigger(player, eventName, callback, invoker, ...)
end

---@param player number playerId
---@param eventName string
---@param ... any
---@return ...
function ESX.AwaitClientCallback(player, eventName, ...)
    local invokingResource = GetInvokingResource()
    local invoker = (invokingResource and invokingResource ~= "Unknown") and invokingResource or GetCurrentResourceName()

    local requestId = Callbacks.id
    local p = Callbacks:Trigger(player, eventName, false, invoker, ...)
    if not p then return end

    SetTimeout(15000, function()
        Callbacks.requests[requestId] = nil
        if p.state == 0 then
            p:reject("Server Callback Timed Out")
        end
    end)

    Citizen.Await(p)

    return table.unpack(p.value)
end

---@param eventName string
---@param callback function
---@return nil
function ESX.RegisterServerCallback(eventName, callback)
    local invokingResource = GetInvokingResource()
    local invoker = (invokingResource and invokingResource ~= "Unknown") and invokingResource or GetCurrentResourceName()

    Callbacks:Register(eventName, invoker, callback)
end

---@param eventName string
---@return boolean
function ESX.DoesServerCallbackExist(eventName)
    return Callbacks.storage[eventName] ~= nil
end

-- =============================================
-- MARK: Events
-- =============================================

RegisterNetEvent("esx:clientCallback", function(requestId, invoker, ...)
    Callbacks:RecieveClient(source, requestId, invoker, ...)
end)

RegisterNetEvent("esx:triggerServerCallback", function(eventName, requestId, invoker, ...)
    local source = source
    Callbacks:ServerRecieve(source, eventName, requestId, invoker, ...)
end)

--@ Whoever waits for an answer is told after a while, see AwaitClientCallback
AddEventHandler("playerDropped", function()
    local player = tonumber(source)
    for id, request in pairs(Callbacks.requests) do
        if request.player == player and not request.await then
            Callbacks.requests[id] = nil
        end
    end
end)

AddEventHandler("onResourceStop", function(resource)
    for k, v in pairs(Callbacks.storage) do
        if v.resource == resource then
            Callbacks.storage[k] = nil
        end
    end
end)
