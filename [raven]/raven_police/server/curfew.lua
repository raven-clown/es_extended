PoliceCurfew = {}

--@ Areas people have to leave for a while. They are only in memory, a restart ends all of them

local Curfew, Officers, People, Ring, Wire = PoliceCurfew, PoliceOfficers, PolicePeople, PoliceRing, PoliceWire

local features <const>, rule <const> = Officers.book.features, Officers.book.settings.curfew
--@ Meters the server allows on top, somebody who walks in is a little ahead of what it knows
local SLACK <const> = 10

--@ { [id] = { id, x, y, z, radius, name, bucket, at, till, by, byName } }
local rings, count, last = {}, 0, 0

---@return table zone what other scripts get
function Curfew.public(ring)
    return {
        id = ring.id, coords = vector3(ring.x, ring.y, ring.z), radius = ring.radius, name = ring.name ~= "" and ring.name or nil, bucket = ring.bucket, at = ring.at, till = ring.till,
        by = ring.by, byName = ring.byName,
    }
end

local function row(ring)
    return Wire.curfew.pack({ id = ring.id, x = ring.x, y = ring.y, z = ring.z, radius = ring.radius, name = ring.name ~= "" and ring.name or nil, left = math.max(0, ring.till - os.time()) })
end

local function log(text, ring, officer)
    Config.FrameworkLog("Curfew", text, officer and officer.source or nil, { { name = "Radius", value = ring.radius }, { name = "Name", value = ring.name ~= "" and ring.name or "none" } },
        { curfew = ring.id, radius = ring.radius })
end

---@param how string "time", "officer" or "script"
---@param officer table|nil { source, name }
---@return boolean ended false when there is none with this number
function Curfew.stop(ringId, how, officer)
    local ring = rings[ringId]
    if not ring then
        return false
    end
    rings[ringId], count = nil, count - 1
    TriggerClientEvent("raven_police:curfewOver", -1, ringId)
    if how ~= "time" then
        log(("%s ended a curfew"):format(officer and officer.name or "A script"), ring, officer)
    end
    TriggerEvent("raven_police:curfew", Curfew.public(ring), false, officer and officer.source or nil)
    RavenHooks.run("Curfew", Curfew.public(ring), false, officer and officer.source or nil)
    return true
end

---@param at table { x, y, z }
---@param radius number
---@param options table { name, minutes, bucket, officer = { source, identifier, name } }
---@return integer|false id, string|nil why
function Curfew.start(at, radius, options)
    if count >= rule.most then
        return false, "curfew_full"
    end
    local now, officer = os.time(), options.officer
    --@ Menus and maps read these signs as colors and tags
    local name = PoliceBook.line(tostring(options.name or ""):gsub("[<>~]", ""), 40)
    last, count = last + 1, count + 1
    local ring = {
        id = last, x = math.floor(at.x * 10) / 10, y = math.floor(at.y * 10) / 10, z = math.floor(at.z * 10) / 10, radius = radius, name = name, bucket = options.bucket or 0,
        at = now, till = now + options.minutes * 60, by = officer and officer.identifier or nil, byName = officer and officer.name or nil,
    }
    rings[ring.id] = ring
    SetTimeout(options.minutes * 60000, function()
        if rings[ring.id] == ring then
            Curfew.stop(ring.id, "time")
        end
    end)
    TriggerClientEvent("raven_police:curfew", -1, row(ring))
    log(("%s started a curfew"):format(officer and officer.name or "A script"), ring, officer)
    TriggerEvent("raven_police:curfew", Curfew.public(ring), true, officer and officer.source or nil)
    RavenHooks.run("Curfew", Curfew.public(ring), true, officer and officer.source or nil)
    return ring.id
end

