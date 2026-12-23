StealRules = {}

--@ The rules of a theft: where it is allowed, which place is which, what comes out and which cooldowns begin

local Rules = StealRules
local Things = RavenThings
local CELL <const> = 4.0
local EDGE <const> = 20000

--@ The numbers of the ends of a theft on the wire. 0 is the start
Rules.ENDS = { "success", "failed", "stop" }

---@return boolean
function Rules.finite(coords)
    for _, axis in ipairs({ "x", "y", "z" }) do
        local value = coords[axis]
        if type(value) ~= "number" or value ~= value or value > EDGE or value < -EDGE then
            return false
        end
    end
    return true
end

local function gap(a, b)
    return ((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) ^ 0.5
end

local function within(zones, coords)
    for i = 1, #zones do
        if gap(zones[i].coords, coords) <= zones[i].radius then
            return true
        end
    end
    return false
end

--@ Whether the job can be done at these coords
function Rules.inside(job, coords)
    return (not job.area or within(job.area, coords)) and not (job.blocks and within(job.blocks, coords))
end

function Rules.mayJob(job, name, grade)
    if job.notJobs and Things.jobOk(job.notJobs, name, grade) then
        return false
    end
    return Things.jobOk(job.jobs, name, grade)
end

--@ Places by where they are. The same prop is never at exactly the same coords for two players, so the closest one within reach
--@ is meant. Every cell holds few of them, so finding one does not get slower with thousands
function Rules.atlas(reach)
    local self = {}
    local cells = {}

    local function key(x, y)
        return x .. ":" .. y
    end

    local function cellOf(coords)
        return math.floor(coords.x / CELL), math.floor(coords.y / CELL)
    end

    ---@return string|nil id The place that is known here
    function self.find(coords)
        local cx, cy = cellOf(coords)
        local best, least
        for x = cx - 1, cx + 1 do
            for y = cy - 1, cy + 1 do
                for id, at in pairs(cells[key(x, y)] or {}) do
                    local far = gap(at, coords)
                    if far <= reach and (not least or far < least) then
                        best, least = id, far
                    end
                end
            end
        end
        return best
    end

    function self.add(id, coords)
        local cell = key(cellOf(coords))
        cells[cell] = cells[cell] or {}
        cells[cell][id] = coords
    end

    function self.drop(id, coords)
        local cell = key(cellOf(coords))
        if cells[cell] then
            cells[cell][id] = nil
            if not next(cells[cell]) then
                cells[cell] = nil
            end
        end
    end

    return self
end

--@ The name of a place, the same after a restart
function Rules.nameOf(coords)
    return ("%d:%d:%d"):format(math.floor(coords.x * 10 + 0.5), math.floor(coords.y * 10 + 0.5), math.floor(coords.z * 10 + 0.5))
end

function Rules.coordsOf(name)
    local x, y, z = tostring(name):match("^(%-?%d+):(%-?%d+):(%-?%d+)$")
    return x and { x = tonumber(x) / 10, y = tonumber(y) / 10, z = tonumber(z) / 10 } or nil
end

---@param random fun(): number From 0 to 1, never 1
function Rules.between(range, random)
    return range[1] + math.floor(random() * (range[2] - range[1] + 1))
end

--@ The cooldowns that begin: { kind = seconds }
---@param ending "success" | "failed" | "stop"
function Rules.cools(job, ending, random)
    local rule, out = job.cooldown, {}
    if ending == "failed" and not rule.onFail or ending == "stop" and not rule.onCancel then
        return out
    end
    for _, kind in ipairs({ "server", "point", "player" }) do
        if rule[kind] then
            out[kind] = Rules.between(rule[kind], random)
        end
    end
    return out
end

local function amount(thing, random)
    local out = {}
    for key, value in pairs(thing) do
        out[key] = value
    end
    out.count = Rules.between({ thing.least, thing.count }, random)
    return out
end

--@ pick of the list, each one at most once. chance is how likely one is next to the others
local function choose(list, pick, random)
    local left, out = {}, {}
    for i = 1, #list do
        left[i] = list[i]
    end
    for _ = 1, math.min(pick, #left) do
        local sum = 0
        for i = 1, #left do
            sum = sum + (left[i].chance or 100)
        end
        local mark, at = random() * sum, #left
        for i = 1, #left do
            mark = mark - (left[i].chance or 100)
            if mark < 0 then
                at = i
                break
            end
        end
        out[#out + 1] = table.remove(left, at)
    end
    return out
end

--@ What comes out. The main things first, a bonus only when the theft worked
---@return table main, table bonus
function Rules.loot(job, ending, random)
    local main, bonus = {}, {}
    for _, thing in ipairs(ending == "failed" and job.onFail or job.pick and choose(job.gives, job.pick, random) or job.gives) do
        if ending ~= "failed" or not thing.chance or random() * 100 < thing.chance then
            main[#main + 1] = amount(thing, random)
        end
    end
    for _, thing in ipairs(ending == "success" and job.bonus or {}) do
        if #bonus < (job.bonusMost or math.huge) and random() * 100 < thing.chance then
            bonus[#bonus + 1] = amount(thing, random)
        end
    end
    local function real(list)
        local out = {}
        for i = 1, #list do
            if list[i].count > 0 then
                out[#out + 1] = list[i]
            end
        end
        return out
    end
    return real(main), real(bonus)
end

--@ What leaves the bag at a moment: "start", or how the theft ended
function Rules.takes(job, moment, random)
    local out = {}
    for _, need in ipairs(job.needs) do
        local take
        if need.keep then
            take = moment ~= "start" and moment ~= "stop" and need.breaks ~= nil and random() * 100 < need.breaks
        elseif moment == "start" then
            take = need.take == "start"
        else
            take = moment ~= "stop" and (need.take == "always" or need.take == moment)
        end
        if take then
            out[#out + 1] = need
        end
    end
    return out
end

--@ The first thing that is missing, nil when everything is there. started = true leaves out what was taken at the start
---@return table|nil need
function Rules.missing(job, held, started)
    local sum = {}
    for _, need in ipairs(job.needs) do
        if not (started and need.take == "start" and not need.keep) then
            local id = need.kind .. ":" .. need.name
            sum[id] = (sum[id] or 0) + need.count
            if held(need.kind, need.name) < sum[id] then
                return need, sum[id] - held(need.kind, need.name)
            end
        end
    end
    return nil
end

--@ Whether the main things have room. With pick it is asked for the worst that can come: the heaviest ones together, and the
--@ most of one thing
---@return string|nil code, string|nil name
function Rules.room(job, held, room)
    local own = {}
    for _, need in ipairs(job.needs) do
        if not need.keep and (need.take == "always" or need.take == "success") then
            own[#own + 1] = need
        end
    end
    if not job.pick or job.pick >= #job.gives then
        return Things.fits(own, job.gives, held, room)
    end
    local heavy, weights, same = {}, {}, {}
    for i, thing in ipairs(job.gives) do
        local item = thing.kind == "item" and room.item(thing.name)
        heavy[i], weights[thing] = thing, (item and item.weight or 0) * thing.count
        local id = thing.kind .. ":" .. thing.name
        same[id] = same[id] or {}
        table.insert(same[id], thing)
    end
    local function worst(list, value)
        table.sort(list, function(a, b)
            return value(a) > value(b)
        end)
        return Things.fits(own, table.move(list, 1, math.min(job.pick, #list), 1, {}), held, room)
    end
    local code, name = worst(heavy, function(thing)
        return weights[thing]
    end)
    if code then
        return code, name
    end
    for _, thing in ipairs(job.gives) do
        code, name = worst(same[thing.kind .. ":" .. thing.name], function(other)
            return other.count
        end)
        if code then
            return code, name
        end
    end
    return nil
end

--@ 65 is 1:05, 3725 is 1:02:05
function Rules.clock(seconds)
    seconds = math.max(0, math.floor(seconds))
    local hours, minutes = seconds // 3600, seconds % 3600 // 60
    if hours > 0 then
        return ("%d:%02d:%02d"):format(hours, minutes, seconds % 60)
    end
    return ("%d:%02d"):format(minutes, seconds % 60)
end

return StealRules
