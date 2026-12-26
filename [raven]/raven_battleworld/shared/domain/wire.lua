BattleWire = {}

--@ How things travel. Only add new names and fields at the end

local Wire = BattleWire

--@ What a player asks for with raven_battleworld:do
Wire.DO = { join = 1, leave = 2, look = 3, ready = 4, base = 5, stop = 6, go = 7, cancel = 8, pause = 9, resume = 10, locker = 11, revive = 12, let = 13, table = 14, gangs = 15, lock = 16, dropset = 17, story = 18 }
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

--@ What a line of the log is about. The first ones are shown to the council
Wire.LOG = { weapon = 1, pause = 2, resume = 3, cancel = 4 }

return Wire
