BreakdownHolds = {}

--@ Which resources paused which vehicle. A vehicle is free when no resource is left

local Holds = BreakdownHolds

---@return table holds
function Holds.new()
    local list = {}
    local self = {}

    ---@param vehicle integer
    ---@param owner string The resource that asks
    ---@param on boolean
    ---@return boolean held Somebody still holds it
    function self.set(vehicle, owner, on)
        local owners = list[vehicle]
        if on then
            owners = owners or {}
            owners[owner] = true
            list[vehicle] = owners
        elseif owners then
            owners[owner] = nil
            if next(owners) == nil then
                list[vehicle] = nil
            end
        end
        return list[vehicle] ~= nil
    end

    ---@param vehicle integer
    ---@return boolean
    function self.held(vehicle)
        return list[vehicle] ~= nil
    end

    --@ A resource stopped
    ---@param owner string
    ---@return integer[] freed Vehicles nobody holds any more
    function self.drop(owner)
        local freed = {}
        for vehicle, owners in pairs(list) do
            if owners[owner] then
                owners[owner] = nil
                if next(owners) == nil then
                    freed[#freed + 1] = vehicle
                    list[vehicle] = nil
                end
            end
        end
        return freed
    end

    ---@param vehicle integer
    function self.forget(vehicle)
        list[vehicle] = nil
    end

    ---@return integer[] vehicles
    function self.all()
        local out = {}
        for vehicle in pairs(list) do
            out[#out + 1] = vehicle
        end
        return out
    end

    return self
end

return Holds
