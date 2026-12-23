StealBook = {}

--@ Reads the jobs of config/jobs. The server and the client read the same files and get the same numbers for jobs and points, so
--@ only numbers travel between them

local Things = RavenThings
local listOf, whole, percent = Things.listOf, Things.whole, Things.percent

local MOMENTS <const> = { "start", "work", "success", "failed", "stop" }
local ENDS <const> = { "success", "failed" }
local ALERTS <const> = { start = true, success = true, failed = true, stop = true }
local SHOWS <const> = { bar = true, prompt = true, none = true }
local TAKES <const> = { start = true, always = true, success = true, failed = true }
local SPAN_MOST <const> = 31536000
local DURATION_LEAST <const> = 300
local HOLD_MOST <const> = 60000
--@ A prop has its origin at its feet, the player is measured from the hips
local MODEL_RADIUS <const>, MODEL_HEIGHT <const> = 2.0, 0.8
local RADIUS <const> = 1.5
--@ Seconds a player rests after a job with models that names no cooldown for them
local MODEL_REST <const> = 60

local FIELDS <const> = {}
for _, name in ipairs({
    "name", "enable", "label", "models", "area", "blocks", "hideBlocked", "points", "object", "ped", "marker", "blip", "title",
    "radius", "height", "text", "working", "prompt", "hold", "holding", "show", "cancel", "controls", "jobs", "notJobs", "require", "open", "hide",
    "roam", "gone", "bucket", "police", "atOnce", "needs", "cooldown", "duration", "chance", "game", "act", "effects", "after",
    "gives", "pick", "bonus", "bonusMost", "onFail", "alert", "log",
}) do
    FIELDS[name] = true
end

--@ 600, { 300, 900 } or { minutes = 10 } as { least, most } in seconds
local function span(raw)
    local least, most
    if type(raw) == "table" and raw[1] ~= nil then
        least, most = whole(raw[1], 0, SPAN_MOST), whole(raw[2] or raw[1], 0, SPAN_MOST)
    elseif type(raw) == "table" then
        least = whole(Things.secondsOf(raw), 1, SPAN_MOST)
        most = least
    else
        least = whole(raw, 0, SPAN_MOST)
        most = least
    end
    return least and most and most >= least and { least, most } or nil
end

