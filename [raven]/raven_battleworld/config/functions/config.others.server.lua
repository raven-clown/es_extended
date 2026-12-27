--@ The other resources raven_battleworld talks to: gangs, medics, carrying, the bag and the vaults. Change this file to use another one.
--@ Whatever is not running is left out

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
---@param ... any the values for the %s of the text
---@return boolean answered
---@return any ... What it answered. Without an answer the mistake, nil when it is not running or took too long
function Config.Call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return false
    end
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(answer)
        if not over then
            over = true
            waiting:resolve(answer)
        end
    end
    Citizen.CreateThreadNow(function()
        finish(table.pack(pcall(function()
            return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    return table.unpack(answer, 1, answer.n)
end

local call <const> = Config.Call

local function installed(resource)
    local state = GetResourceState(resource)
    return state ~= "missing" and state ~= "unknown"
end

local GANGS <const> = "raven_gangsystem"

Config.Gang = {}

---@return boolean
function Config.Gang.here()
    return GetResourceState(GANGS) == "started"
end

local function kinds()
    local list = type(Config.Gangs) == "table" and type(Config.Gangs.kinds) == "table" and Config.Gangs.kinds or {}
    local out = {}
    for _, kind in ipairs(list) do
        out[kind] = true
    end
    return out, list
end

local function brief(gang)
    local color = type(gang.color) == "string" and gang.color:match("^#?(%x%x%x%x%x%x)$")
    return { id = math.tointeger(tonumber(gang.id)), name = tostring(gang.name or ""), tag = tostring(gang.tag or ""), color = color and "#" .. color or nil, logo = gang.logo }
end

--@ The gangs of a player that can fight
---@param playerId integer the server id of the player
---@return table { gangs = { [gang id] = true }, leads = the same of those they lead, citizen = boolean, unknown = true when raven_gangsystem can not say it right now }
function Config.Gang.of(playerId)
    local out = { gangs = {}, leads = {}, citizen = true }
    local _, list = kinds()
    for _, kind in ipairs(list) do
        local answered, gang = call(GANGS, "getGang", playerId, kind)
        if answered and type(gang) == "table" and gang.id then
            local id = math.tointeger(tonumber(gang.id))
            out.gangs[id], out.leads[id] = true, gang.isLeader == true or nil
            out.citizen = false
        elseif not answered and installed(GANGS) then
            out.unknown = true
        end
    end
    --@ While it still reads its tables everybody looks like a citizen
    if out.citizen and not out.unknown and installed(GANGS) then
        local answered, ready = call(GANGS, "isReady")
        out.unknown = not answered or ready == false or nil
    end
    if out.unknown then
        out.citizen = false
    end
    return out
end

---@return table[] { id, name, tag, color, logo } of every gang that can fight
function Config.Gang.all()
    local known, out = kinds(), {}
    local answered, list = call(GANGS, "getGangs")
    for _, gang in ipairs(answered and type(list) == "table" and list or {}) do
        if known[gang.type] then
            out[#out + 1] = brief(gang)
        end
    end
    return out
end

---@param gangId integer the id of the gang
---@return table|nil
function Config.Gang.info(gangId)
    local answered, gang = call(GANGS, "getInfo", gangId)
    return answered and type(gang) == "table" and kinds()[gang.type] and brief(gang) or nil
end

---@param gangId integer the id of the gang
---@return integer[] server ids of the members who are here
function Config.Gang.online(gangId)
    local answered, list = call(GANGS, "getOnline", gangId)
    return answered and type(list) == "table" and list or {}
end

---@param gangId integer the id of the gang
---@return string[] identifiers of all members
function Config.Gang.members(gangId)
    local answered, list = call(GANGS, "getMembers", gangId)
    local out = {}
    for i, member in ipairs(answered and type(list) == "table" and list or {}) do
        out[i] = member.identifier
    end
    return out
end

--@ The gang of somebody, also when they are not here
---@param identifier string
---@return integer|nil
function Config.Gang.holds(identifier)
    local _, list = kinds()
    for _, kind in ipairs(list) do
        local answered, gang = call(GANGS, "getGang", identifier, kind)
        if answered and type(gang) == "table" and gang.id then
            return math.tointeger(tonumber(gang.id))
        end
    end
    return nil
end

--@ true is one that was counted before, nobody says any more how many it were
local function counted(amount, given)
    return math.type(given) == "integer" and given or given and amount or 0
end

--@ Rank points, below 0 takes them away. The same ref again counts once
---@param gangId integer the id of the gang
---@param amount integer how much
---@param group string what kind of points, for the history of the gang
---@param reason string what the history says
---@param ref string the same one never counts twice
---@param by string|nil the name of who did it
---@return boolean|nil done nil when nobody knows, then it is tried again
---@return string|nil why nothing was counted
---@return integer|nil by how many were counted, only as many can be taken as there are
function Config.Gang.points(gangId, amount, group, reason, ref, by)
    if not installed(GANGS) then
        return true, "no_gang", 0
    end
    local answered, given, why = call(GANGS, amount < 0 and "removePoints" or "addPoints", gangId, math.abs(amount), group, reason, ref, by)
    if not answered or not given and (why == "failed" or why == nil) then
        return nil
    end
    return true, not given and why or nil, counted(amount, given)
end

--@ The same for somebody without a gang
---@param identifier string
---@param amount integer how much
---@param group string what kind of points, for the history
---@param reason string what the history says
---@param ref string the same one never counts twice
---@return boolean|nil done nil when nobody knows, then it is tried again
---@return string|nil why nothing was counted
---@return integer|nil by how many were counted
function Config.Gang.citizenPoints(identifier, amount, group, reason, ref)
    if not installed(GANGS) then
        return true, "no_gang", 0
    end
    local answered, given, why = call(GANGS, amount < 0 and "removeCitizenPoints" or "addCitizenPoints", identifier, math.abs(amount), group, reason, ref)
    if not answered or not given and (why == "failed" or why == nil) then
        return nil
    end
    return true, not given and why or nil, counted(amount, given)
end

--@ The story two gangs have right now
---@param a integer the id of the one gang
---@param b integer the id of the other gang
---@return table|nil { id, name, a, b, scoreA, scoreB }
function Config.Gang.story(a, b)
    local answered, list = call(GANGS, "getStories", a)
    for _, story in ipairs(answered and type(list) == "table" and list or {}) do
        if story.state == "running" and (story.a.id == b or story.b.id == b) then
            local same = story.a.id == a
            return { id = story.id, name = story.name, a = a, b = b, scoreA = same and story.scoreA or story.scoreB, scoreB = same and story.scoreB or story.scoreA }
        end
    end
    return nil
end

--@ Points of a story. The same ref again counts once
---@param storyId integer the id from Gang.story
---@param given table<integer, integer> { [gang id] = points }
---@param ref string the same one never counts twice
---@param name string who gave them, for the history
---@return boolean|nil done nil when nobody knows, then it is tried again
---@return string|nil why nothing was counted
function Config.Gang.score(storyId, given, ref, name)
    if not installed(GANGS) then
        return true
    end
    local answered, given2, why = call(GANGS, "addScore", storyId, given, ref, name)
    if not answered or not given2 and (why == "failed" or why == nil) then
        return nil
    end
    return true, not given2 and why or nil
end

--@ Points of a story put right, also when it is over. The same ref again counts once
---@param storyId integer the id from Gang.story
---@param more table<integer, integer> { [gang id] = points more or less }
---@param ref string the same one never counts twice
---@param name string who did it, for the history
---@return boolean|nil done, string|nil why nothing was changed
function Config.Gang.rescore(storyId, more, ref, name)
    if not installed(GANGS) then
        return true
    end
    local answered, story = call(GANGS, "getStory", storyId)
    if not answered then
        return nil
    elseif type(story) ~= "table" then
        return true
    end
    local scores = {}
    for gang, now in pairs({ [story.a.id] = story.scoreA, [story.b.id] = story.scoreB }) do
        scores[gang] = math.max(0, math.min(story.need or 999, now + (more[gang] or 0)))
    end
    local given, why
    answered, given, why = call(GANGS, "setScores", storyId, scores, ref, name)
    if not answered or not given and (why == "failed" or why == nil) then
        return nil
    end
    return true, not given and why ~= "same" and why or nil
end

local AMBULANCE <const> = "raven_ambulance"

Config.Medic = {}

---@return boolean
function Config.Medic.here()
    return GetResourceState(AMBULANCE) == "started"
end

--@ What the screen of somebody who is down shows during a match
---@param playerId integer the server id of the player
---@param mode table see README of raven_ambulance, or nil to take it away
---@return boolean answered false without raven_ambulance
---@return any what raven_ambulance answered
function Config.Medic.mode(playerId, mode)
    if mode then
        return call(AMBULANCE, "setMode", playerId, mode)
    end
    return call(AMBULANCE, "clearMode", playerId)
end

--@ Gets somebody up. Without raven_ambulance their own game does it
---@param playerId integer the server id of the player
---@param health integer|nil how much health they get up with
---@param at table|nil { x, y, z, h }
---@param by integer|nil the server id of who helped
---@return boolean asked
function Config.Medic.revive(playerId, health, at, by)
    Config.FrameworkExempt(playerId, 5000, "vitals")
    if at then
        Config.FrameworkExempt(playerId, 8000, "movement")
    end
    if Config.Medic.here() then
        local down, is = call(AMBULANCE, "isDown", playerId)
        if down and is then
            local answered, ok = call(AMBULANCE, "revive", playerId, { how = "script", by = by, health = health, at = at and vector4(at.x, at.y, at.z, at.h) or nil })
            return answered and ok ~= false
        end
    end
    TriggerClientEvent("raven_battleworld:up", playerId, health, at)
    return true
end

Config.Hold = {}

--@ Nobody carries or is carried during a match
---@param playerId integer the server id of the player
---@param on boolean true forbids it
function Config.Hold.forbid(playerId, on)
    call("raven_hold", "forbid", playerId, on)
end

Config.Bag = {}

--@ Nobody is robbed during a match
---@param playerId integer the server id of the player
---@param on boolean true forbids it
function Config.Bag.forbid(playerId, on)
    call("raven_inventory", "forbidRob", playerId, on)
end

Config.Vault = {}

---@return boolean
function Config.Vault.here()
    return GetResourceState("raven_vault") == "started"
end

---@param playerId integer the server id of the player
---@param key string the name of the vault in raven_vault
function Config.Vault.open(playerId, key)
    call("raven_vault", "openVault", playerId, key)
end

---@param playerId integer the server id of the player
function Config.Vault.close(playerId)
    call("raven_vault", "closeVault", playerId)
end
