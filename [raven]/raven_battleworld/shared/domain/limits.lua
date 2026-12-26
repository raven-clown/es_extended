BattleLimits = {}

--@ How many of each weapon a side holds right now. Whoever raised it first keeps it

local Limits = BattleLimits

---@param terms table from BattleRules.read
---@param weapons table from BattleWeapons.read
---@param allowed fun(code: integer): boolean
function Limits.new(terms, weapons, allowed)
    local self = {}
    --@ { [side] = { [main weapon] = { who, who, ... } } } in the order they were raised
    local lists = { {}, {} }
    --@ { [who] = { side, main, code } }
    local held = {}

    local function drop(side, main, who)
        local list = lists[side][main]
        for i = list and #list or 0, 1, -1 do
            if list[i] == who then
                table.remove(list, i)
            end
        end
    end

    --@ Somebody has a weapon in the hand
    ---@param code integer|nil nil for an empty hand
    ---@return boolean ok, integer place the how-manieth it is, 0 when it is not allowed at all
    function self.raise(who, side, code)
        local before = held[who]
        if before and before.code == code then
            return true, 0
        end
        if before then
            self.lower(who)
        end
        if not code then
            return true, 0
        elseif not allowed(code) then
            return false, 0
        end
        local main = weapons.main(code)
        local limit = terms.limits[main] or -1
        local list = lists[side][main] or {}
        lists[side][main] = list
        local mine = false
        for _, other in ipairs(list) do
            mine = mine or other == who
        end
        if not mine then
            if limit >= 0 and #list >= limit then
                return false, #list + 1
            end
            list[#list + 1] = who
        end
        held[who] = { side = side, main = main, code = code }
        return true, #list
    end

    --@ The hand is empty, or they are down
    function self.lower(who)
        local before = held[who]
        if not before then
            return
        end
        held[who] = nil
        if terms.free then
            drop(before.side, before.main, who)
        end
    end

    --@ They left the match
    function self.leave(who)
        held[who] = nil
        for side = 1, 2 do
            for main in pairs(lists[side]) do
                drop(side, main, who)
            end
        end
    end

    ---@return integer|nil code of the weapon they may use now
    function self.holds(who)
        return held[who] and held[who].code or nil
    end

    ---@return integer
    function self.count(side, code)
        return #(lists[side][weapons.main(code)] or {})
    end

    --@ A new round
    function self.clear()
        lists, held = { {}, {} }, {}
    end

    return self
end

return Limits
