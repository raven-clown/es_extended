AgencyJobs = {}

--@ Changes the job of somebody, whether they are in the game, away, or on their way in or out.
--@ Here: in the memory of the framework, checked in the same moment. Away: in their row, while the framework holds them back, so nobody is
--@ loaded with the old job, and only when the row still says what was checked. In between: it is waited for until it is one of the two

local Jobs, People, History, Rules = AgencyJobs, AgencyPeople, AgencyHistory, AgencyRules

local settings <const>, features <const> = People.book.settings, People.book.features

--@ ms somebody is waited for who joins or leaves
local WAIT <const> = 15000
--@ ms a character is held. Longer than the database is waited for, so a late write never meets somebody who is loading
local HOLD <const> = 45000
local TOLD <const> = { joined = "Joined", rank = "Rank", kicked = "Kicked", quit = "Left", changed = "Left" }

local locks <const> = RavenLocks.new()

--@ They are away. Returns nil when somebody else has to be waited for
---@return boolean|nil done, string|nil why
local function away(identifier, token, choose, act)
    local ok, row = pcall(Config.DatabaseMember, identifier)
    if not ok then
        return false, "not_now"
    elseif not row then
        return false, "nobody"
    end
    local job, grade = choose(row)
    if not job then
        return false, grade
    elseif not Config.FrameworkRenew(identifier, token, HOLD) then
        return nil
    end
    local told = false
    local function tell()
        if told then
            return
        end
        told = true
        local agency = People.agency(job) and job or nil
        local name = AgencyBook.line(row.name, 60)
        local person = { identifier = identifier, agency = agency, grade = grade, name = name }
        if row.job ~= job then
            if People.agency(row.job) then
                Jobs.left({ identifier = identifier, agency = row.job, grade = row.grade, name = name }, act)
            end
            if agency then
                Jobs.joined(person, act)
            end
        elseif agency then
            Jobs.ranked(person, row.grade, act)
        end
    end
    local wrote, changed = pcall(Config.DatabaseJob, identifier, row, job, grade, function(changed)
        --@ Written after everybody stopped waiting. Whoever came in with something else keeps that
        local player = Config.FrameworkPlayerOf(identifier)
        if changed and (not player or player.job == job and player.grade == grade) then
            tell()
        end
    end)
    if not wrote then
        --@ Maybe it was written and only the answer got lost. The hold is left to run out, until then nobody can load the old row
        local read, now = pcall(Config.DatabaseMember, identifier)
        if not read or not now or now.job ~= job or now.grade ~= grade then
            return false, "not_now", true
        end
    elseif not changed then
        return nil
    end
    tell()
    return true
end

--@ Waits until it is done or can not be done
---@param identifier string
---@param choose fun(state: table): string|nil, any gets { identifier, job, grade, name } as they are now and answers the new job and grade, or
--- nil and why not. Nothing happens between its answer and the change
---@param act table { by, byName, how, reason } who does it
---@return boolean done, string|nil why
local function change(identifier, choose, act)
    local till = GetGameTimer() + WAIT
    while true do
        local player = Config.FrameworkPlayerOf(identifier)
        if player then
            --@ They may have come in this moment. Only who is known can be seen leaving
            People.look(player.source)
            local job, grade = choose({ identifier = identifier, job = player.job, grade = player.grade, playerId = player.source })
            if not job then
                return false, grade
            end
            People.act(player.source, act, function()
                player.setJob(job, grade)
            end)
            local now = Config.FrameworkPlayer(player.source)
            if not now or now.job ~= job or now.grade ~= grade then
                return false, "not_now"
            end
            Config.FrameworkSave(player.source)
            return true
        end
        local token = Config.FrameworkHold(identifier, HOLD)
        if type(token) == "number" then
            local ok, done, why, keep = pcall(away, identifier, token, choose, act)
            if not (ok and keep) then
                Config.FrameworkRelease(identifier, token)
            end
            if not ok then
                error(done, 0)
            elseif done ~= nil then
                return done, why
            end
        elseif token == "bad" then
            return false, "nobody"
        end
        if GetGameTimer() >= till then
            return false, "not_now"
        end
        Wait(100)
    end
end

---@param identifier string
---@return boolean done, string|nil why
function Jobs.change(identifier, choose, act)
    return locks.run({ identifier }, change, identifier, choose, act)
end

