HoldBook = {}

--@ Who carries whom and who asked whom. One player is in one carrying at most and in one question at most, whichever side they are on

function HoldBook.new()
    local self = {}
    local carrying, carried = {}, {}
    local questions, turn = {}, 0
    local refused = {}

    --@ The carrying in which this player carries
    function self.carries(playerId)
        return carrying[playerId]
    end

    --@ The carrying in which this player is carried
    function self.held(playerId)
        return carried[playerId]
    end

    function self.of(playerId)
        return carrying[playerId] or carried[playerId]
    end

    ---@return table|nil hold nil when one of them is in another one
    function self.begin(carrier, target, pose, dead, now)
        if carrier == target or self.of(carrier) or self.of(target) then
            return nil
        end
        local hold = { carrier = carrier, target = target, pose = pose, dead = dead, since = now, looked = now, away = 0, calm = 0 }
        carrying[carrier], carried[target] = hold, hold
        return hold
    end

    ---@return boolean ended false when it was over already
    function self.finish(hold)
        if carrying[hold.carrier] ~= hold then
            return false
        end
        carrying[hold.carrier], carried[hold.target] = nil, nil
        return true
    end

    function self.lasts(hold)
        return carrying[hold.carrier] == hold
    end

    ---@return table[] holds A list of its own, so carryings can end while it is read
    function self.list()
        local out = {}
        for _, hold in pairs(carrying) do
            out[#out + 1] = hold
        end
        return out
    end

    function self.empty()
        return next(carrying) == nil
    end

    ---@return table|nil question nil when one of them is in another one
    function self.ask(from, to, pose, till)
        if from == to or questions[from] or questions[to] then
            return nil
        end
        turn = turn % 0x7FFFFFFF + 1
        local question = { id = turn, from = from, to = to, pose = pose, till = till }
        questions[from], questions[to] = question, question
        return question
    end

    function self.question(playerId)
        return questions[playerId]
    end

    ---@return boolean ended false when it was over already
    function self.close(question)
        if questions[question.to] ~= question then
            return false
        end
        questions[question.from], questions[question.to] = nil, nil
        return true
    end

    --@ from may not ask to again before till
    function self.rest(from, to, till)
        refused[from] = refused[from] or {}
        refused[from][to] = till
    end

    function self.rests(from, to, now)
        local till = refused[from] and refused[from][to]
        if till and now >= till then
            refused[from][to] = nil
            till = nil
        end
        return till ~= nil
    end

    function self.forget(playerId)
        refused[playerId] = nil
        for from, list in pairs(refused) do
            list[playerId] = nil
            if next(list) == nil then
                refused[from] = nil
            end
        end
    end

    return self
end

return HoldBook
