BattlePlay = {}

--@ The best moment of a match. Where everybody stands is written down all the time and forgotten after a few seconds. What was worth
--@ more than the best one of the round is kept, with the way of everybody who was near. Times are in ms, people are their places

local Play = BattlePlay

--@ What a moment is worth
local KILL <const>, REVIVE <const>, CLOSER <const>, CLUTCH <const> = 10, 6, 4, 9

---@param settings table { within, lead, tail, people, near } within, lead and tail in ms, near in meters
function Play.new(settings)
    local self = {}
    --@ A ring of the last seconds. Its tables are used again
    local frames, head, count = {}, 0, 0
    local length = settings.within + settings.lead + settings.tail + 1000
    --@ { [place] = { { at, kind, other, weapon }, ... } } of the last seconds, the moment that is still going on, and the best one of each round
    local deeds, open, best, round = {}, nil, {}, 0

    local function oldest()
        return frames[(head - count) % #frames + 1]
    end

    ---@param now integer
    ---@param fill fun(out: table): integer puts place, x, y, z and heading of everybody into a flat list, answers how many numbers. Whoever is down has Play.DOWN on top of the heading
    function self.frame(now, fill)
        while count > 0 and now - oldest().at > length do
            count = count - 1
        end
        if count == #frames then
            --@ Grows until the time it has to hold fits. The oldest one has to stay the first behind the head
            table.insert(frames, head + 1, { list = {} })
        end
        head = head % #frames + 1
        count = count + 1
        local frame = frames[head]
        frame.at, frame.count = now, fill(frame.list)
    end

    local function each(from, till, run)
        for i = count, 1, -1 do
            local frame = frames[(head - i) % #frames + 1]
            if frame.at >= from and frame.at <= till then
                run(frame)
            end
        end
    end

    local function placeOf(frame, place)
        for i = 1, frame.count, 5 do
            if frame.list[i] == place then
                return i
            end
        end
    end

    --@ Who is in it: whom it is about, everybody something was done to, and who stood nearest
    local function cast(moment)
        local has, out, near = {}, {}, {}
        local function add(place)
            if place and not has[place] and #out < settings.people then
                has[place], out[#out + 1] = true, place
            end
        end
        add(moment.who)
        for _, deed in ipairs(moment.deeds) do
            add(deed.other)
        end
        each(moment.from, moment.till, function(frame)
            local me = placeOf(frame, moment.who)
            for i = 1, me and frame.count or 0, 5 do
                local place = frame.list[i]
                local far = math.sqrt((frame.list[i + 1] - frame.list[me + 1]) ^ 2 + (frame.list[i + 2] - frame.list[me + 2]) ^ 2)
                if not has[place] and far <= settings.near and (not near[place] or far < near[place]) then
                    near[place] = far
                end
            end
        end)
        local order = {}
        for place in pairs(near) do
            order[#order + 1] = place
        end
        table.sort(order, function(a, b)
            return near[a] ~= near[b] and near[a] < near[b] or near[a] == near[b] and a < b
        end)
        for _, place in ipairs(order) do
            add(place)
        end
        return out
    end

    --@ Everything of it is copied, the ring goes on
    local function keep(moment)
        local steps, places = {}, cast(moment)
        local ways = {}
        for i in ipairs(places) do
            ways[i] = {}
        end
        each(moment.from, moment.till, function(frame)
            steps[#steps + 1] = frame.at - moment.from
            for i, place in ipairs(places) do
                local at, way = placeOf(frame, place), ways[i]
                local n = #way
                for k = 1, 4 do
                    --@ Nowhere: they were not there yet, or not any more
                    way[n + k] = at and frame.list[at + k] or false
                end
            end
        end)
        if #steps < 2 then
            return
        end
        local out = {}
        for i, deed in ipairs(moment.deeds) do
            out[i] = { at = deed.at - moment.from, kind = deed.kind, place = deed.other, weapon = deed.weapon }
        end
        best[moment.round] = { round = moment.round, who = moment.who, worth = moment.worth, span = moment.span, length = steps[#steps], steps = steps, places = places, ways = ways, deeds = out, clutch = moment.clutch }
    end

    local function close()
        local moment = open
        open = nil
        if moment and (not best[moment.round] or moment.worth > best[moment.round].worth) then
            keep(moment)
        end
    end

    local function worthOf(list)
        local worth = 0
        for _, deed in ipairs(list) do
            worth = worth + (deed.kind == Play.KIND.kill and KILL or REVIVE)
        end
        return worth
    end

    --@ Somebody did something. Everything they did in the last seconds belongs together
    ---@param kind integer of Play.KIND
    ---@param other integer place of whom it was done to
    ---@param weapon integer|nil
    function self.deed(now, who, kind, other, weapon)
        local list = deeds[who] or {}
        deeds[who] = list
        list[#list + 1] = { at = now, kind = kind, other = other, weapon = weapon }
        while now - list[1].at > settings.within do
            table.remove(list, 1)
        end
        local worth = worthOf(list)
        local before = open or best[round]
        if open and open.who == who or not before or worth > before.worth then
            if open and open.who ~= who then
                close()
            end
            open = {
                round = round, who = who, worth = worth, from = list[1].at - settings.lead, till = now + settings.tail, span = now - list[1].at, deeds = table.move(list, 1, #list, 1, {}),
            }
        end
    end

    ---@param number integer
    function self.start(number)
        close()
        round, deeds = number, {}
        best[number] = nil
    end

    --@ The moment is over a little after the last thing that happened in it
    function self.step(now)
        if open and now >= open.till then
            close()
        end
    end

    --@ The round is over
    ---@param closer integer|nil place of who ended it
    ---@param clutch integer|nil place of who won it alone
    function self.finish(now, closer, clutch)
        if closer and deeds[closer] and #deeds[closer] > 0 then
            local list = deeds[closer]
            local worth = worthOf(list) + CLOSER + (clutch == closer and CLUTCH or 0)
            local before = open or best[round]
            if now - list[#list].at <= settings.tail and (not before or worth > before.worth or open and open.who == closer) then
                open = {
                    round = round, who = closer, worth = worth, from = list[1].at - settings.lead, till = list[#list].at + settings.tail, span = list[#list].at - list[1].at,
                    deeds = table.move(list, 1, #list, 1, {}), clutch = clutch == closer or nil,
                }
            end
        end
        close()
    end

    function self.takeBack(number)
        best[number], deeds, open = nil, {}, nil
    end

    ---@return table|nil { round, who, worth, span = ms from the first to the last deed, length = ms, steps = { ms, ... }, places, ways = { { x, y, z, h, ... }, ... }, deeds = { { at, kind, place, weapon } }, clutch }
    function self.best()
        local out = nil
        for _, moment in pairs(best) do
            if not out or moment.worth > out.worth or moment.worth == out.worth and moment.round > out.round then
                out = moment
            end
        end
        return out
    end

    return self
end

Play.KIND = { kill = 1, revive = 2 }
--@ On top of the heading of somebody who lies on the ground
Play.DOWN = 1000

--@ Way of one person as whole numbers from a middle point: centimeters, and degrees
---@param way any[] x, y, z, h of each step, false where they were not there
---@param middle table { x, y, z }
---@return integer[] with false where nothing is
function Play.pack(way, middle)
    local out = {}
    for i = 1, #way, 4 do
        if way[i] then
            out[i], out[i + 1] = math.floor((way[i] - middle.x) * 100 + 0.5), math.floor((way[i + 1] - middle.y) * 100 + 0.5)
            out[i + 2], out[i + 3] = math.floor((way[i + 2] - middle.z) * 100 + 0.5), math.floor(way[i + 3] % Play.DOWN + 0.5) % 360 + (way[i + 3] >= Play.DOWN and Play.DOWN or 0)
        else
            out[i], out[i + 1], out[i + 2], out[i + 3] = false, false, false, false
        end
    end
    return out
end

--@ Where somebody was at a time, between the two steps next to it
---@param steps integer[]
---@param way any[] from Play.pack
---@return number|nil x, number y, number z, number h, number speed meters a second, boolean down
function Play.at(steps, way, middle, ms)
    local i = 1
    while i < #steps - 1 and steps[i + 1] <= ms do
        i = i + 1
    end
    local a, b = (i - 1) * 4, math.min(i, #steps - 1) * 4
    if not way[a + 1] or not way[b + 1] then
        a = way[a + 1] and a or b
        if not way[a + 1] then
            return nil
        end
        b = a
    end
    local long = steps[i + 1] - steps[i]
    local part = long > 0 and math.max(0, math.min(1, (ms - steps[i]) / long)) or 0
    local function mix(k)
        return way[a + k] + (way[b + k] - way[a + k]) * part
    end
    local from = way[a + 4] % Play.DOWN
    local turn = (way[b + 4] % Play.DOWN - from + 540) % 360 - 180
    local far = math.sqrt((way[b + 1] - way[a + 1]) ^ 2 + (way[b + 2] - way[a + 2]) ^ 2) / 100
    return middle.x + mix(1) / 100, middle.y + mix(2) / 100, middle.z + mix(3) / 100, (from + turn * part) % 360, long > 0 and far / long * 1000 or 0, way[(part < 0.5 and a or b) + 4] >= Play.DOWN
end

return Play
