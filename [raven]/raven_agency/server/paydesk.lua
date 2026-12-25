--@ The page of the pay. Everybody gets their own line, everything else needs the right "pay"

local Board, People, Payroll, Wire = AgencyBoard, AgencyPeople, AgencyPayroll, AgencyWire
local reads <const>, asks <const>, may <const> = Board.reads, Board.asks, Board.may

local LINE <const> = { "name", "cases", "share", "bonus", "seconds", "salary", "extra", "carried", "cut", "total", "pay" }

local function pack(line, last)
    local row = { n = People.number(line.member), state = last and line.state or nil }
    for _, field in ipairs(LINE) do
        row[field] = line[field]
    end
    return Wire.pay.pack(row)
end

--@ options.last is the run before
function reads.pay(person, options)
    local name = person.agency
    if not Payroll.on(name) then
        return nil, "not_now"
    end
    local last, all = options.last == true, may(person, "pay")
    local run = Payroll.look(name, last)
    if not run and not last then
        return nil, "no_data"
    end
    local out = { all = all, now = os.time(), rows = {} }
    out.rules, out.coming, out.due = Payroll.rules(name)
    if not run then
        return out
    end
    out.from, out.till = run.started, run.ended
    for _, line in ipairs(run.lines) do
        if all or line.member == person.identifier then
            out.rows[#out.rows + 1] = pack(line, last)
        end
    end
    if last then
        out.over, out.by, out.bank = run.over, run.byName ~= "" and run.byName or nil, run.account ~= ""
    else
        out.bank = run.bank ~= false
        out.part = run.money and run.need > run.money and math.max(0, run.money) * 100 // run.need or nil
    end
    if all then
        out.income, out.cases = run.income, run.cases
    end
    return out
end

--@ What was added by hand for one member, with the reasons
function reads.slip(person, options)
    local identifier = People.who(options.n)
    if not Payroll.on(person.agency) then
        return nil, "not_now"
    elseif not identifier then
        return nil, "not_here"
    elseif identifier ~= person.identifier and not may(person, "pay") then
        return nil, "no_right"
    end
    local rows = Payroll.extras(person.agency, identifier, options.last == true)
    if not rows then
        return nil, "no_data"
    end
    local out = {}
    for i, extra in ipairs(rows) do
        out[i] = Wire.extra.pack({ at = extra.at, amount = extra.amount, reason = extra.reason, by = extra.byName })
    end
    return { rows = out }
end

local function told(playerId, key, ok, why)
    if ok then
        Config.FrameworkNotify(playerId, key, "success")
    end
    return ok and {} or nil, why
end

function asks.paynow(playerId, person)
    return told(playerId, "pay_now", Payroll.now(playerId, person.agency))
end

function asks.extra(playerId, person, options)
    local identifier = People.who(options.n)
    if not identifier then
        return nil, "not_here"
    elseif identifier == person.identifier then
        Config.FrameworkFlag(playerId, "tried to change their own pay")
        return nil, "not_self"
    end
    return told(playerId, "extra_done", Payroll.extra(playerId, person.agency, identifier, options.amount, options.reason))
end

function asks.rules(playerId, person, options)
    if type(options.change) ~= "string" then
        return nil, "bad_rules"
    end
    return told(playerId, "rules_done", Payroll.change(playerId, person.agency, options.change))
end
