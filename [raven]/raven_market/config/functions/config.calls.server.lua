--@ How the gang system and the garage are asked. A resource that stops never answers what it was asked before that

local WAIT_MS <const> = 10000

---@param resource string
---@param name string of the export
---@param ... any the values for the %s of the text
---@return boolean answered
---@return any ... What it answered. Without an answer the mistake, nil when it is not running or took too long
function Config.Call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return false
    end
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(answer)
        if not over then
            over = true
            waiting:resolve(answer)
        end
    end
    Citizen.CreateThreadNow(function()
        finish(table.pack(pcall(function()
            return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    return table.unpack(answer, 1, answer.n)
end
