BattleReports = {}

--@ What players asked the council. One report for each person and match, whatever they write after it belongs to it. Times are in ms

local Reports = BattleReports

---@param settings table { remind, lines, most } remind in ms, lines kept of one report, most how many are kept at all
function Reports.new(settings)
    local self = {}
    local list, byKey, nextId = {}, {}, 0

    local function keyOf(code, who)
        return code .. ":" .. who
    end

    local function add(report, line)
        report.lines[#report.lines + 1] = line
        while #report.lines > settings.lines do
            --@ The first one says what it is about
            table.remove(report.lines, 2)
        end
    end

    local function erase(report)
        if byKey[keyOf(report.code, report.who)] == report then
            byKey[keyOf(report.code, report.who)] = nil
        end
        for i, other in ipairs(list) do
            if other == report then
                table.remove(list, i)
                return
            end
        end
    end

    ---@param from table { code, who, name, side, place, round, at }
    ---@return table report, boolean new
    function self.write(from, text, now)
        local key = keyOf(from.code, from.who)
        local report = byKey[key]
        if report then
            report.name, report.round, report.at = from.name, from.round, from.at
            add(report, { from = 0, name = from.name, text = text })
            return report, false
        end
        nextId = nextId + 1
        report = {
            id = nextId, code = from.code, who = from.who, name = from.name, side = from.side, place = from.place, round = from.round, at = from.at, made = now, text = text,
            by = nil, reminded = false, lines = {},
        }
        add(report, { from = 0, name = from.name, text = text })
        list[#list + 1], byKey[key] = report, report
        if #list > settings.most then
            --@ The oldest one nobody waits for, else the oldest
            local drop = list[1]
            for _, other in ipairs(list) do
                if other.by then
                    drop = other
                    break
                end
            end
            erase(drop)
        end
        return report, true
    end

    ---@return table|nil
    function self.get(id)
        for _, report in ipairs(list) do
            if report.id == id then
                return report
            end
        end
        return nil
    end

    ---@return table|nil
    function self.of(code, who)
        return byKey[keyOf(code, who)]
    end

    --@ The first one has it
    ---@param by table { who, name }
    ---@return boolean ok, string|nil why
    function self.claim(id, by)
        local report = self.get(id)
        if not report then
            return false, "no_report"
        elseif report.by and report.by.who ~= by.who then
            return false, "report_taken"
        end
        report.by = report.by or { who = by.who, name = by.name }
        return true
    end

    --@ Whoever had it left. Somebody else has to look
    ---@param code string|nil only of this match
    ---@return table[] reports that are free again
    function self.leave(who, now, code)
        local out = {}
        for _, report in ipairs(list) do
            if report.by and report.by.who == who and (not code or report.code == code) then
                report.by, report.reminded, report.made = nil, false, now
                out[#out + 1] = report
            end
        end
        return out
    end

    ---@return boolean ok, string|nil why
    function self.reply(id, by, text)
        local report = self.get(id)
        if not report then
            return false, "no_report"
        elseif not report.by or report.by.who ~= by.who then
            return false, "report_taken"
        end
        add(report, { from = 1, name = by.name, text = text })
        return true
    end

    ---@return table|nil report that is done
    function self.close(id)
        local report = self.get(id)
        if report then
            erase(report)
        end
        return report
    end

    --@ Nobody looked at them for a while. Each one is said once
    ---@return table[]
    function self.due(now)
        local out = {}
        for _, report in ipairs(list) do
            if not report.by and not report.reminded and now - report.made >= settings.remind then
                report.reminded = true
                out[#out + 1] = report
            end
        end
        return out
    end

    ---@param code string|nil only of this match
    ---@return table[] oldest first
    function self.all(code)
        local out = {}
        for _, report in ipairs(list) do
            if not code or report.code == code then
                out[#out + 1] = report
            end
        end
        return out
    end

    return self
end

return Reports
