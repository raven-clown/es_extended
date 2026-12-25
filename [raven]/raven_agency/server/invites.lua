AgencyInvites = {}

--@ Asking somebody to join. Nothing changes before they say yes, and when they do everything is checked again

local Invites, People, Jobs, Roster, Rules, Wire = AgencyInvites, AgencyPeople, AgencyJobs, AgencyRoster, AgencyRules, AgencyWire

local settings <const>, feature <const> = People.book.settings, People.book.features.invite
local rule <const> = settings.invite

--@ { [targetId] = { agency, grade, by = playerId or nil, byIdentifier, byName, identifier, till, token, sent } } sent once they see the card
local open = {}
--@ { [agency .. identifier] = ms } when they can be asked again
local waits = {}
local count = 0
--@ One after the other for each agency, so two who say yes at the same moment never take the same last place
local locks <const> = RavenLocks.new()

local function stateOf(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    return player and { identifier = player.identifier, job = player.job, grade = player.grade, name = AgencyBook.line(player.name(), 60) }
end

local function check(agency, by, target, grade, members)
    return Rules.invite(agency, stateOf(by), target, grade, target ~= nil and People.agency(target.job) ~= nil, rule.poach, members, by == nil)
end

--@ Who stands close and can be asked. Their client knows who is around, so nobody has to look through all players
---@param ids any what the client sent, "12,7,340" with the nearest first
---@return table[] { { id, name }, ... } the nearest first
function Invites.near(playerId, ids)
    local person, out = People.of(playerId), {}
    local agency = person and People.agency(person.agency)
    if not agency or not feature or not feature.near or not People.may(playerId, "invite") or type(ids) ~= "string" then
        return out
    end
    local at, bucket = GetEntityCoords(GetPlayerPed(playerId)), GetPlayerRoutingBucket(playerId)
    local seen, count = { [playerId] = true }, 0
    for text in ids:gmatch("[^,]+") do
        local id = math.tointeger(tonumber(text))
        count = count + 1
        if count > Wire.AROUND then
            break
        end
        local ped = id and not seen[id] and GetPlayerPed(id) or 0
        if ped and ped ~= 0 and GetPlayerRoutingBucket(id) == bucket then
            local gap = #(GetEntityCoords(ped) - at)
            if gap <= rule.near then
                out[#out + 1] = { id, gap }
            end
        end
        seen[id or 0] = true
    end
    table.sort(out, function(a, b)
        return a[2] < b[2]
    end)
    local list = {}
    for _, entry in ipairs(out) do
        local target = #list < rule.most and stateOf(entry[1])
        if target and target.job ~= agency.name then
            list[#list + 1] = { entry[1], target.name }
        end
    end
    return list
end

---@return boolean
local function close(playerId, targetId)
    local a, b = GetPlayerPed(playerId), GetPlayerPed(targetId)
    return a ~= 0 and b ~= 0 and GetPlayerRoutingBucket(playerId) == GetPlayerRoutingBucket(targetId) and #(GetEntityCoords(a) - GetEntityCoords(b)) <= rule.near + 2.0
end

---@param by integer|nil the player who asks, nil for a script
---@param targetId integer
---@param grade integer|nil only a script names one, otherwise it is the start of the agency
---@return boolean ok, string|nil why, any value
function Invites.ask(by, agencyName, targetId, grade)
    local agency, job = People.agency(agencyName)
    if not agency then
        return false, "no_agency"
    elseif by and not feature then
        return false, "not_now"
    end
    grade = grade or job.start
    if not job.known[grade] then
        return false, "no_rank"
    end
    targetId = math.tointeger(tonumber(targetId))
    local target = stateOf(targetId)
    local ok, why = check(agency, by, target, grade, nil)
    if not ok then
        return false, why
    elseif by and not (feature.id or close(by, targetId)) then
        return false, "too_far"
    elseif open[targetId] then
        return false, "has_invite"
    end
    local key = agency.name .. " " .. target.identifier
    local left = (waits[key] or 0) - GetGameTimer()
    if by and left > 0 then
        return false, "invite_wait", math.ceil(left / 1000)
    end
    --@ Kept free while the rest is looked up, so pressing twice asks once
    count = count + 1
    local entry = { agency = agency.name, grade = grade, by = by, identifier = target.identifier, till = GetGameTimer() + rule.seconds * 1000, token = count }
    open[targetId] = entry
    local allowed, reason = RavenHooks.allow("WillInvite", by, targetId, agency.name, grade)
    local members = agency.most and allowed and Roster.count(agency.name)
    if open[targetId] ~= entry then
        return false, "not_now"
    end
    if not allowed or agency.most and not members then
        open[targetId] = nil
        return false, not allowed and reason or "not_now"
    end
    ok, why = check(agency, by, stateOf(targetId), grade, members or nil)
    if not ok then
        open[targetId] = nil
        return false, why
    end
    local inviter = stateOf(by)
    entry.byIdentifier, entry.byName, entry.till = inviter and inviter.identifier, inviter and inviter.name, GetGameTimer() + rule.seconds * 1000
    entry.sent = true
    TriggerClientEvent("raven_agency:invited", targetId, People.label(agency.name), People.gradeLabel(agency.name, grade), entry.byName or false, rule.seconds)
    SetTimeout(rule.seconds * 1000, function()
        if open[targetId] == entry then
            Invites.over(targetId, "no_answer")
        end
    end)
    return true
end

--@ The question is gone, without a yes
---@param why string what the one who asked is told
function Invites.over(targetId, why)
    local entry = open[targetId]
    if not entry then
        return
    end
    open[targetId] = nil
    waits[entry.agency .. " " .. entry.identifier] = GetGameTimer() + rule.again * 1000
    TriggerClientEvent("raven_agency:invited", targetId, false)
    local person = entry.by and People.of(entry.by)
    if person and person.identifier == entry.byIdentifier then
        local target = stateOf(targetId)
        Config.FrameworkNotify(entry.by, why, "info", target and target.name or "")
    end
end

local function join(entry, targetId)
    local agency = People.agency(entry.agency)
    if not agency then
        return false, "not_now"
    end
    --@ A script asked, or the one who did is still here and still the same character
    if entry.by then
        local inviter = stateOf(entry.by)
        if not inviter or inviter.identifier ~= entry.byIdentifier then
            return false, "inviter_gone"
        end
    end
    local members = agency.most and Roster.read(agency.name)
    if agency.most and not members then
        return false, "not_now"
    end
    return Jobs.change(entry.identifier, function(state)
        if state.playerId ~= targetId then
            return nil, "not_now"
        end
        local ok, why = check(agency, entry.by, state, entry.grade, members and #members)
        if not ok then
            --@ Whoever asked lost their place in the meantime, that is nothing the other one can do about
            return nil, (why == "no_right" or why == "no_agency" or why == "too_high") and "inviter_gone" or why
        end
        return agency.name, entry.grade
    end, { by = entry.byIdentifier, byName = entry.byName })
end

--@ They pressed yes or no
---@return boolean ok, string|nil why
function Invites.answer(targetId, yes)
    local entry = open[targetId]
    if not entry or not entry.sent then
        return false, "no_invite"
    elseif GetGameTimer() > entry.till then
        Invites.over(targetId, "no_answer")
        return false, "no_invite"
    elseif not yes then
        Invites.over(targetId, "said_no")
        return true
    end
    open[targetId] = nil
    TriggerClientEvent("raven_agency:invited", targetId, false)
    local ok, why = locks.run({ entry.agency }, join, entry, targetId)
    if ok then
        Config.FrameworkNotify(targetId, "you_joined", "success", People.label(entry.agency))
        if entry.by and People.of(entry.by) then
            local target = stateOf(targetId)
            Config.FrameworkNotify(entry.by, "said_yes", "success", target and target.name or "")
        end
    elseif entry.by and why == "full" then
        Config.FrameworkNotify(entry.by, "full", "error")
    end
    return ok, why
end

function Invites.leave(playerId)
    if open[playerId] then
        Invites.over(playerId, "no_answer")
    end
end

function Invites.clean()
    local now = GetGameTimer()
    for key, till in pairs(waits) do
        if till <= now then
            waits[key] = nil
        end
    end
end

return Invites
