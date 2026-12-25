AgencyPay = {}

--@ What a run of the pay gives to everybody. Only sums, nothing in here moves money

local Pay = AgencyPay

--@ How far a line of a run is. The numbers are saved, only add new ones at the end
--@   none    nothing to pay, what is left goes on into the next run
--@   open    on its way
--@   paid    the bank has it
--@   short   the account did not have it any more, or the bank never saw them. It goes on into the next run
--@   lost    nobody can get it: the character is gone, or it waited so long that the bank can not say any more whether it was paid
--@   shown   there is no bank, the leader pays by hand
Pay.NONE, Pay.OPEN, Pay.PAID, Pay.SHORT, Pay.LOST, Pay.SHOWN = 0, 1, 2, 3, 4, 5

Pay.EVERY = { "day", "week", "month" }
--@ The rules that can be changed in the game, next to s0, s1 and so on for an hour of each grade
Pay.FIELDS = { "share", "perCase", "bonus", "fund" }

local function toZero(value)
    return value < 0 and -math.floor(-value) or math.floor(value)
end

--@ When it is paid

---@param month integer may be 13, then it is the next January
---@return integer
local function lengthOf(year, month)
    return os.date("*t", os.time({ year = year, month = month + 1, day = 0, hour = 12 })).day
end

--@ The first time to pay after a moment
---@param after integer os.time
---@param rule table { every, day, hour, min } day is 1 (Monday) to 7 for a week and the day of the month for a month, a short month is paid on its last one
---@return integer|nil
function Pay.next(after, rule)
    if not rule.every then
        return nil
    end
    local now = os.date("*t", after)
    local function at(month, day)
        return os.time({ year = now.year, month = month, day = day, hour = rule.hour, min = rule.min, sec = 0 })
    end
    if rule.every == "month" then
        for month = now.month, now.month + 1 do
            local moment = at(month, math.min(rule.day, lengthOf(now.year, month)))
            if moment > after then
                return moment
            end
        end
        return at(now.month + 2, math.min(rule.day, lengthOf(now.year, now.month + 2)))
    end
    local step, day = 1, now.day
    if rule.every == "week" then
        step, day = 7, now.day + (rule.day - (now.wday + 5) % 7 - 1) % 7
    end
    local moment = at(now.month, day)
    return moment > after and moment or at(now.month, day + step)
end

--@ The last time to pay that is over already. A server that was off for weeks pays once for all of them
---@param since integer the end of the run before
---@return integer|nil
function Pay.due(since, now, rule)
    local due, moment = nil, Pay.next(since, rule)
    while moment and moment <= now do
        due, moment = moment, Pay.next(moment, rule)
    end
    return due
end

--@ Since when the most by hand counts: the last time to pay, no matter whether somebody paid in between. Without one it is seven days
---@return integer
function Pay.window(now, rule)
    return rule.every and Pay.due(now - 63 * 86400, now, rule) or now - 7 * 86400
end

--@ The rules. What a leader changed is one text, "share 50,s2 1700", in the table and on its way to the window

---@return table<string, integer>
function Pay.read(text)
    local out = {}
    for key, value in tostring(text or ""):gmatch("(%a+%d*) (%d+)") do
        out[key] = math.tointeger(tonumber(value))
    end
    return out
end

---@param changes table<string, integer>
---@return string
function Pay.write(changes)
    local keys, out = {}, {}
    for key in pairs(changes) do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    for i, key in ipairs(keys) do
        out[i] = ("%s %d"):format(key, changes[key])
    end
    return table.concat(out, ",")
end

--@ What an hour on duty is worth. A grade that is not in the list takes the one below it
---@param salary table<integer, integer>
---@return integer
function Pay.hourly(salary, grade)
    local best, value = nil, 0
    for of, amount in pairs(salary) do
        if of <= grade and (not best or of > best) then
            best, value = of, amount
        end
    end
    return value
end

--@ The rules of the config with what a leader changed. Each grade there is gets its own number, so changing one never moves the next one
---@param rules table see AgencySettings
---@param grades table[] { { grade }, ... }
---@param text string|nil
---@return table
function Pay.with(rules, grades, text)
    local out, salary = {}, {}
    for key, value in pairs(rules) do
        out[key] = value
    end
    for grade, value in pairs(rules.salary) do
        salary[grade] = value
    end
    for _, entry in ipairs(grades) do
        salary[entry.grade] = Pay.hourly(rules.salary, entry.grade)
    end
    out.salary = salary
    for key, value in pairs(Pay.read(text)) do
        local grade = math.tointeger(tonumber(key:match("^s(%d+)$")))
        if grade then
            salary[grade] = value
        elseif rules[key] ~= nil then
            out[key] = value
        end
    end
    return out
end

