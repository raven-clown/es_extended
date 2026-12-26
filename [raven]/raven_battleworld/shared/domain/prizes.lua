BattlePrizes = {}

--@ Who gets which prize for a match

local Prizes, Read = BattlePrizes, BattleRead

Prizes.ITEM, Prizes.MONEY = 1, 2

--@ More than that is a mistake in the config
local MOST <const> = 1000000000

local function things(say, where, raw)
    local out = {}
    for i, entry in ipairs(Read.table(say, where, raw)) do
        entry = type(entry) == "table" and entry or {}
        local item, account = entry.item, entry.account
        local count = math.tointeger(tonumber(entry.count))
        local name = type(item) == "string" and item or type(account) == "string" and account or nil
        if not name or item and account or not count or count < 1 or count > MOST then
            say("%s: the entry %d needs an item or an account, and a count", where, i)
        else
            out[#out + 1] = { kind = item and Prizes.ITEM or Prizes.MONEY, name = name, count = count }
        end
    end
    return out
end

---@param features table from BattleFeatures.read
---@param say fun(text: string, ...: any)
---@return table|false
function Prizes.read(say, raw, features)
    if not features.prizes then
        return false
    end
    raw = Read.table(say, "Config.Prizes", raw)
    local modes = Read.table(say, "Config.Prizes.modes", raw.modes)
    local out = {
        modes = { modes.gangs ~= false, modes.citizens ~= false, modes.open == true }, ranked = raw.ranked ~= false,
        least = Read.whole(say, "Config.Prizes.least", raw.least, 3, 1, 30), rounds = Read.number(say, "Config.Prizes.rounds", raw.rounds, 0.5, 0, 1),
        each = Read.whole(say, "Config.Prizes.each", raw.each, 3, 0, 1000), winner = things(say, "Config.Prizes.winner", raw.winner), mvp = things(say, "Config.Prizes.mvp", raw.mvp),
    }
    if out.ranked and not features.points then
        say("Config.Prizes.ranked needs Config.Features.points, there are no prizes until one of them is changed")
        return false
    elseif #out.mvp > 0 and not features.mvp then
        say("Config.Prizes.mvp needs Config.Features.mvp, there is no prize for the best player")
        out.mvp = {}
    end
    return out
end

--@ The same thing twice is one thing
local function join(lists)
    local out, places = {}, {}
    for _, list in ipairs(lists) do
        for _, thing in ipairs(list) do
            local key = thing.kind .. thing.name
            local place = places[key]
            if place then
                out[place].count = out[place].count + thing.count
            else
                places[key], out[#out + 1] = #out + 1, { kind = thing.kind, name = thing.name, count = thing.count }
            end
        end
    end
    return out
end

---@param rules table from BattlePrizes.read
---@param match table { mode, walkover, ranked, winner, played = { a, b }, rounds, mvp = identifier or nil }
---@param people table[] { identifier, side, rounds }
---@return table[] { identifier, things }
function Prizes.of(rules, match, people)
    local out = {}
    if match.walkover or not rules.modes[match.mode] or rules.ranked and not match.ranked or math.min(match.played[1], match.played[2]) < rules.least then
        return out
    end
    for _, person in ipairs(people) do
        if person.rounds > 0 and person.rounds >= match.rounds * rules.rounds then
            local list = join({ person.side == match.winner and rules.winner or {}, person.identifier == match.mvp and rules.mvp or {} })
            if #list > 0 then
                out[#out + 1] = { identifier = person.identifier, things = list }
            end
        end
    end
    return out
end

--@ What a row of the table says, whatever somebody did to it
---@return table[]
function Prizes.things(raw)
    local out = {}
    for _, thing in ipairs(type(raw) == "table" and raw or {}) do
        local count = type(thing) == "table" and math.tointeger(tonumber(thing.count))
        if count and count > 0 and type(thing.name) == "string" and (thing.kind == Prizes.ITEM or thing.kind == Prizes.MONEY) then
            out[#out + 1] = { kind = thing.kind, name = thing.name, count = count }
        end
    end
    return out
end

return Prizes
