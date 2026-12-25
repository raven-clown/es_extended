BattleFlow = {}

--@ The clock of a match: which phase it is in, for how long, and what the score is. Every time is in ms

local Flow = BattleFlow

Flow.PHASE = { base = 1, intro = 2, fight = 3, result = 4, field = 5, final = 6, over = 7 }
local PHASE <const> = Flow.PHASE

--@ How a round or a match ended
Flow.HOW = { out = 1, time = 2, health = 3, draw = 4, left = 5, gave = 6, council = 7 }

---@param terms table from BattleRules.read
---@param settings table from BattleSettings.read
function Flow.new(terms, settings)
    local self = {
        phase = PHASE.base, round = 0, need = terms.need, score = { 0, 0 }, rounds = {}, draws = 0,
        since = 0, till = 0, given = 0, paused = false, winner = nil, walkover = false, rated = 0,
    }
    local last <const> = {
        [PHASE.base] = terms.base * 1000, [PHASE.intro] = settings.round.intro * 1000, [PHASE.fight] = terms.time * 1000,
        [PHASE.result] = settings.round.result * 1000, [PHASE.field] = terms.field * 1000,
        [PHASE.final] = terms.final * 1000,
    }

    local function enter(phase, now)
        self.phase, self.since, self.till, self.given = phase, now, now + (last[phase] or 0), 0
        if phase == PHASE.intro then
            self.round = self.round + 1
        end
        return phase
    end

    local function decided()
        return self.score[1] >= self.need or self.score[2] >= self.need or self.draws > settings.round.replays
    end

    --@ The phase after this one. Whatever has no time is left out
    local function following(now)
        if self.phase == PHASE.base then
            return enter(PHASE.intro, now)
        elseif self.phase == PHASE.intro then
            return enter(PHASE.fight, now)
        elseif self.phase == PHASE.result then
            if self.winner then
                return enter(PHASE.final, now)
            elseif last[PHASE.field] > 0 then
                return enter(PHASE.field, now)
            end
            return enter(PHASE.base, now)
        elseif self.phase == PHASE.field then
            return enter(PHASE.base, now)
        elseif self.phase == PHASE.final then
            return enter(PHASE.over, now)
        end
    end

    function self.begin(now)
        return enter(PHASE.base, now)
    end

    ---@return integer|string|nil change the new phase, "time" when a round has to be decided, "resumed" after a pause
    function self.step(now)
        if self.paused then
            if not self.resumes or now < self.resumes then
                return nil
            end
            self.paused, self.resumes, self.till = false, nil, now + self.rest
            self.since = now
            return "resumed"
        end
        if self.phase == PHASE.over or now < self.till then
            return nil
        end
        if self.phase == PHASE.fight then
            return "time"
        end
        return following(now)
    end

    --@ A round is over
    ---@param side integer 1, 2 or 0 for a draw
    ---@param how integer one of Flow.HOW
    ---@return boolean false when no round is running
    function self.finish(side, how, now)
        if self.phase ~= PHASE.fight then
            return false
        end
        local seconds = math.max(0, math.floor((last[PHASE.fight] + self.given - self.left(now)) / 1000 + 0.5))
        self.rounds[#self.rounds + 1] = { winner = side, how = how, seconds = seconds }
        if side == 0 then
            self.draws = self.draws + 1
        else
            self.score[side] = self.score[side] + 1
        end
        if decided() then
            local a, b = self.score[1], self.score[2]
            self.winner = a > b and 1 or b > a and 2 or 0
        end
        self.paused, self.resumes = false, nil
        enter(PHASE.result, now)
        return true
    end

    --@ One side is gone and did not come back
    function self.walk(side, now)
        if self.winner or self.phase == PHASE.over then
            return false
        end
        self.winner, self.walkover, self.paused, self.resumes = side, true, false, nil
        enter(PHASE.result, now)
        return true
    end

    --@ Everybody is ready, a break is over early
    function self.skip(now)
        if self.paused or self.phase ~= PHASE.base and self.phase ~= PHASE.field and self.phase ~= PHASE.final then
            return false
        end
        self.till = now
        return true
    end

    ---@return integer ms the phase still has
    function self.left(now)
        if self.paused then
            return self.rest
        end
        return math.max(0, self.till - now)
    end

    function self.pause(now)
        if self.phase == PHASE.over then
            return false
        elseif self.paused then
            --@ Again while it was about to go on
            local waits = self.resumes ~= nil
            self.resumes = nil
            return waits
        end
        self.rest, self.paused = math.max(0, self.till - now), true
        return true
    end

    function self.resume(now)
        if not self.paused or self.resumes then
            return false
        end
        self.resumes = now + settings.round.resume * 1000
        return true
    end

    --@ Nobody can be hurt outside of this
    function self.fighting()
        return self.phase == PHASE.fight and not self.paused
    end

    --@ The next round decides the match for both
    function self.deciding()
        return self.score[1] == self.need - 1 and self.score[2] == self.need - 1
    end

    --@ The council gives or takes time. A few seconds always stay
    ---@return integer|nil ms that were really added
    function self.time(ms, now)
        if self.phase == PHASE.over or self.phase == PHASE.result or self.phase == PHASE.intro then
            return nil
        end
        local left = self.left(now)
        local added = math.max(math.min(left, 5000), math.min(3600000, left + ms)) - left
        if self.paused then
            self.rest = left + added
        else
            self.till = self.till + added
        end
        self.given = self.given + added
        return added
    end

    --@ Another score. The match never ends with it, a round has to
    ---@return boolean
    function self.rate(a, b)
        if self.winner or self.phase == PHASE.over or a < 0 or b < 0 or a >= self.need or b >= self.need then
            return false
        end
        self.score[1], self.score[2] = a, b
        --@ Rounds up to here are in it, playing one of them again does not change it
        self.rated = #self.rounds
        return true
    end

    --@ The round that runs, or the one that just ended, is played again
    ---@return integer|nil round whose number is free again
    function self.replay(now)
        local ended = self.phase == PHASE.result or self.phase == PHASE.field
        if self.winner or not ended and self.phase ~= PHASE.intro and self.phase ~= PHASE.fight then
            return nil
        end
        if ended then
            local round = table.remove(self.rounds)
            if round and round.winner == 0 then
                self.draws = self.draws - 1
            elseif round and #self.rounds >= self.rated then
                self.score[round.winner] = math.max(0, self.score[round.winner] - 1)
            end
            self.rated = math.min(self.rated, #self.rounds)
        end
        local number = self.round
        self.round, self.paused, self.resumes = number - 1, false, nil
        enter(PHASE.base, now)
        return number
    end

    --@ Longer than the config says, for the big screens that come first
    function self.extend(ms)
        self.till = self.till + ms
    end

    return self
end

return Flow
