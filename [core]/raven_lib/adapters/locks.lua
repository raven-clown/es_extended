RavenLocks = {}

--@ One after the other: whoever needs something that is in use waits for it. Several keys are taken in the same order by everybody,
--@ so two that need the same ones never wait for each other forever

---@return table { run(keys, fn, ...), busy(key) }
function RavenLocks.new()
    local self = {}
    --@ { [key] = { waiting, ... } }, the first one has it
    local queues = {}

    local function take(key)
        local queue = queues[key]
        if not queue then
            queues[key] = { true }
            return
        end
        local turn = promise.new()
        queue[#queue + 1] = turn
        Citizen.Await(turn)
    end

    local function release(key)
        local queue = queues[key]
        table.remove(queue, 1)
        if queue[1] then
            queue[1]:resolve(true)
        else
            queues[key] = nil
        end
    end

    ---@param keys string[]
    ---@return any ... what fn returned. An error in it lets go of the keys and goes on
    function self.run(keys, fn, ...)
        local list, seen = {}, {}
        for _, key in ipairs(keys) do
            if not seen[key] then
                seen[key] = true
                list[#list + 1] = key
            end
        end
        table.sort(list)
        for i = 1, #list do
            take(list[i])
        end
        local result = table.pack(pcall(fn, ...))
        for i = #list, 1, -1 do
            release(list[i])
        end
        if not result[1] then
            error(result[2], 0)
        end
        return table.unpack(result, 2, result.n)
    end

    function self.busy(key)
        return queues[key] ~= nil
    end

    return self
end

return RavenLocks
