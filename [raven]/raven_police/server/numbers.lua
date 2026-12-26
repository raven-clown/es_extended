PoliceNumbers = {}

--@ Numbers for everything that is written down, never the same one twice, and numbers that stand for people while the server runs

local Numbers = PoliceNumbers

local last = 0
local numbers, people = {}, {}

--@ Cases, records, warrants and every change of a sentence share one count
---@return integer
function Numbers.next()
    last = RavenMarks.stamp(last, os.time())
    return last
end

--@ Goes on after the highest one in the tables
function Numbers.start(highest)
    last = math.max(last, highest)
end

--@ A page never gets an identifier, only this number. It is good until a restart
---@return integer
function Numbers.of(identifier)
    if not numbers[identifier] then
        people[#people + 1] = identifier
        numbers[identifier] = #people
    end
    return numbers[identifier]
end

---@return string|nil identifier
function Numbers.who(number)
    return people[math.tointeger(number) or 0]
end

return Numbers
