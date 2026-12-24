GangCar = {}

--@ Who may take a vehicle of the gang, and what its history can say

local Car = GangCar

--@ The number is saved, so an entry keeps its place forever and new ones go to the end
local LIST <const> = { "lent", "given", "back", "out", "in", "pound", "drop", "gone", "lock", "unlock", "rules" }

local ids = {}
for i, name in ipairs(LIST) do
    ids[name] = i
end
Car.LIST = LIST

function Car.id(name)
    return ids[name]
end

--@ Whether the rule of one vehicle lets a member take it. The right car_take is asked for beside it
---@param rule table|nil { least = name of a rank, people = { [identifier] = true } }, without least everybody
function Car.may(kind, rule, member)
    if not rule or not rule.least or member.rank == 1 and not member.reserve then
        return true
    end
    if rule.people and rule.people[member.identifier] then
        return true
    end
    --@ A rank that left the config lets nobody in but the leader
    local place = kind.rankOf[rule.least]
    return place ~= nil and not member.reserve and member.rank <= place
end

---@param given table { least = number of a rank or false, people = { number of a member, ... } }
---@param members table<integer, table>
---@return table|nil rule, string|nil why
function Car.read(kind, given, members)
    if type(given) ~= "table" then
        return nil, "failed"
    end
    if not given.least then
        return {}
    end
    local rank = math.type(given.least) == "integer" and kind.ranks[given.least]
    if not rank then
        return nil, "bad_rank"
    end
    local people = {}
    for _, n in ipairs(type(given.people) == "table" and given.people or {}) do
        if members[n] then
            people[members[n].identifier] = true
        end
    end
    return { least = rank.name, people = next(people) and people or nil }
end

--@ How many vehicles fit
function Car.room(tier, most)
    return tier.cars or most
end

return Car