--@ vector3(...) or { coords = vector3(...), radius = 50.0 } or a list of them
local function readZones(raw, say, what, usual)
    if not raw then
        return nil
    end
    local list = type(raw) == "table" and (raw.coords or raw.x) and { raw } or type(raw) ~= "table" and { raw } or raw
    local out = {}
    for i, entry in ipairs(list) do
        local coords = type(entry) == "table" and entry.coords or entry
        local radius = type(entry) == "table" and entry.coords and tonumber(entry.radius) or usual
        if not coords or not radius or radius <= 0 then
            say("%s %d has to look like { coords = vector3(...), radius = 50.0 }", what, i)
        else
            out[#out + 1] = { coords = coords, radius = radius + 0.0 }
        end
    end
    return #out > 0 and out or nil
end

local function readPoints(raw, radius, say)
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        local own = type(entry) == "table" and entry.coords
        local coords = own or entry
        if type(coords) == "table" and not coords.x or coords == true then
            say("point %d has no coords", i)
        else
            out[#out + 1] = { index = #out + 1, coords = coords, heading = own and entry.heading, radius = own and tonumber(entry.radius) or radius }
        end
    end
    return out
end

--@ count = 2 or { 1, 3 }. The entry carries the most in count, so whether it fits is asked for the worst case
local function readThings(raw, say, what)
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        local function tell(text, ...)
            say(("%s %d "):format(what, i) .. text, ...)
        end
        local range = type(entry) == "table" and type(entry.count) == "table" and entry.count or nil
        local plain = entry
        if range then
            plain = {}
            for key, value in pairs(entry) do
                plain[key] = value
            end
            plain.count = range[2]
        end
        local thing = Things.thing(plain, tell)
        local least = thing and range and whole(range[1], 0) or nil
        if thing and range and (not least or least > thing.count) then
            tell("%s: count has to look like { 1, 3 }", thing.name)
        elseif thing then
            thing.least = least or thing.count
            thing.chance = entry.chance ~= nil and percent(entry.chance) or nil
            if entry.chance ~= nil and not thing.chance then
                tell("%s: chance has to be above 0 and at most 100", thing.name)
            end
            out[#out + 1] = thing
        end
    end
    return out
end

local function readNeeds(raw, say)
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        local need = Things.thing(entry, function(text, ...)
            say(("needs %d "):format(i) .. text, ...)
        end)
        if need then
            need.keep = entry.keep == true
            need.breaks = need.keep and percent(entry.breaks) or nil
            need.take = entry.take or "always"
            if not TAKES[need.take] then
                say("needs %d %s: take has to be \"start\", \"always\", \"success\" or \"failed\"", i, need.name)
                need.take = "always"
            end
            if entry.breaks ~= nil and not need.breaks then
                say("needs %d %s: breaks is a chance from 1 to 100 and needs keep = true", i, need.name)
            end
            out[#out + 1] = need
        end
    end
    return out
end

local function readCooldown(raw, name, say)
    raw = raw or {}
    if type(raw) ~= "table" or raw[1] ~= nil or raw.minutes or raw.hours or raw.seconds then
        --@ One time alone is the one of the place
        raw = { point = raw }
    end
    local group = raw.group
    if group ~= nil and (type(group) ~= "string" or not group:match("^[%w_%-]+$") or #group > 40) then
        say("cooldown.group has to be letters, numbers, _ and -, 40 at most")
        group = nil
    end
    local out = { group = group or name, onFail = raw.onFail ~= false, onCancel = raw.onCancel == true }
    for _, kind in ipairs({ "server", "point", "player" }) do
        if raw[kind] then
            out[kind] = span(raw[kind])
            if not out[kind] then
                say("cooldown.%s has to be seconds, { 300, 900 } or { minutes = 10 }", kind)
            elseif out[kind][2] == 0 then
                out[kind] = nil
            end
        end
    end
    return out
end

local function readPolice(raw, usual, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "table" and raw or { count = raw }
    local count = whole(raw.count, 0)
    if not count then
        return say("police has to be how many of them have to be there, or { count = 2, jobs = { \"police\" } }")
    end
    return count > 0 and { count = count, jobs = listOf(raw.jobs or usual) } or nil
end

local function readAlert(raw, usual, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "table" and raw or {}
    local out = { on = {}, chance = raw.chance == nil and 100 or percent(raw.chance), delay = math.max(0, tonumber(raw.delay) or 0),
        blur = math.max(0.0, (tonumber(raw.blur) or 0) + 0.0), jobs = listOf(raw.jobs or usual), blip = raw.blip, text = raw.text }
    if not out.chance then
        return say("alert.chance has to be above 0 and at most 100")
    end
    for _, moment in ipairs(listOf(raw.on or "start")) do
        if not ALERTS[moment] then
            say("alert.on has to be \"start\", \"success\", \"failed\" or \"stop\"")
        else
            out.on[moment] = true
        end
    end
    return out
end

---@param config table { Jobs, Acts, Effects, Duration, Police }
---@return table { jobs, problems, places, job(name) }
function StealBook.new(config)
    local self = { jobs = {}, problems = {}, places = 0 }
    local byName = {}
    local police = config.Police and config.Police.jobs or { "police" }

    local function read(raw, number)
        local where = type(raw) == "table" and type(raw.name) == "string" and "job " .. raw.name or "job " .. number
        local function say(text, ...)
            self.problems[#self.problems + 1] = where .. ": " .. (select("#", ...) > 0 and text:format(...) or text)
            return nil
        end
        if type(raw) ~= "table" or type(raw.name) ~= "string" or not raw.name:match("^[%w_%-]+$") or #raw.name > 40 then
            return say("needs a name of letters, numbers, _ and -, 40 at most")
        end
        if raw.enable == false then
            return nil
        end
        if byName[raw.name] then
            return say("there are two with this name, the second one is left out")
        end
        for field in pairs(raw) do
            if not FIELDS[field] then
                say("does not know %s", tostring(field))
            end
        end

        local models = {}
        for _, model in ipairs(listOf(raw.models)) do
            models[#models + 1] = model
        end
        local onModels = #models > 0
        local job = {
            name = raw.name, label = raw.label or raw.name, models = models, radius = tonumber(raw.radius) or onModels and MODEL_RADIUS or RADIUS,
            height = (tonumber(raw.height) or onModels and MODEL_HEIGHT or 0) + 0.0,
            area = readZones(raw.area, say, "area", 100.0), blocks = readZones(raw.blocks, say, "blocks", 50.0), hideBlocked = raw.hideBlocked == true,
            object = raw.object, ped = raw.ped, marker = raw.marker, blip = raw.blip, title = raw.title,
            text = raw.text, working = raw.working, prompt = type(raw.prompt) == "table" and raw.prompt or {},
            holding = raw.holding == true, cancel = raw.cancel ~= false, controls = raw.controls,
            jobs = raw.jobs, notJobs = raw.notJobs, require = raw.require, open = Things.readOpen(raw.open, say), hide = { closed = type(raw.hide) == "table" and raw.hide.closed == true },
            gone = raw.gone == true, bucket = raw.bucket, police = readPolice(raw.police, police, say),
            needs = readNeeds(raw.needs, say), cooldown = readCooldown(raw.cooldown, raw.name, say),
            gives = readThings(raw.gives, say, "gives"), bonus = readThings(raw.bonus, say, "bonus"), onFail = readThings(raw.onFail, say, "onFail"),
            alert = readAlert(raw.alert, police, say), log = raw.log ~= false,
        }
        job.points = readPoints(raw.points, job.radius, say)
        if #job.points == 0 and not onModels then
            return say("has no points and no models, so there is nothing to steal from")
        end
        if #job.points > 0 and onModels then
            return say("has points and models, write two jobs. cooldown.group lets them share a cooldown")
        end
        if onModels then
            for _, field in ipairs({ "object", "ped", "roam", "gone", "blip" }) do
                if raw[field] then
                    say("%s only works with points", field)
                end
            end
            job.gone, job.object, job.ped, job.blip = false, nil, nil, nil
            if not job.cooldown.player and not job.cooldown.server then
                job.cooldown.player = { MODEL_REST, MODEL_REST }
                say("the server does not see the props of the map, so a job with models needs cooldown.player. %d seconds are used", MODEL_REST)
            end
        end
        if not onModels then
            for _, field in ipairs({ "area", "blocks", "hideBlocked" }) do
                if raw[field] then
                    say("%s only works with models", field)
                end
            end
            job.area, job.blocks, job.hideBlocked = nil, nil, false
            if job.gone and not job.cooldown.point then
                say("gone needs a cooldown.point, the prop is away as long as that")
                job.gone = false
            end
        end
        job.roam = not onModels and Things.readRoam(raw.roam, job.points, say) or nil

        local duration = raw.duration == nil and config.Duration or raw.duration
        duration = type(duration) == "table" and duration or { duration, duration }
        job.duration = { whole(duration[1], DURATION_LEAST), whole(duration[2] or duration[1], DURATION_LEAST) }
        if not job.duration[1] or not job.duration[2] or job.duration[2] < job.duration[1] then
            say("duration has to be ms from %d, or { 4000, 8000 }", DURATION_LEAST)
            job.duration = { 5000, 5000 }
        end
        job.hold = raw.hold and whole(raw.hold, 1, HOLD_MOST) or nil
        if raw.hold and not job.hold then
            say("hold has to be the ms the key is held to start, up to %d", HOLD_MOST)
        end
        job.show = raw.show == nil and (config.Show or "bar") or raw.show or "none"
        if not SHOWS[job.show] then
            say("show has to be \"bar\", \"prompt\" or \"none\"")
            job.show = "bar"
        end
        job.chance = raw.chance == nil and 100 or percent(raw.chance)
        if not job.chance then
            say("chance has to be above 0 and at most 100")
            job.chance = 100
        end
        job.atOnce = raw.atOnce and whole(raw.atOnce, 1) or nil
        if raw.atOnce and not job.atOnce then
            say("atOnce has to be how many players can do it at the same time")
        end
        job.pick = raw.pick and whole(raw.pick, 1) or nil
        if raw.pick and not job.pick then
            say("pick has to be how many of gives the player gets")
        end
        job.bonusMost = raw.bonusMost and whole(raw.bonusMost, 1) or nil
        for _, thing in ipairs(job.gives) do
            if thing.chance and not job.pick then
                say("gives %s: a chance belongs in bonus, or with pick, where it is the weight", thing.name)
            end
        end
        for _, thing in ipairs(job.bonus) do
            if not thing.chance then
                say("bonus %s has no chance, 100 is used", thing.name)
                thing.chance = 100
            end
        end

        job.game = Things.readGame(raw.game, say)
        if job.game then
            job.game.last = job.game.options.at == "end"
            job.game.options.at = nil
            if job.holding then
                say("holding does not go together with a game, the game needs the keys")
                job.holding = false
            end
        end

        job.act = {}
        for _, act in ipairs(listOf(raw.act)) do
            job.act[#job.act + 1] = Things.named(act, config.Acts, say, "act")
        end
        job.effects = {}
        for _, moment in ipairs(MOMENTS) do
            job.effects[moment] = Things.named(raw.effects and raw.effects[moment], config.Effects, say, "effects." .. moment, true)
        end
        job.after = {}
        for _, moment in ipairs(ENDS) do
            local after = raw.after and raw.after[moment]
            if after then
                job.after[moment] = { duration = whole(after.duration or 2000, 100, 60000) or 2000, act = Things.named(after.act, config.Acts, say, "after." .. moment),
                    hurt = tonumber(after.hurt), ragdoll = tonumber(after.ragdoll) }
            end
        end

        if not job.cooldown.server and not job.cooldown.point and not job.cooldown.player and #job.gives + #job.bonus > 0 then
            say("has no cooldown, so it can be done without end")
        end
        return job
    end

    --@ The order of the files can differ between server and player, the order of the names can not
    local order = {}
    for number, raw in ipairs(config.Jobs or {}) do
        order[number] = { raw = raw, number = number, name = type(raw) == "table" and tostring(raw.name) or "" }
    end
    table.sort(order, function(a, b)
        if a.name == b.name then
            return a.number < b.number
        end
        return Things.before(a.name, b.name)
    end)
    for _, row in ipairs(order) do
        local job = read(row.raw, row.number)
        if job then
            job.index = #self.jobs + 1
            self.jobs[job.index], byName[job.name] = job, job
            self.places = self.places + #job.points
        end
    end
    for name, effect in pairs(config.Effects or {}) do
        Things.checkEffect(name, effect, function(text, ...)
            self.problems[#self.problems + 1] = text:format(...)
        end)
    end
    table.sort(self.problems, Things.before)

    ---@param name string
    function self.job(name)
        return byName[name]
    end

    return self
end

return StealBook
