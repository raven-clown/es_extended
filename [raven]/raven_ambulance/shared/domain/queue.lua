MedicQueue = {}

--@ The medics who wait for a case, the one who is free the longest first

local Queue = MedicQueue

Queue.HOWS = { "turn", "nearest", "zone", "manual" }

---@return table
function Queue.new()
    local self = {}
    --@ { { id, since, rank }, ... } rank is the order they came in, several can come in the same second
    local list, last = {}, 0

    ---@return integer|nil
    function self.place(id)
        for i, entry in ipairs(list) do
            if entry.id == id then
                return i
            end
        end
    end

    ---@return table[]
    function self.all()
        return list
    end

    ---@return integer
    function self.size()
        return #list
    end

    ---@return table|nil entry
    function self.leave(id)
        local place = self.place(id)
        return place and table.remove(list, place) or nil
    end

    --@ To the end, also somebody who is in it already
    function self.enter(id, now)
        self.leave(id)
        last = last + 1
        list[#list + 1] = { id = id, since = now, rank = last }
    end

    --@ Back to where they were before a case that somebody else finished
    ---@param entry table what leave() answered
    function self.back(entry)
        self.leave(entry.id)
        local place = #list + 1
        while place > 1 and list[place - 1].rank > entry.rank do
            place = place - 1
        end
        table.insert(list, place, entry)
    end

    --@ Who is asked next
    ---@param how string one of Queue.HOWS
    ---@param can fun(id: integer): boolean
    ---@param meters fun(id: integer): number|nil
    ---@param own fun(id: integer): boolean whether they look after the zone of the case
    ---@return integer|nil id
    function self.pick(how, can, meters, own)
        local first, best, bestGap = nil, nil, nil
        if how == "manual" then
            return nil
        end
        for _, entry in ipairs(list) do
            local id = entry.id
            if can(id) then
                if how == "nearest" then
                    local gap = meters(id)
                    if gap and (not bestGap or gap < bestGap) then
                        best, bestGap = id, gap
                    end
                elseif how ~= "zone" or own(id) then
                    return id
                end
                first = first or id
            end
        end
        return best or first
    end

    return self
end

return Queue
