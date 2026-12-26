PolicePile = {}

--@ The cases that are open: who goes to which, when one is over, and what counts of it. Moments are seconds

local Pile = PolicePile

---@param rule table settings.board
---@param merges boolean Features.board.merge
function Pile.new(rule, merges)
    local self = {}
    --@ { [id] = case }, { [number] = case }, { [playerId] = case }
    local cases, numbers, work, count = {}, {}, {}, 0

    function self.all()
        return cases
    end

    function self.of(id)
        return id and cases[id] or nil
    end

    --@ The case an officer goes to
    function self.at(playerId)
        return work[playerId]
    end

    ---@return integer
    function self.waiting()
        local out = 0
        for _, case in pairs(cases) do
            out = out + (#case.crew == 0 and 1 or 0)
        end
        return out
    end

    --@ The same thing that was reported a moment ago
    ---@return table|nil case
    function self.same(kind, x, y, now)
        if not merges or rule.merge.seconds == 0 then
            return nil
        end
        local best = nil
        for _, case in pairs(cases) do
            if case.kind == kind and now - case.last <= rule.merge.seconds and (case.x - x) ^ 2 + (case.y - y) ^ 2 <= rule.merge.meters ^ 2 and (not best or case.id > best.id) then
                best = case
            end
        end
        return best
    end

    ---@return boolean
    function self.full()
        return count >= rule.most
    end

    --@ case needs id, kind, x, y and z, everything else comes from here
    function self.add(case, now)
        local n = 1
        while numbers[n] do
            n = n + 1
        end
        case.n, case.at, case.last, case.till, case.count, case.crew, case.taken = n, now, now, now + rule.open * 60, 1, {}, 0
        cases[case.id], numbers[n], count = case, case, count + 1
        return case
    end

    function self.again(case, now)
        case.count, case.last = case.count + 1, now
        if #case.crew == 0 then
            case.till = now + rule.open * 60
        end
    end

    ---@param playerId integer
    ---@return string|nil why
    function self.can(case, playerId)
        if not case or cases[case.id] ~= case then
            return "case_gone"
        elseif work[playerId] == case then
            return "on_it"
        elseif work[playerId] then
            return "have_case"
        elseif #case.crew >= rule.officers then
            return "case_full"
        end
    end

    ---@param who table { id, identifier, name }
    ---@return string|nil why
    function self.take(case, who, now)
        local why = self.can(case, who.id)
        if why then
            return why
        end
        --@ The time runs from the first officer on, a new one who comes later does not make it longer
        if case.taken == 0 then
            case.taken, case.till = now, now + rule.taken * 60
        end
        case.crew[#case.crew + 1] = { id = who.id, identifier = who.identifier, name = who.name, taken = now, arrived = 0 }
        work[who.id] = case
    end

    --@ Without anybody it waits again
    ---@return table|nil case the one they were on
    function self.leave(playerId, now)
        local case = work[playerId]
        if not case then
            return nil
        end
        work[playerId] = nil
        for i, member in ipairs(case.crew) do
            if member.id == playerId then
                table.remove(case.crew, i)
                break
            end
        end
        if #case.crew == 0 then
            case.taken, case.till = 0, now + rule.open * 60
        end
        return case
    end

    ---@return boolean dropped false when it was gone already
    function self.drop(case)
        if cases[case.id] ~= case then
            return false
        end
        cases[case.id], numbers[case.n], count = nil, nil, count - 1
        for _, member in ipairs(case.crew) do
            work[member.id] = nil
        end
        return true
    end

    ---@return table[] cases whose time is over
    function self.over(now)
        local out = {}
        for _, case in pairs(cases) do
            if case.till <= now then
                out[#out + 1] = case
            end
        end
        return out
    end

    return self
end

--@ Who gets a case counted: they were there, how it ended counts, and it is not the same person again and again
---@param case table
---@param counts boolean
---@param fresh fun(officer: string): boolean
---@return table[] crew { member, name, counts, seconds, taken, arrived }
function Pile.crew(case, counts, fresh)
    local out = {}
    for i, member in ipairs(case.crew) do
        local there = member.arrived > 0
        out[i] = {
            member = member.identifier, name = member.name, taken = member.taken, arrived = member.arrived, seconds = there and member.arrived - member.taken or nil,
            counts = counts and there and case.by ~= member.identifier and fresh(member.identifier) or false,
        }
    end
    return out
end

return Pile
