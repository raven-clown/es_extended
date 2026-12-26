CouncilAsk = {}

--@ Asks the server for something and waits for the answer. Why there is none is a message of the server

local PATIENCE <const> = 25000
local waiting, last = {}, 0

--@ Only in a thread
---@param name string one of CouncilWire.ASKS
---@param options table|nil
---@return any answer false when there is none
function CouncilAsk.server(name, options)
    last = last + 1
    local token, answer = last, promise.new()
    waiting[token] = answer
    TriggerServerEvent("raven_council:ask", token, CouncilWire.ASK[name], options)
    SetTimeout(PATIENCE, function()
        if waiting[token] then
            waiting[token] = nil
            answer:resolve(false)
        end
    end)
    return Citizen.Await(answer)
end

RegisterNetEvent("raven_council:answer", function(token, value)
    local answer = waiting[token]
    if answer then
        waiting[token] = nil
        answer:resolve(value)
    end
end)

return CouncilAsk
