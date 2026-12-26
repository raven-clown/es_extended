MedicCrew = {}

--@ Who went to a case, and what of it goes into their numbers

local Crew = MedicCrew

--@ The number is saved, only add new ones at the end
Crew.TOOK, Crew.HELPED, Crew.TREATED = 1, 2, 3

---@param seconds integer os.time
---@return integer day like 20261225
function Crew.day(seconds)
    return math.tointeger(tonumber(os.date("%Y%m%d", seconds)))
end

--@ Adds the crew, the times and the numbers to a case that is over. Times count from the moment a medic took it. Only who was there gets
--@ the case, the fee is written for whoever treated
---@param case table see insertCase in config.database.lua
---@param members table[]|nil { medic, name, taken, arrived } the first one took the case
---@param fresh nil|fun(medic: string): boolean whether it counts for somebody who was there and did not treat. nil takes what the case says
function Crew.fill(case, members, fresh)
    local crew, treated = {}, nil
    for i, member in ipairs(members or {}) do
        crew[i] = { medic = member.medic, name = member.name, role = i == 1 and Crew.TOOK or Crew.HELPED, taken = member.taken, arrived = member.arrived or 0 }
        treated = member.medic == case.medic and crew[i] or treated
    end
    local medic = case.medic and case.medic ~= "" and case.medic or nil
    if medic and not treated then
        treated = { medic = medic, name = case.medicName or "", role = Crew.TREATED, taken = 0, arrived = 0 }
        crew[#crew + 1] = treated
    end
    if treated and treated.arrived == 0 then
        treated.arrived = case.ended
    end
    case.crew, case.day = crew, Crew.day(case.ended)
    case.taken, case.arrived = crew[1] and crew[1].taken or 0, 0
    for _, member in ipairs(crew) do
        if member.arrived > 0 then
            case.arrived = case.arrived == 0 and member.arrived or math.min(case.arrived, member.arrived)
            local timed = member.taken > 0
            if medic then
                local counts = case.counts and true or false
                if fresh and member ~= treated then
                    counts = fresh(member.medic)
                end
                member.counts = counts
                member.sums = {
                    cases = counts and 1 or 0, arrivals = counts and timed and 1 or 0,
                    arrive = counts and timed and math.max(0, member.arrived - member.taken) or 0, finish = counts and timed and math.max(0, case.ended - member.taken) or 0,
                    fees = member == treated and case.fee or 0,
                }
            end
        end
    end
end

--@ Puts the rows of one case together
---@param rows table[] { id, at, paid, about, member, name, counts, taken, arrived } those of a case next to each other
---@return table[] see the export getWork
function Crew.work(rows)
    local out = {}
    for _, row in ipairs(rows) do
        local case = out[#out]
        if not case or case.id ~= row.id then
            case = { id = row.id, at = row.at, paid = row.paid, about = row.about, crew = {} }
            out[#out + 1] = case
        end
        case.crew[#case.crew + 1] = {
            member = row.member, name = row.name, counts = row.counts, seconds = row.taken > 0 and row.arrived >= row.taken and row.arrived - row.taken or nil,
        }
    end
    return out
end

return Crew
