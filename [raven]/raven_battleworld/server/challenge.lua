BattleChallenge = {}

--@ The leader of a gang asks another gang for a match. A leader over there accepts, and it becomes a room like every other

local Challenge, Book, State, Rooms, Sides = BattleChallenge, BattleBook, BattleState, BattleRooms, BattleSides
local Rules, Wire = BattleRules, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local rules <const> = settings.challenge

--@ { { id, a, b, sides, terms, raw, by = { identifier, name }, till, busy }, ... }
local open = {}
--@ { [gang id] = game time from which it can challenge again }
local later = {}
local numbers = 0

local changed = function() end
---@param run fun()
function Challenge.whenChanged(run)
    changed = run
end

local function find(id)
    for i, one in ipairs(open) do
        if one.id == id then
            return one, i
        end
    end
end

local function drop(one)
    local _, i = find(one.id)
    if i then
        table.remove(open, i)
        changed()
    end
    return i ~= nil
end

--@ Leaders make limits tighter, never looser than the config has them. Only the council does that
local function capped(limits)
    if type(limits) ~= "table" then
        return nil
    end
    local out = {}
    for i, weapon in ipairs(settings.weapons.list) do
        local value = limits[i]
        local number = math.tointeger(tonumber(value))
        if weapon.most and number and (number < 0 or number > weapon.most) then
            value = weapon.most
        end
        out[i] = value
    end
    return out
end

--@ Whether something besides the arena, the size, the rounds and the weapons is not what a room starts with
local function own(terms)
    local usual = Rules.read({ mode = terms.mode, a = terms.a, b = terms.b, arena = terms.arena, size = terms.size, need = terms.need, weapons = terms.weapons, kit = terms.kit }, settings, features)
    for _, key in ipairs({ "time", "revives", "field", "base", "final", "locker", "friendly", "spectate" }) do
        if terms[key] ~= usual[key] then
            return true
        end
    end
    for i, limit in ipairs(terms.limits) do
        if limit ~= usual.limits[i] then
            return true
        end
    end
    return false
end

