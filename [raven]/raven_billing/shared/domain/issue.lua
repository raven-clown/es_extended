BillIssue = {}

--@ Who may write a bill, for what and how much. The server asks this with what it knows itself, the window only to show the limits

local Issue, Bill = BillIssue, BillBill

--@ The highest entry of a list by grade that the grade reaches: { [0] = 5000, [2] = 50000 } is 5000 for grade 1
---@return any
function Issue.byGrade(list, grade)
    local best, value = nil, nil
    for from, entry in pairs(list or {}) do
        if grade >= from and (not best or from > best) then
            best, value = from, entry
        end
    end
    return value
end

--@ The most one bill of this grade can be, nil when the grade writes none
---@param agency table of the book
function Issue.most(agency, grade)
    return Issue.byGrade(agency.grades, grade)
end

--@ Whether the grade is at least the given one. false is nobody
function Issue.reaches(from, grade)
    return type(from) == "number" and grade >= from
end

--@ Why somebody can not write bills right now
---@param who table { grade, duty }
---@return string|nil why
function Issue.barred(agency, who)
    if not Issue.most(agency, who.grade) then
        return "no_access"
    end
    if agency.duty and not who.duty then
        return "off_duty"
    end
    return nil
end

--@ Reads the lines a window sent: { { number of the template, amount }, { 0, amount, text } }
---@param limits table { lines, text, most }
---@return table[]|nil lines as they are saved, integer|string sum or why, any extra
---@return boolean|nil odd True for what the window can never send
function Issue.lines(agency, grade, raw, limits)
    if type(raw) ~= "table" or #raw > limits.lines then
        return nil, "refused", nil, true
    end
    if #raw == 0 then
        return nil, "no_reason"
    end
    local out, sum, seen = {}, 0, {}
    for i = 1, #raw do
        local line = raw[i]
        if type(line) ~= "table" or math.type(line[1]) ~= "integer" then
            return nil, "refused", nil, true
        end
        local amount = Bill.amount(line[2], limits.most)
        if not amount then
            return nil, "bad_amount"
        end
        if line[1] == 0 then
            if not Issue.reaches(agency.custom, grade) then
                return nil, "refused", nil, true
            end
            local text = Bill.text(line[3], limits.text)
            if not text then
                return nil, "no_reason"
            end
            out[#out + 1] = { false, amount, text }
        else
            local template = agency.templates[line[1]]
            if not template or seen[line[1]] then
                return nil, "refused", nil, true
            end
            seen[line[1]] = true
            if amount < template.min then
                return nil, "too_little", template.min
            elseif amount > template.max then
                return nil, "too_much", template.max
            end
            out[#out + 1] = { template.code, amount }
        end
        sum = sum + amount
    end
    local most = Issue.most(agency, grade)
    if not most then
        return nil, "no_access"
    elseif most > 0 and sum > most then
        return nil, "grade_most", most
    elseif sum > limits.most then
        return nil, "bad_amount"
    end
    return out, sum
end

local function same(lines, others)
    for _, line in ipairs(lines) do
        for _, other in ipairs(others) do
            if line[1] and line[1] == other[1] or not line[1] and not other[1] and line[3] == other[3] then
                return true
            end
        end
    end
    return false
end

--@ What the last hour says about the one who writes and the one who gets the bill
---@param now integer
---@param recent table[] bills of the last hour or longer: { uid, issuer, amount, created, state, lines }
---@param about table { uid, issuer, amount, lines }
---@param limits table { again = seconds, issuer = { count, sum }, target = { count, sum } }, 0 is no limit
---@return string|nil why, integer|nil minutes
function Issue.tooMuch(now, recent, about, limits)
    local wrote, got = { count = 0, sum = 0 }, { count = 0, sum = 0 }
    for _, bill in ipairs(recent) do
        if bill.state ~= Bill.CANCELLED and bill.state ~= Bill.DECLINED then
            local age = now - bill.created
            if bill.uid == about.uid and limits.again > 0 and age < limits.again and same(about.lines, bill.lines) then
                return "again", math.max(1, math.ceil((limits.again - age) / 60))
            end
            if age < 3600 then
                if bill.issuer == about.issuer then
                    wrote.count, wrote.sum = wrote.count + 1, wrote.sum + bill.amount
                end
                if bill.uid == about.uid then
                    got.count, got.sum = got.count + 1, got.sum + bill.amount
                end
            end
        end
    end
    local function over(entry, limit)
        return limit.count > 0 and entry.count + 1 > limit.count or limit.sum > 0 and entry.sum + about.amount > limit.sum
    end
    return over(wrote, limits.issuer) and "you_much" or over(got, limits.target) and "they_much" or nil
end

return Issue
