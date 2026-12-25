AgencyPeople = {}

--@ The config as the server uses it, and who is here and in which agency. The job of the framework is the only truth: it is looked at when
--@ somebody joins, leaves or gets another job or duty, no matter who did it

local People = AgencyPeople

People.book = AgencyBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

local settings <const> = People.book.settings

--@ { [agency] = { label, duty, grades = { { grade, label }, ... }, known = { [grade] = true }, start, leave } } what the framework knows about them
local jobs = {}
--@ { [playerId] = { playerId, identifier, agency or nil, name, grade, duty } }, ids finds them by identifier, crews by agency
local here, ids, crews = {}, {}, {}
--@ { [playerId] = { by, byName, how, reason, why } } what raven_agency itself is doing with them right now
local doing = {}
local listeners = {}
--@ Numbers the window uses for members
local numbers, people, count = {}, {}, 0

for _, name in ipairs(settings.order) do
    crews[name] = {}
end

---@param name string "started", "stopped", "joined", "rank", "left", "here" or "gone"
function People.on(name, run)
    listeners[name] = listeners[name] or {}
    table.insert(listeners[name], run)
end

local function tell(name, ...)
    for _, run in ipairs(listeners[name] or {}) do
        run(...)
    end
end

--@ Goes up when the jobs were read again, so a window knows whether its ranks are old
People.revision = 0

--@ Reads the jobs of the framework again
function People.load()
    local found, missing = Config.FrameworkJobs(settings.order), {}
    jobs, People.revision = {}, People.revision + 1
    for _, name in ipairs(settings.order) do
        local job, agency = found[name], settings.agencies[name]
        if job and #job.grades > 0 then
            job.known = {}
            for _, entry in ipairs(job.grades) do
                job.known[entry.grade] = true
            end
            job.start = agency.start and job.known[agency.start] and agency.start or job.grades[1].grade
            if agency.start and not job.known[agency.start] then
                Console.warning("config", "%s has no grade %d, whoever joins starts with %d", name, agency.start, job.start)
            end
            job.leave = agency.leave
            if job.leave ~= settings.home and not Config.FrameworkHasJob(job.leave.job, job.leave.grade) then
                Console.warning("config", "%s: the job %s with the grade %d for whoever leaves does not exist, Config.Home is used", name, job.leave.job, job.leave.grade)
                job.leave = settings.home
            end
            jobs[name] = job
        else
            missing[#missing + 1] = name
        end
    end
    if #missing > 0 then
        Console.warning("config", "these agencies have no job on this server and are left out: %s", table.concat(missing, ", "))
    end
    if not Config.FrameworkHasJob(settings.home.job, settings.home.grade) then
        Console.error("config", "the job %s with the grade %d does not exist, nobody can leave an agency. See Config.Home", settings.home.job, settings.home.grade)
    end
end

--@ Whether anything here depends on a job
---@return boolean
function People.needs(job)
    for name, agency in pairs(settings.agencies) do
        if job == name or job == agency.leave.job then
            return true
        end
    end
    return job == settings.home.job
end

--@ An agency that exists, by the name of its job
---@return table|nil agency of the config, table|nil job of the framework
function People.agency(name)
    if name and jobs[name] then
        return settings.agencies[name], jobs[name]
    end
end

---@return string
function People.label(name)
    local agency, job = People.agency(name)
    return agency and (agency.label or job.label) or tostring(name)
end

---@return string
function People.gradeLabel(name, grade)
    local _, job = People.agency(name)
    for _, entry in ipairs(job and job.grades or {}) do
        if entry.grade == grade then
            return entry.label
        end
    end
    return tostring(grade)
end

---@return table|nil
function People.of(playerId)
    return playerId and here[playerId] or nil
end

---@return table|nil
function People.find(identifier)
    return here[ids[identifier]]
end

--@ Everybody of an agency who is here
---@return table<integer, table>
function People.crew(agency)
    return crews[agency] or {}
end

---@return boolean
function People.may(playerId, right)
    local person = here[playerId]
    local agency = person and People.agency(person.agency)
    return agency ~= nil and AgencyRules.has(agency, person.grade, right)
end

--@ The number of a character for the window
---@return integer
function People.number(identifier)
    if not numbers[identifier] then
        count = count + 1
        numbers[identifier], people[count] = count, identifier
    end
    return numbers[identifier]
end

---@return string|nil identifier
function People.who(number)
    return people[math.tointeger(number) or 0]
end

local function forget(person)
    here[person.playerId] = nil
    if ids[person.identifier] == person.playerId then
        ids[person.identifier] = nil
    end
    if person.agency then
        crews[person.agency][person.playerId] = nil
    end
end

--@ Their job or duty may be another one now
function People.look(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    local before = here[playerId]
    if before and before.identifier ~= player.identifier then
        People.leave(playerId)
        before = nil
    end
    local agency, act = People.agency(player.job) and player.job or nil, doing[playerId] or {}
    local now = {
        playerId = playerId, identifier = player.identifier, agency = agency, grade = agency and player.grade, duty = agency and player.duty or false,
        name = agency and AgencyBook.line(player.name(), 60) or nil,
        --@ They were in an agency since they are here, so what they ask for may only be late
        ever = agency ~= nil or before ~= nil and before.ever,
    }
    here[playerId], ids[now.identifier] = now, playerId
    if before and before.agency and before.agency ~= agency then
        crews[before.agency][playerId] = nil
        tell("stopped", before.identifier, "left")
        tell("left", before, { by = act.by, byName = act.byName, how = act.how or "changed", reason = act.reason })
    end
    if agency then
        crews[agency][playerId] = now
        if before and before.agency ~= agency then
            tell("joined", now, act)
        elseif before and before.grade ~= now.grade then
            tell("rank", now, before.grade, act)
        elseif not before then
            tell("here", now)
        end
        if now.duty then
            tell("started", now)
        else
            tell("stopped", now.identifier, act.why or "off")
        end
    end
end

--@ They leave the game. They are still in memory when the framework says so
function People.leave(playerId)
    local person = here[playerId]
    doing[playerId] = nil
    if not person then
        return
    end
    tell("stopped", person.identifier, "gone")
    forget(person)
    if person.agency then
        tell("gone", person)
    end
end

--@ Changes a player in the framework, and whoever hears of it knows who did it
---@param act table { by, byName, how, reason, why }
function People.act(playerId, act, run)
    doing[playerId] = act
    local ok, result = pcall(run)
    doing[playerId] = nil
    if not ok then
        error(result, 0)
    end
    return result
end

---@return table<integer, table>
function People.all()
    return here
end

return People