---@return integer[] leaders of a gang who are here
local function leaders(gang)
    local out = {}
    for _, playerId in ipairs(Config.Gang.online(gang)) do
        playerId = math.tointeger(tonumber(playerId))
        if playerId and Config.FrameworkPlayer(playerId) and Config.Gang.of(playerId).leads[gang] then
            out[#out + 1] = playerId
        end
    end
    return out
end

local function tell(gang, key, kind, name)
    for _, playerId in ipairs(leaders(gang)) do
        Config.FrameworkNotify(playerId, key, kind, name)
    end
end

--@ Whether a gang is in a room, or in another challenge
local function busy(gang, besides)
    for _, one in ipairs(open) do
        if one ~= besides and (one.a == gang or one.b == gang) then
            return true
        end
    end
    for _, room in pairs(State.rooms) do
        if room.sides[1].id == gang or room.sides[2].id == gang then
            return true
        end
    end
    return false
end

---@return string|nil why these two can not meet now
local function taken(own, other, besides)
    return busy(own, besides) and "gang_busy" or busy(other, besides) and "other_busy" or nil
end

---@return string|nil why, integer|nil minutes
local function early(gang)
    local left = (later[gang] or 0) - GetGameTimer()
    if left > 0 then
        return "challenge_wait", math.ceil(left / 60000)
    end
end

--@ What hooks and other scripts get
---@return table { id, a, b, mode, arena, size, need, by, left }
local function brief(one)
    return { id = one.id, a = one.a, b = one.b, mode = "gangs", arena = Book.arena(one.terms.arena), size = one.terms.size, need = one.terms.need, by = one.by.identifier, left = math.max(0, (one.till - GetGameTimer()) // 1000) }
end

local function log(one, playerId, what)
    Config.FrameworkLog("Challenge", ("%s : %s"):format(one.sides[1].name, one.sides[2].name), playerId, { { name = "Challenge", value = what }, { name = "Arena", value = Book.arena(one.terms.arena) }, { name = "Size", value = tostring(one.terms.size) } })
end

--@ Its time is over. While somebody accepts it, they decide
local function expire(one)
    if not one.busy and GetGameTimer() >= one.till and drop(one) then
        tell(one.a, "challenge_over", "info", one.sides[2].name)
    end
end

---@param raw table see BattleRules.read. The own gang can be left out by whoever leads only one
---@return integer|nil id, string|nil why, integer|nil minutes for challenge_wait
function Challenge.send(playerId, raw)
    local player = Config.FrameworkPlayer(playerId)
    if not features.challenge then
        return nil, "off"
    elseif not Book.ready or not player then
        return nil, "not_ready"
    elseif type(raw) ~= "table" then
        return nil, "bad_room"
    end
    local who, mine = Config.Gang.of(playerId), {}
    if who.unknown then
        return nil, "not_now"
    end
    for key, value in pairs(raw) do
        mine[key] = value
    end
    if mine.a == nil then
        mine.a = next(who.leads)
        if mine.a and next(who.leads, mine.a) then
            return nil, "pick_gang"
        end
    end
    mine.mode, mine.password, mine.win, mine.draw, mine.lose = Rules.MODE.gangs, nil, nil, nil, nil
    --@ Nobody of the council is there to start it
    mine.auto, mine.limits = true, capped(raw.limits)
    mine.rank, mine.story = rules.rank and raw.rank ~= false, rules.story and raw.story ~= false
    if not who.leads[math.tointeger(tonumber(mine.a))] then
        return nil, "not_leader"
    end
    local terms, why = Rules.read(mine, settings, features)
    if not terms then
        return nil, why
    elseif who.gangs[terms.b] then
        return nil, "same_gang"
    end
    local a, b, minutes = terms.a, terms.b, nil
    why = taken(a, b)
    if why then
        return nil, why
    end
    why, minutes = early(a)
    if why then
        return nil, why, minutes
    end
    local sides
    sides, why = Sides.make(terms)
    if not sides then
        return nil, why
    elseif #leaders(b) == 0 then
        return nil, "no_leader"
    end
    local one = { id = 0, a = a, b = b, sides = sides, terms = terms, own = own(terms), raw = mine, by = { identifier = player.identifier, name = player.name() }, till = GetGameTimer() + rules.answer }
    local allowed
    allowed, why = RavenHooks.allow("WillChallenge", playerId, brief(one))
    if not allowed then
        return nil, why or "not_now"
    end
    --@ The hook can take a moment
    why, minutes = early(a)
    why = taken(a, b) or why
    if why then
        return nil, why, minutes
    end
    numbers = numbers + 1
    one.id, one.till = numbers, GetGameTimer() + rules.answer
    open[#open + 1] = one
    later[a] = GetGameTimer() + rules.every
    changed()
    SetTimeout(rules.answer, function()
        expire(one)
    end)
    tell(b, "challenged", "info", sides[1].name)
    log(one, playerId, "sent")
    RavenHooks.run("Challenged", playerId, brief(one))
    return one.id
end

--@ The challenge somebody can answer or take back, as a leader of the gang on that side
---@param side string "a" or "b"
---@return table|nil one, string|nil why
local function of(playerId, id, side)
    --@ The gangs can take a moment, so the challenge is looked up after them
    local who = Config.Gang.of(playerId)
    local one = find(id)
    if not one or one.busy then
        return nil, "no_challenge"
    elseif who.unknown then
        return nil, "not_now"
    elseif not who.leads[one[side]] then
        return nil, "not_leader"
    end
    return one, nil
end

---@return string|nil code of the room, string|nil why
function Challenge.accept(playerId, id)
    local one, why = of(playerId, id, "b")
    if not one then
        return nil, why
    end
    if Config.Gang.of(playerId).gangs[one.a] then
        return nil, "own_match"
    end
    --@ Whoever sent it can have lost the right since then
    local sender = Config.FrameworkByIdentifier(one.by.identifier)
    local still = sender and Config.Gang.of(sender)
    if still and not still.unknown and not still.leads[one.a] then
        drop(one)
        return nil, "no_challenge"
    end
    if find(id) ~= one or one.busy then
        return nil, "no_challenge"
    end
    why = taken(one.b, one.a, one)
    if why then
        return nil, why
    end
    one.busy = true
    local ok, code
    ok, code, why = pcall(Rooms.create, one.raw, { identifier = one.by.identifier, name = one.by.name })
    one.busy = nil
    if not ok then
        Console.error("challenge", "the room could not be made: %s", tostring(code))
        code, why = nil, "not_now"
    end
    if not code then
        expire(one)
        return nil, why
    end
    drop(one)
    tell(one.a, "challenge_accepted", "success", one.sides[2].name)
    log(one, playerId, "accepted")
    RavenHooks.run("ChallengeAnswered", playerId, brief(one), code)
    return code
end

---@return boolean ok, string|nil why
function Challenge.decline(playerId, id)
    local one, why = of(playerId, id, "b")
    if not one then
        return false, why
    end
    drop(one)
    tell(one.a, "challenge_declined", "info", one.sides[2].name)
    log(one, playerId, "declined")
    RavenHooks.run("ChallengeAnswered", playerId, brief(one), nil)
    return true
end

---@return boolean ok, string|nil why
function Challenge.withdraw(playerId, id)
    local one, why = of(playerId, id, "a")
    if not one then
        return false, why
    end
    drop(one)
    log(one, playerId, "withdrawn")
    return true
end

---@param gang integer|nil only the ones of this gang
---@return table[]
function Challenge.all(gang)
    local out = {}
    for _, one in ipairs(open) do
        if not gang or one.a == gang or one.b == gang then
            out[#out + 1] = brief(one)
        end
    end
    return out
end

--@ What a leader sees in the window
---@param leads table<integer, boolean>
function Challenge.rows(leads)
    local rows, now = {}, GetGameTimer()
    for _, one in ipairs(open) do
        if leads[one.a] or leads[one.b] then
            rows[#rows + 1] = Wire.challenge.pack({
                id = one.id, a = Wire.side.pack(one.sides[1]), b = Wire.side.pack(one.sides[2]), arena = one.terms.arena, size = one.terms.size, need = one.terms.need, weapons = one.terms.weapons, kit = one.terms.kit,
                left = math.max(0, one.till - now), mine = leads[one.a] or nil, own = one.own or nil,
            })
        end
    end
    return rows
end

return Challenge