--@ Whoever does something, as they are at this moment. nil when they are not here
---@return table|nil { identifier, name, job, grade }
local function actor(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    return player and { identifier = player.identifier, name = AgencyBook.line(player.name(), 60), job = player.job, grade = player.grade }
end

local function doer(playerId, how, reason)
    local who = actor(playerId)
    return { by = who and who.identifier, byName = who and who.name, how = how, reason = reason }
end

---@param by integer|nil the player who does it, nil for a script
---@return boolean done, string|nil why
function Jobs.rank(by, agencyName, identifier, grade)
    local agency, job = People.agency(agencyName)
    grade = math.tointeger(tonumber(grade))
    if not agency then
        return false, "no_agency"
    elseif not features.rank and by then
        return false, "not_now"
    end
    return Jobs.change(identifier, function(state)
        local ok, why = Rules.rank(agency, job.known, actor(by), state, grade, by == nil)
        if not ok then
            return nil, why
        end
        return agency.name, grade
    end, doer(by))
end

--@ A reason that says something, or nil
---@return string|nil
function Jobs.reason(text)
    text = AgencyBook.line(text, settings.kick.most)
    return (utf8.len(text) or 0) >= settings.kick.least and text or nil
end

---@return boolean done, string|nil why
function Jobs.kick(by, agencyName, identifier, reason)
    local agency, job = People.agency(agencyName)
    if not agency then
        return false, "no_agency"
    elseif not features.kick and by then
        return false, "not_now"
    end
    reason = Jobs.reason(reason)
    if by and not reason then
        return false, "no_reason"
    end
    return Jobs.change(identifier, function(state)
        local ok, why = Rules.kick(agency, actor(by), state, by == nil)
        if not ok then
            return nil, why
        end
        return job.leave.job, job.leave.grade
    end, doer(by, "kicked", reason or ""))
end

---@param script boolean|nil a script does it, also while the feature is off
---@return boolean done, string|nil why
function Jobs.quit(playerId, script)
    local person = People.of(playerId)
    local agency, job = People.agency(person and person.agency)
    if not agency then
        return false, "no_agency"
    elseif not features.quit and not script then
        return false, "not_now"
    end
    return Jobs.change(person.identifier, function(state)
        if state.job ~= agency.name then
            return nil, "no_agency"
        end
        return job.leave.job, job.leave.grade
    end, doer(playerId, "quit"))
end

--@ What comes after it, the same for somebody who is here and somebody who is away

local function log(kind, person, act, line)
    line.by, line.byName, line.about, line.aboutName = act.by, act.byName, person.identifier, person.name
    History.add(kind, person.agency, line)
    local rank = People.gradeLabel(person.agency, person.grade)
    local text = kind == "joined" and ("%s joined %s as %s"):format(person.name, People.label(person.agency), rank)
        or kind == "rank" and ("%s is %s in %s now"):format(person.name, rank, People.label(person.agency))
        or ("%s left %s"):format(person.name, People.label(person.agency))
    local fields = { { name = "Member", value = ("%s (%s)"):format(person.name, person.identifier) } }
    if kind == "rank" then
        fields[#fields + 1] = { name = "Before", value = People.gradeLabel(person.agency, line.b) }
    end
    if line.reason and line.reason ~= "" then
        fields[#fields + 1] = { name = "Reason", value = line.reason }
    end
    Config.FrameworkLog(TOLD[kind], text, act.by or person.identifier, fields, { agency = person.agency, member = person.identifier, grade = person.grade, by = act.by })
end

local listeners = {}

---@param run fun(event: string, person: table) after somebody joined, left or got another rank, also while they are away
function Jobs.on(run)
    listeners[#listeners + 1] = run
end

local function tell(event, hook, person, who)
    AgencyRoster.forget(person.agency)
    for _, run in ipairs(listeners) do
        run(event, person)
    end
    who.playerId, who.name, who.grade = person.playerId, person.name, person.grade
    TriggerEvent("raven_agency:" .. event, person.agency, person.identifier, who)
    RavenHooks.run(hook, person.agency, person.identifier, who)
end

---@param person table { identifier, agency, grade, name, playerId }
function Jobs.joined(person, act)
    log("joined", person, act, { a = person.grade })
    tell("joined", "Joined", person, { by = act.by })
end

function Jobs.ranked(person, before, act)
    log("rank", person, act, { a = person.grade, b = before })
    if person.playerId then
        Config.FrameworkNotify(person.playerId, "your_rank", "info", People.gradeLabel(person.agency, person.grade))
    end
    tell("rankChanged", "RankChanged", person, { before = before, by = act.by })
end

function Jobs.left(person, act)
    local how = act.how or "changed"
    log(how, person, act, { b = person.grade, reason = act.reason })
    if person.playerId and how == "kicked" then
        Config.FrameworkNotify(person.playerId, "was_kicked", "error", People.label(person.agency), act.reason or "")
    end
    tell("left", "Left", person, { how = how, by = act.by, reason = act.reason })
end

People.on("joined", Jobs.joined)
People.on("rank", Jobs.ranked)
People.on("left", Jobs.left)

return Jobs
