BattleTape = {}

--@ A match for people outside of it. Everything is written down with its time and played later, so nobody learns where somebody is now.
--@ Now and then the whole match goes on the tape, from there on somebody new can follow. Times are in ms

local Tape = BattleTape

--@ How old the ways can be that somebody new still gets
local WAYS <const> = 2000
--@ Farther than that between two steps is no walking, in meters
local JUMP <const> = 15
--@ ms without a new step until somebody is gone
local GONE <const> = 1500

---@param delay integer how much later everything is played
---@param every integer between two times the whole match is written down
function Tape.new(delay, every)
    local self = {}
    --@ { at, row = { 0, code, ... }, whole = rows of the whole match, way = boolean }
    local list, head, tail = {}, 1, 0
    --@ The last one that was played, and the last whole match before it
    local played, base = 0, nil
    local written, over = nil, false

    local function push(entry)
        tail = tail + 1
        list[tail] = entry
    end

    ---@param code integer of Wire.TAPE
    function self.note(now, code, ...)
        if not over then
            push({ at = now, row = { 0, code, ... } })
        end
    end

    --@ Where everybody goes in the next moment. It is filled while that moment passes
    ---@return table row
    function self.way(now, code)
        local row = { 0, code }
        if not over then
            push({ at = now, row = row, way = true })
        end
        return row
    end

    ---@return boolean
    function self.wants(now)
        return not over and (not written or now - written >= every)
    end

    ---@param rows table[] { 0, code, ... }
    function self.whole(now, rows)
        if not over then
            written = now
            push({ at = now, whole = rows })
        end
    end

    --@ Nothing comes any more
    function self.finish()
        over = true
    end

    --@ How old an entry is for whoever watches
    local function aged(row, at, now)
        row[1] = math.max(0, now - delay - at)
        return row
    end

    --@ What is to be seen now, for everybody who watches already
    ---@return table[] rows { ms since then, code, ... }
    function self.due(now)
        local out = {}
        while played < tail and list[played + 1].at <= now - delay do
            played = played + 1
            local entry = list[played]
            if entry.whole then
                for i = head, played - 1 do
                    list[i] = nil
                end
                head, base = played, played
            else
                out[#out + 1] = aged(entry.row, entry.at, now)
            end
        end
        return out
    end

    --@ Everything somebody new needs to be where the others are
    ---@return table[]|nil rows nil while it is too early
    function self.start(now)
        if not base then
            return nil
        end
        local out = {}
        for _, row in ipairs(list[base].whole) do
            out[#out + 1] = aged(row, list[base].at, now)
        end
        for i = base + 1, played do
            local entry = list[i]
            if not entry.way or now - delay - entry.at <= WAYS then
                out[#out + 1] = aged(entry.row, entry.at, now)
            end
        end
        return out
    end

    --@ ms until there is something to see, 0 only once start has it
    ---@return integer
    function self.left(now)
        if base then
            return 0
        end
        for i = head, tail do
            if list[i].whole then
                return math.max(1, list[i].at + delay - now)
            end
        end
        return delay
    end

    ---@return boolean everything was played
    function self.done()
        return over and played == tail
    end

    ---@return integer entries it holds
    function self.size()
        return tail - head + 1
    end

    return self
end

--@ The way of one person on the screen of whoever watches, between the steps that arrived
function Tape.trail()
    local self = {}
    local steps = {}

    ---@param down boolean
    function self.add(at, x, y, z, h, down)
        local last = steps[#steps]
        if not last or at > last.at then
            steps[#steps + 1] = { at = at, x = x, y = y, z = z, h = h, down = down }
        end
    end

    ---@return number|nil x nil while they are nowhere
    ---@return number y, number z, number h, number speed in meters a second, boolean down
    function self.at(now)
        while steps[2] and steps[2].at <= now do
            table.remove(steps, 1)
        end
        local a, b = steps[1], steps[2]
        if not a or a.at > now or not b and now - a.at > GONE then
            return nil
        elseif not b or b.at - a.at > GONE then
            if b and now - a.at > GONE then
                return nil
            end
            return a.x, a.y, a.z, a.h, 0, a.down
        end
        local far = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        if far > JUMP then
            return a.x, a.y, a.z, a.h, 0, a.down
        end
        local part = (now - a.at) / (b.at - a.at)
        local turn = (b.h - a.h + 540) % 360 - 180
        return a.x + (b.x - a.x) * part, a.y + (b.y - a.y) * part, a.z + (b.z - a.z) * part, (a.h + turn * part) % 360, far / (b.at - a.at) * 1000, a.down
    end

    return self
end

return Tape
