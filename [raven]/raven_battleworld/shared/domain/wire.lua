BattleWire = {}

--@ How things travel. Only add new names and fields at the end

local Wire = BattleWire

--@ What a player asks for with raven_battleworld:do
Wire.DO = { join = 1, leave = 2, look = 3, ready = 4, base = 5, stop = 6, go = 7, cancel = 8, pause = 9, resume = 10, locker = 11, revive = 12, let = 13, table = 14, gangs = 15, lock = 16, dropset = 17, story = 18,
    watch = 19, unwatch = 20, claim = 21, done = 22, deaf = 23, stuck = 24, agree = 25 }
Wire.DOES = {}
for name, code in pairs(Wire.DO) do
    Wire.DOES[code] = name
end

Wire.STATE = { lobby = 1, running = 2 }

--@ A room in the list. a and b are Wire.side, left is ms until it starts or closes, counting says which of both
Wire.room = RavenRow.new({
    "code", "state", "mode", "arena", "size", "need", "a", "b", "countA", "countB", "scoreA", "scoreB", "round", "password", "left", "counting",
    "time", "field", "base", "final", "weapons", "locker", "revives", "friendly", "story", "win", "draw", "lose", "rank", "enough", "paused",
})

--@ color and logo are nil without one, id is 0 for people without a gang
Wire.side = RavenRow.new({ "id", "name", "tag", "color", "logo" })

--@ Somebody in a match. out is true once they are down, gone when they left
Wire.person = RavenRow.new({ "place", "id", "side", "name", "out", "gone", "rate" })

--@ The numbers of the table. arms are codes of weapons
Wire.stats = RavenRow.new({ "place", "kills", "deaths", "assists", "revives", "damage", "arms" })

--@ One person in the summary
Wire.last = RavenRow.new({ "place", "id", "side", "name", "kills", "deaths", "assists", "revives", "damage", "arms", "mvp", "award", "value", "points", "gone" })

--@ Health and armour in steps of five percent, together with the place in one number
function Wire.vitals(place, health, armour)
    return place << 10 | math.ceil(health / 5) << 5 | math.ceil(armour / 5)
end

---@return integer place, integer health, integer armour in percent
function Wire.readVitals(value)
    return value >> 10, (value >> 5 & 31) * 5, (value & 31) * 5
end

--@ Why a hand was emptied
Wire.HAND = { most = 1, banned = 2 }

--@ What a line of the log is about. From raise on it is what the council put right, and what raven_battleworld:fix asks for
Wire.LOG = {
    weapon = 1, pause = 2, resume = 3, cancel = 4, enter = 5, exit = 6, stuck = 7, raise = 8, spawn = 9, arm = 10, remove = 11, swap = 12, bring = 13, time = 14, score = 15, replay = 16,
    limits = 17,
}
Wire.LOGS = {}
for name, code in pairs(Wire.LOG) do
    Wire.LOGS[code] = name
end

--@ Whom a line of the chat is for
Wire.TO = { side = 1, council = 2 }

--@ What somebody asked the council. age in ms, by is who took it, mine is true for that one, here while the one who asked is in the match
Wire.report = RavenRow.new({ "id", "code", "place", "side", "name", "round", "text", "age", "by", "mine", "here" })

--@ The weapon in a hand together with the place of its owner, 0 is none
function Wire.hand(place, code)
    return place << 12 | code
end

---@return integer place, integer code
function Wire.readHand(value)
    return value >> 12, value & 4095
end

return Wire