--@ What a leader wants to change
---@param text string "share 50,s2 1700"
---@param base table the rules of the config, with the grades
---@param before string|nil what was changed already
---@param limits table { share, perCase, bonus, salary, fund } the most each may be
---@return string|nil after nil when it is nothing a window sends
---@return table[]|nil what { { key, value, old }, ... } only what is really another one
function Pay.change(text, base, before, limits)
    if type(text) ~= "string" then
        return nil
    end
    local out, what, fields = Pay.read(before), {}, {}
    for _, key in ipairs(Pay.FIELDS) do
        fields[key] = true
    end
    for part in (text .. ","):gmatch("([^,]*),") do
        local key, number = part:match("^(%a+%d*) (%d+)$")
        local value, grade = math.tointeger(tonumber(number)), math.tointeger(tonumber(key and key:match("^s(%d+)$")))
        --@ "s01" is the same rule as "s1"
        key = grade and "s" .. grade or key
        local usual = grade and base.salary[grade] or fields[key] and base[key]
        if not value or not usual or value > limits[grade and "salary" or key] then
            return nil
        end
        local old = out[key] or usual
        if value ~= old then
            what[#what + 1] = { key = key, value = value, old = old }
        end
        out[key] = value ~= usual and value or nil
    end
    return Pay.write(out), what
end

--@ The sums

--@ Splits money between those who were there. What does not divide goes to the first one
---@param amount integer below 0 when a bill was cancelled
---@param taker integer percent of the first one when there are others
---@return integer[]
function Pay.split(amount, count, taker)
    local out, rest = { amount }, amount
    for i = 2, count do
        out[i] = toZero(amount * (100 - taker) / 100 / (count - 1))
        rest = rest - out[i]
    end
    out[1] = rest
    return out
end

--@ What is new about a piece of work since it was counted the last time. A bill that is taken back takes off what was given for it, no
--@ matter what the rules say today
---@param work table { id, at, paid, about, crew }
---@param before table|nil { paid, shared, taker } nil when it was never counted
---@param from integer work that was finished before it and never counted is from the time before the pay: its bill counts, but no bonus
---@return table|nil { id, at, paid, shared, taker, income, share, first, crew } nil when nothing is new
function Pay.count(work, before, rules, from)
    local was = before or { paid = 0, shared = 0, taker = rules.taker }
    if before and before.paid == work.paid then
        return nil
    end
    local income = work.paid - was.paid
    local shared = 0
    if income >= 0 then
        shared = was.shared + math.floor(income * rules.share / 100)
    elseif was.paid > 0 then
        shared = math.floor(was.shared * work.paid / was.paid)
    end
    return {
        id = work.id, at = work.at, paid = work.paid, shared = shared, taker = was.taker, income = income, share = shared - was.shared, first = not before and work.at >= from,
        about = work.about, crew = work.crew,
    }
end

--@ Whoever gets something for it. Nobody does for treating oneself, and nobody is there twice
local function present(work)
    local list, seen = {}, {}
    for _, member in ipairs(work.crew) do
        if member.member ~= work.about and not seen[member.member] then
            seen[member.member] = true
            list[#list + 1] = member
        end
    end
    return list
end

---@param all table { work = what Pay.count answers, worked = { { member, grade, seconds } }, extras = { { member, name, amount } }, carried = { { member, name, amount } } }
---@param rules table
---@return table[] lines { member, name, cases, share, bonus, seconds, salary, extra, carried, cut, total, pay } whoever gets most first
---@return integer income
---@return integer cases
function Pay.lines(all, rules)
    local known, lines, income, cases = {}, {}, 0, 0
    local function line(member, name)
        local entry = known[member]
        if not entry then
            entry = { member = member, name = name, cases = 0, share = 0, bonus = 0, seconds = 0, salary = 0, extra = 0, carried = 0 }
            known[member], lines[#lines + 1] = entry, entry
        end
        entry.name = entry.name or name
        return entry
    end
    for _, work in ipairs(all.work) do
        income = income + work.income
        local crew, counts = present(work), false
        local parts = Pay.split(work.share, #crew, work.taker)
        for i, member in ipairs(crew) do
            local to = line(member.member, member.name)
            to.share = to.share + parts[i]
            if work.first and member.counts then
                counts, to.cases = true, to.cases + 1
                if i == 1 or rules.helpers then
                    local quick = rules.within > 0 and member.seconds and member.seconds <= rules.within
                    to.bonus = to.bonus + rules.perCase + (quick and rules.bonus or 0)
                end
            end
        end
        cases = cases + (counts and 1 or 0)
    end
    for _, part in ipairs(all.worked) do
        local to = line(part.member)
        to.seconds, to.salary = to.seconds + part.seconds, to.salary + part.seconds * Pay.hourly(rules.salary, part.grade)
    end
    for _, field in ipairs({ "extra", "carried" }) do
        for _, entry in ipairs(all[field == "extra" and "extras" or field]) do
            local to = line(entry.member, entry.name)
            to[field] = to[field] + entry.amount
        end
    end
    for _, entry in ipairs(lines) do
        entry.salary = entry.salary // 3600
        local from = rules.from
        entry.cut = toZero(((from.share and entry.share or 0) + (from.bonus and entry.bonus or 0) + (from.salary and entry.salary or 0)) * rules.fund / 100)
        entry.total = entry.share + entry.bonus + entry.salary - entry.cut + entry.extra + entry.carried
        entry.pay = math.max(0, entry.total)
    end
    table.sort(lines, function(a, b)
        if a.total ~= b.total then
            return a.total > b.total
        end
        return a.member < b.member
    end)
    return lines, income, cases
end

--@ When the account does not have enough everybody gets the same part of it, and what is missing is theirs in the next run
---@param money integer|nil nil when it is not known, then nothing is changed
---@return integer need what all of them should get
function Pay.fit(lines, money)
    local need = 0
    for _, entry in ipairs(lines) do
        need = need + entry.pay
    end
    if money and need > money then
        local part = math.max(0, money) / need
        for _, entry in ipairs(lines) do
            entry.pay = math.floor(entry.pay * part)
        end
    end
    return need
end

--@ What a line of the run before still means for the next one: money that is missing, or below 0 what somebody owes
---@param line table { total, pay, state }
---@return integer
function Pay.left(line)
    return line.total - (line.state ~= Pay.NONE and line.state ~= Pay.SHORT and line.pay or 0)
end

return Pay
