--@ What other scripts on the server can use, see README

local State, Rooms, Match, Buffs, Council, Chat = BattleState, BattleRooms, BattleMatch, BattleBuffs, BattleCouncil, BattleChat
local Book, Ranking, Extra = BattleBook, BattleRanking, BattleExtra

local function id(playerId)
    return math.tointeger(tonumber(playerId))
end

local function maker(name)
    return { identifier = "", name = type(name) == "string" and name:sub(1, 100) or GetInvokingResource() or GetCurrentResourceName() }
end

---@return boolean true while a match has them, not in a room that still waits
exports("isInMatch", function(playerId)
    return State.inside(id(playerId)) ~= nil
end)

---@param who number|string a player id, or the code of a room
---@return table|nil { code, state, mode, arena, size, need, a, b, scoreA, scoreB, round, side, alive, people }
exports("getRoom", function(who)
    local room, person = nil, nil
    if type(who) == "string" and not id(who) then
        room = State.rooms[BattleCode.read(who) or ""]
    else
        room, person = State.of(id(who))
    end
    if not room then
        return nil
    end
    local out = State.brief(room)
    out.side, out.alive, out.people = person and person.side, person and person.alive, {}
    for _, other in ipairs(room.people) do
        if other.id then
            out.people[#out.people + 1] = { id = other.id, side = other.side, alive = other.alive, inside = other.here }
        end
    end
    return out
end)

---@return table[] every room
exports("getRooms", function()
    local out = {}
    for i, room in ipairs(Rooms.all()) do
        out[i] = State.brief(room)
    end
    return out
end)

--@ The same options as the page: { mode, a, b, arena, size, need, time, field, base, final, weapons, locker, revives, auto, call, friendly, limits, password }.
--@ mode is "gangs", "citizens" or "open", arena a name of Config.Arenas, limits { [weapon name] = most }, weapons "melee", "all" or "kit"
--@ with kit as a name of Config.Kits
---@param name string|nil who does it, for the history
---@return string|false code, string|nil why
exports("createRoom", function(options, name)
    if type(options) ~= "table" then
        return false, "bad_room"
    end
    local code, why = Rooms.create(BattleRules.raw(options, Book.settings), maker(name))
    return code or false, why
end)

--@ A match for later, with the options of createRoom
---@param at integer seconds since 1970, os.time() is now
---@param note string|nil shown next to it
---@return integer|false id, string|nil why
exports("addSchedule", function(options, at, note, name)
    if type(options) ~= "table" then
        return false, "bad_room"
    end
    local plan, why = BattleSchedule.add(BattleRules.raw(options, Book.settings), id(at), note, maker(name))
    return plan or false, why
end)

---@return boolean ok, string|nil why
exports("removeSchedule", function(plan)
    return BattleSchedule.drop(id(plan), maker())
end)

---@return table[] { id, at, mode, arena, size, a, b, note, code, every }, the next one first
exports("getSchedule", function()
    return BattleSchedule.all()
end)

---@param side integer|nil only open rooms need it
---@return integer|false side, string|nil why
exports("joinRoom", function(playerId, code, side)
    local got, why = Rooms.join(id(playerId), code, side, nil, true)
    return got or false, why
end)

---@return boolean ok, string|nil why
exports("leaveRoom", function(playerId)
    return Rooms.leave(id(playerId), true)
end)

---@return boolean ok, string|nil why
exports("cancelRoom", function(code)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room then
        return false, "no_room"
    end
    return Rooms.cancel(room, { identifier = "", name = GetInvokingResource() or "" })
end)

---@param on boolean
---@return boolean ok, string|nil why
exports("pauseMatch", function(code, on)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room or not room.flow then
        return false, "no_room"
    end
    return Match.pause(room, on ~= false, { identifier = "", name = GetInvokingResource() or "" })
end)

--@ Council mode for somebody. They need the same rights as in the page
---@return boolean ok, string|nil why
exports("enterCouncil", function(playerId, code)
    return Council.enter(id(playerId), BattleCode.read(code))
end)

---@return boolean ok, string|nil why
exports("leaveCouncil", function(playerId)
    return Council.exit(id(playerId))
end)

---@return string|nil code of the match somebody watches in council mode
exports("getCouncil", function(playerId)
    local room = Council.of(id(playerId))
    return room and room.code or nil
end)

--@ Somebody watches a match from where they are, later than it happens. They have to be allowed to, the same as in the page
---@return boolean ok, string|nil why
exports("spectate", function(playerId, code)
    local ok, why = BattleStands.enter(id(playerId), BattleCode.read(code))
    return ok, why
end)

---@return boolean ok, string|nil why
exports("stopSpectating", function(playerId)
    return BattleStands.exit(id(playerId))
end)

--@ The leader of a gang challenges another one, with the options of createRoom. a can be left out by whoever leads only one gang
---@return integer|false id, string|nil why
exports("sendChallenge", function(playerId, options)
    if type(options) ~= "table" then
        return false, "bad_room"
    end
    local sent, why = BattleChallenge.send(id(playerId), BattleRules.raw(options, Book.settings))
    return sent or false, why
end)

---@return string|false code of the room that opened, string|nil why
exports("acceptChallenge", function(playerId, challenge)
    local code, why = BattleChallenge.accept(id(playerId), id(challenge))
    return code or false, why
end)

---@return boolean ok, string|nil why
exports("declineChallenge", function(playerId, challenge)
    return BattleChallenge.decline(id(playerId), id(challenge))
end)

---@return boolean ok, string|nil why
exports("withdrawChallenge", function(playerId, challenge)
    return BattleChallenge.withdraw(id(playerId), id(challenge))
end)

---@param gang integer|nil only the ones of this gang
---@return table[] { id, a, b, mode, arena, size, need, by, left }, left in seconds
exports("getChallenges", function(gang)
    return BattleChallenge.all(id(gang))
end)

--@ Prizes somebody won and does not have yet
---@param identifier string
---@return table[] { code, things = { { kind = 1 for an item and 2 for money, name, count }, ... }, made }
exports("getPrizes", function(identifier)
    return type(identifier) == "string" and BattleRewards.waits(identifier) or {}
end)

---@return string|nil code of the match somebody watches
exports("getSpectated", function(playerId)
    local show = BattleStands.of(id(playerId))
    return show and show.code or nil
end)

---@return integer[] player ids of everybody who watches a match
exports("getSpectators", function(code)
    return BattleStands.viewers(BattleCode.read(code))
end)

--@ What the council can put right in a match that runs. raise, spawn, arm, remove, swap and bring are about a person,
--@ time takes seconds, score "2:1", limits { [weapon name] = most }. remove, score, replay and cancel need a reason
---@param who number|string|nil a player id, or the identifier of somebody who was in the match
---@return boolean ok, string|nil why
exports("correct", function(code, name, who, value, reason)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room then
        return false, "no_room"
    end
    local place = nil
    for _, person in ipairs(room.people) do
        if who ~= nil and (person.who == who or person.id and person.id == id(who)) then
            place = person.place
        end
    end
    if name == "limits" and type(value) == "table" then
        local limits, now = {}, room.nextLimits or room.terms.limits
        for i, weapon in ipairs(BattleBook.settings.weapons.list) do
            limits[i] = value[weapon.name] or now[i]
        end
        value = limits
    end
    return Council.correct(room, name, place, value, reason, { identifier = "", name = GetInvokingResource() or GetCurrentResourceName() })
end)

--@ What players asked the council and nobody finished yet
---@param code string|nil only of this match
---@return table[] { id, code, name, side, round, text, by }
exports("getReports", function(code)
    return Chat.open(code and (BattleCode.read(code) or "") or nil)
end)

--@ Numbers of a player and rankings, see README. period is "day", "month", "season" or "ever", nothing is for ever.
--@ They wait for the database, and are up to Config.Ranking.keep seconds old

local function script()
    return GetInvokingResource() or GetCurrentResourceName()
end

local function someone(player, period)
    local identifier = Book.ready and Extra.who(player) or nil
    return identifier, identifier and Ranking.period(period) or nil
end

---@param player number|string server id or identifier
---@return table|nil { matches, wins, losses, rate, kills, deaths, assists, kda, revives, revived, damage, rounds, first, clutch, mvps, best, heads, points, extra = { points, [registered name] } }
exports("getStats", function(player, period)
    local identifier, span = someone(player, period)
    if not span then
        return nil
    end
    local ok, sum = Ranking.sum(identifier, span)
    if not ok then
        return nil
    end
    local out = {}
    for _, name in ipairs({ "matches", "wins", "losses", "rate", "kills", "deaths", "assists", "kda", "revives", "revived", "damage", "rounds", "first", "clutch", "mvps", "best", "heads", "points" }) do
        out[name] = sum[name]
    end
    out.extra = {}
    for name, amount in pairs(sum.more) do
        out.extra[name] = amount
    end
    return out
end)

---@return table|nil per round { kills, damage, assists, revives, survived, first }, survived and first are 0 to 1
exports("getAverages", function(player, period)
    local identifier, span = someone(player, period)
    if not span then
        return nil
    end
    local ok, sum = Ranking.sum(identifier, span)
    if not ok then
        return nil
    end
    local out = {}
    for i, value in ipairs(BattleBoards.averages(sum)) do
        out[BattleBoards.AVERAGES[i]] = value
    end
    return out
end)

---@param weapon string|nil all of them without
---@return table|nil { weapon, kills, rounds, deaths, damage, heads, matches, share }, or a list of them. share is their part of all kills, 0 to 1
exports("getWeapon", function(player, weapon, period)
    local identifier, span = someone(player, period)
    if not span then
        return nil
    end
    local ok, rows = Ranking.arms(identifier, span)
    if not ok then
        return nil
    end
    local all, out = 0, {}
    for _, row in ipairs(rows) do
        all = all + row.kills
    end
    for i, row in ipairs(rows) do
        out[i] = {
            weapon = row.weapon, kills = row.kills, rounds = row.rounds, deaths = row.deaths, damage = row.damage, heads = row.heads, matches = row.matches, share = row.kills / math.max(1, all),
        }
        if weapon and row.weapon == weapon then
            return out[i]
        end
    end
    if weapon then
        return { weapon = weapon, kills = 0, rounds = 0, deaths = 0, damage = 0, heads = 0, matches = 0, share = 0 }
    end
    return out
end)

---@param limit integer|nil 10 without
---@return table[]|nil { identifier, name, kills, rounds, deaths, all }
exports("getWeaponRanking", function(weapon, period, limit)
    local span = Book.ready and type(weapon) == "string" and Ranking.period(period)
    if not span then
        return nil
    end
    local ok, rows = Ranking.weapon(weapon, { period = span })
    local out = {}
    for i = 1, ok and math.min(#rows, Ranking.count(limit)) or 0 do
        local row = rows[i]
        out[i] = { identifier = row.identifier, name = row.name, kills = row.kills, rounds = row.rounds, deaths = row.deaths, all = row.all }
    end
    return ok and out or nil
end)

---@param kind string "gangs", or for players "points", "kda", "kills", "rate", "revives", "mvps" or a registered number
---@return table[]|nil { gang or identifier, name, matches, wins, losses, points, ... }
exports("getRanking", function(kind, period, limit)
    local span = Book.ready and Ranking.period(period)
    if not span or kind ~= "gangs" and not BattleBoards.SORT[kind] and not Extra.known(kind) then
        return nil
    end
    local ok, rows
    if kind == "gangs" then
        ok, rows = Ranking.gangs({ period = span })
    else
        ok, rows = Ranking.players({ period = span, sort = kind })
    end
    local out = {}
    for i = 1, ok and math.min(#rows, Ranking.count(limit)) or 0 do
        out[i] = {}
        for key, value in pairs(rows[i]) do
            out[i][key] = value
        end
    end
    return ok and out or nil
end)

---@return table|nil a match that is over, with its rounds and people
exports("getMatch", function(code)
    return Book.ready and BattleArchive.get(code) or nil
end)

---@return table[]|nil { code, mode, arena, side, scoreA, scoreB, winner, ended, kills, deaths, assists, revives, damage, mvp }, newest first
exports("getMatches", function(player, limit)
    local identifier = Book.ready and Extra.who(player)
    if not identifier then
        return nil
    end
    local ok, rows = Ranking.line(identifier, math.max(1, math.min(50, id(limit) or 10)))
    local out = {}
    for i, row in ipairs(ok and rows or {}) do
        out[i] = {
            code = row.code, mode = BattleRules.MODES[row.mode], arena = row.arena, side = row.side, scoreA = row.scoreA, scoreB = row.scoreB, winner = row.winner, ended = row.ended, kills = row.kills,
            deaths = row.deaths, assists = row.assists, revives = row.revives, damage = row.damage, mvp = row.mvp,
        }
    end
    return ok and out or nil
end)

--@ Puts the result of a match right that is over
---@return boolean ok, string|nil why
exports("amendMatch", function(code, scoreA, scoreB, reason)
    return BattleArchive.amend(code, scoreA, scoreB, reason, { identifier = "", name = script() })
end)

--@ Points of your script. The same ref again counts once and answers true, "counted". Always give one: without it nobody knows whether a
--@ call that failed was written
---@param player number|string server id or identifier
---@param ref string|integer|nil
---@return boolean ok, string|nil why
exports("addPoints", function(player, amount, reason, ref)
    amount = id(amount)
    if not amount or amount < 1 then
        return false, "bad_amount"
    end
    return Extra.add(nil, player, amount, reason, ref, script())
end)

exports("removePoints", function(player, amount, reason, ref)
    amount = id(amount)
    if not amount or amount < 1 then
        return false, "bad_amount"
    end
    return Extra.add(nil, player, -amount, reason, ref, script())
end)

--@ Rank points of a gang, they go to raven_gangsystem
exports("addGangPoints", function(gangId, amount, reason, ref)
    return Extra.gang(gangId, amount, reason, ref, script())
end)

--@ A number of your own. It is on the page of a player, and players can be sorted by it. Call it each time your script starts
---@param name string letters, digits and _
---@param label string
---@return boolean ok, string|nil why
exports("registerStat", function(name, label)
    return Extra.register(name, label, script())
end)

---@param amount integer below 0 takes away
---@return boolean ok, string|nil why
exports("addStat", function(player, name, amount, ref)
    return Extra.add(type(name) == "string" and name or "", player, amount, nil, ref, script())
end)

---@param name string from Config.Buffs
---@param seconds number|nil
---@return boolean ok, string|nil why
exports("setBuff", function(playerId, name, seconds)
    return Buffs.set(id(playerId), name, seconds)
end)

---@return boolean ok, string|nil why
exports("clearBuff", function(playerId, name)
    return Buffs.clear(id(playerId), name)
end)