---@return table[] the oldest first
function Curfew.all()
    local out = {}
    for _, ring in pairs(rings) do
        out[#out + 1] = Curfew.public(ring)
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

---@param at table { x, y, z }
---@param bucket integer|nil nil looks in all of them
---@return table|nil ring
function Curfew.at(at, bucket)
    local best, least = nil, 0
    for _, ring in pairs(rings) do
        local gap = Ring.gap(ring, at, rule.height)
        if gap <= least and (not bucket or bucket == ring.bucket) then
            best, least = ring, gap
        end
    end
    return best
end

--@ Somebody is new here
function Curfew.hello(playerId)
    if count == 0 then
        return
    end
    local rows = {}
    for _, ring in pairs(rings) do
        rows[#rows + 1] = row(ring)
    end
    TriggerClientEvent("raven_police:curfews", playerId, rows)
end

---@return table|nil officer, string|nil why, table|nil me
local function officerOf(playerId)
    local player, me = Officers.may(playerId, "curfew"), People.look(playerId)
    if not player or not me then
        return nil, "no_right"
    elseif me.dead then
        return nil, "you_dead"
    elseif me.cuffed then
        return nil, "you_in_cuffs"
    elseif PoliceJail.is(playerId) then
        return nil, "you_in_jail"
    end
    return { source = playerId, identifier = player.identifier, name = player.name() }, nil, me
end

local RUN = {}

--@ { [identifier] = GetGameTimer from which on this officer may open another one }
local rests = {}

---@return boolean
local function resting(identifier)
    local ms = GetGameTimer()
    for key, till in pairs(rests) do
        if till <= ms then
            rests[key] = nil
        end
    end
    return rests[identifier] ~= nil
end

--@ size is a place in Config.Curfew.sizes, the middle is where the officer stands
function RUN.start(playerId, size, name)
    local radius = rule.sizes[math.tointeger(size) or 0]
    local officer, why, me = officerOf(playerId)
    if not officer or not radius then
        return false, why or "not_now"
    elseif resting(officer.identifier) then
        return false, "curfew_early"
    end
    name = PoliceBook.line(name, 40)
    local at, bucket = me.at, me.bucket
    local ok, no = RavenHooks.allow("WillCurfew", playerId, { coords = at, radius = radius, name = name ~= "" and name or nil })
    if not ok then
        return false, no or "not_now"
    end
    --@ The hook may have waited, and it agreed to this place
    officer, why, me = officerOf(playerId)
    if not officer then
        return false, why
    elseif resting(officer.identifier) then
        return false, "curfew_early"
    elseif me.bucket ~= bucket or #(me.at - at) > SLACK then
        return false, "curfew_moved"
    end
    ok, no = Curfew.start(at, radius, { name = name, minutes = rule.minutes, bucket = bucket, officer = officer })
    if ok then
        rests[officer.identifier] = GetGameTimer() + rule.pause * 1000
        Config.FrameworkNotify(playerId, "curfew_on", "success", math.floor(radius), rule.minutes)
    end
    return ok ~= false, no
end

function RUN.stop(playerId, ringId)
    local officer, why = officerOf(playerId)
    if not officer then
        return false, why
    elseif not Curfew.stop(math.tointeger(ringId) or 0, "officer", officer) then
        return false, "curfew_gone"
    end
    Config.FrameworkNotify(playerId, "curfew_off", "success")
    return true
end

--@ Their game says that they are inside. It does not know in which bucket the curfew is, and asks again later when nothing comes back
function RUN.inside(playerId, ringId)
    local ring, player = rings[math.tointeger(ringId) or 0], Config.FrameworkPlayer(playerId)
    local me = ring and player and features.curfew.warn and not rule.exempt[player.job.name] and not PoliceJail.is(playerId) and People.look(playerId)
    if me and not me.dead and not me.cuffed and me.bucket == ring.bucket and Ring.gap(ring, me.at, rule.height) <= SLACK then
        TriggerClientEvent("raven_police:leave", playerId, ring.id)
    end
    return true
end

--@ Everything the client asks for, see Wire.CURFEW
---@return boolean ok, string|nil why
function Curfew.run(playerId, code, a, b)
    local what = Wire.CURFEW[math.tointeger(code) or 0]
    if not what then
        Config.FrameworkFlag(playerId, "asked for something with a curfew that does not exist")
        return false, "not_now"
    elseif what ~= "inside" and not Officers.could(playerId, "curfew") then
        Config.FrameworkFlag(playerId, "asked for a curfew without a job that can")
        return false, "no_right"
    end
    return RUN[what](playerId, a, b)
end

return Curfew
