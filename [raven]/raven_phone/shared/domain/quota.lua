PhoneQuota = {}

--@ How often somebody did something lately

local Quota = PhoneQuota

---@param span integer ms
---@return table quota
function Quota.new(most, span)
    local self, seen = {}, {}

    local function recent(key, now)
        local list = seen[key]
        while list and list[1] and list[1] <= now - span do
            table.remove(list, 1)
        end
        if list and #list == 0 then
            seen[key] = nil
            return nil
        end
        return list
    end

    function self.full(key, now)
        local list = recent(key, now)
        return list ~= nil and #list >= most
    end

    ---@return integer left How often it still can
    function self.left(key, now)
        local list = recent(key, now)
        return most - (list and #list or 0)
    end

    function self.add(key, now, times)
        local list = recent(key, now) or {}
        for _ = 1, times or 1 do
            list[#list + 1] = now
        end
        seen[key] = #list > 0 and list or nil
    end

    function self.clear(key)
        seen[key] = nil
    end

    function self.tidy(now)
        for key in pairs(seen) do
            recent(key, now)
        end
    end

    return self
end

return Quota
