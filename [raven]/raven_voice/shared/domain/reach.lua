VoiceReach = {}

--@ A list that is told in differences: who gets this player's voice, or which channels they listen to. Fill it with want, then settle

---@param add fun(key: any)
---@param drop fun(key: any)
---@return table
function VoiceReach.new(add, drop)
    local told, wanted = {}, {}
    local self = {}

    function self.want(key)
        wanted[key] = true
    end

    --@ Tells what is new and what is gone since the last time
    ---@return integer changes
    function self.settle()
        local changes = 0
        for key in pairs(told) do
            if not wanted[key] then
                changes = changes + 1
                drop(key)
            end
        end
        for key in pairs(wanted) do
            if not told[key] then
                changes = changes + 1
                add(key)
            end
        end
        told, wanted = wanted, told
        for key in pairs(wanted) do
            wanted[key] = nil
        end
        return changes
    end

    --@ The other side lost everything, the next settle tells it all
    function self.lost()
        for key in pairs(told) do
            told[key] = nil
        end
    end

    function self.has(key)
        return told[key] == true
    end

    function self.count()
        local n = 0
        for _ in pairs(told) do
            n = n + 1
        end
        return n
    end

    return self
end

return VoiceReach
