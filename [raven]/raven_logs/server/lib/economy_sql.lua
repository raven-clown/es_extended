local Sql = {}
LogEconomySql = Sql

local HOUR <const> = 3600
local STEP <const> = LogId.floor(1)

--@ A vault or a trunk writes its own id as the place. A character changed while away does too, but its id is not one of a storage
local PEOPLE <const> = "REGEXP '^(char[0-9]+|license|license2|steam|discord|fivem|live|xbl|ip):'"
local STORAGE <const> = "COALESCE(`identifier` = `place` AND `identifier` LIKE '%:%' AND `identifier` NOT " .. PEOPLE .. ", 0)"
local EVENT <const> = "CONCAT(`resource`, ':', COALESCE(`event`, ''))"

--@ The numbers are the ones of LogEconomy. Takes the list of moves twice
local FLOW <const> = "CASE WHEN `peer` IS NULL THEN IF(`resource` IN (?) OR " .. EVENT .. " IN (?), 2, 0) "
    .. "WHEN `peer` = `identifier` THEN 2 WHEN `peer` LIKE '%:%' AND `peer` NOT " .. PEOPLE .. " OR " .. STORAGE .. " THEN 3 ELSE 1 END"

local SUMS <const> = "SUM(GREATEST(`delta`, 0)) AS `got`, SUM(GREATEST(-`delta`, 0)) AS `gave`, COUNT(*) AS `n`"
local ADD <const> = " ON DUPLICATE KEY UPDATE `got` = `%s`.`got` + VALUES(`got`), `gave` = `%s`.`gave` + VALUES(`gave`), `n` = `%s`.`n` + VALUES(`n`)"
local SAVED <const> = "SUM(`got`) AS `got`, SUM(`gave`) AS `gave`, SUM(`n`) AS `n`"

local function add(tbl)
    return (ADD:format(tbl, tbl, tbl))
end

---Adds the records of one hour to the totals. Every query but the last only works while the mark is still where it was, so
---the same hour sent twice counts once
---@param s table upto, from, to (ids, to is not in it), hour
---@param moves string[] scripts, or script:event, that only move things around
---@return table[] queries for one transaction
function Sql.roll(s, moves)
    local day = s.hour // 24
    local source = " FROM `raven_logs_items` JOIN `raven_logs_totals_state` AS `mark` ON `mark`.`key` = 1 AND `mark`.`upto` = ? "
        .. "WHERE `raven_logs_items`.`id` >= ? AND `raven_logs_items`.`id` < ?"
    local function totals(span, slot)
        return {
            query = "INSERT INTO `raven_logs_totals` (`span`, `kind`, `slot`, `name`, `resource`, `flow`, `got`, `gave`, `n`) "
                .. "SELECT ?, `kind`, ?, `name`, `resource`, " .. FLOW .. " AS `way`, " .. SUMS .. source
                .. " AND NOT (`peer` IS NOT NULL AND " .. STORAGE .. ") GROUP BY `kind`, `name`, `resource`, `way`" .. add("raven_logs_totals"),
            values = { span, slot, moves, moves, s.upto, s.from, s.to },
        }
    end
    return {
        { query = "SELECT `upto` FROM `raven_logs_totals_state` WHERE `key` = 1 FOR UPDATE", values = {} },
        totals(0, s.hour),
        totals(1, day),
        {
            query = "INSERT INTO `raven_logs_totals_people` (`day`, `kind`, `identifier`, `name`, `resource`, `flow`, `got`, `gave`, `n`) "
                .. "SELECT ?, `kind`, `identifier`, `name`, `resource`, " .. FLOW .. " AS `way`, " .. SUMS .. source
                .. " AND `identifier` IS NOT NULL AND NOT " .. STORAGE .. " GROUP BY `kind`, `identifier`, `name`, `resource`, `way`" .. add("raven_logs_totals_people"),
            values = { day, moves, moves, s.upto, s.from, s.to },
        },
        {
            query = "INSERT INTO `raven_logs_totals_players` (`day`, `kind`, `name`, `identifier`, `flow`, `got`, `gave`, `n`) "
                .. "SELECT ?, `kind`, IF(`kind` = 'account', `name`, '') AS `what`, `identifier`, " .. FLOW .. " AS `way`, " .. SUMS .. source
                .. " AND `identifier` IS NOT NULL AND NOT " .. STORAGE .. " GROUP BY `kind`, `what`, `identifier`, `way`" .. add("raven_logs_totals_players"),
            values = { day, moves, moves, s.upto, s.from, s.to },
        },
        { query = "UPDATE `raven_logs_totals_state` SET `upto` = ? WHERE `key` = 1 AND `upto` = ?", values = { s.to, s.upto } },
    }
end

local function filters(where, params, f)
    if f.names then
        where[#where + 1] = "`name` IN (?)"
        params[#params + 1] = f.names
    end
    if f.resource then
        where[#where + 1] = "`resource` = ?"
        params[#params + 1] = f.resource
    end
    return table.concat(where, " AND ")
end

---@param f table kind, names, resource, identifiers, from, to (slots, both included), hours
local function saved(f, what, group)
    local tbl, slot, params, where
    if f.identifiers then
        tbl, slot = "`raven_logs_totals_people`", "`day`"
        params = { f.identifiers, f.from, f.to, f.kind }
        where = filters({ "`identifier` IN (?)", "`day` BETWEEN ? AND ?", "`kind` = ?" }, params, f)
    else
        tbl, slot = "`raven_logs_totals`", "`slot`"
        params = { f.hours and 0 or 1, f.kind, f.from, f.to }
        where = filters({ "`span` = ?", "`kind` = ?", "`slot` BETWEEN ? AND ?" }, params, f)
    end
    what, group = what:gsub("@slot", slot), group:gsub("@slot", slot)
    return ("SELECT %s, %s FROM %s WHERE %s GROUP BY %s"):format(what, SAVED, tbl, where, group), params
end

function Sql.combos(f)
    return saved(f, "`name`, `resource`, `flow`", "`name`, `resource`, `flow`")
end

function Sql.total(f)
    return saved(f, "`flow`", "`flow`")
end

function Sql.series(f)
    return saved(f, "@slot AS `slot`, `flow`", "@slot, `flow`")
end

local ORDER <const> = {
    made = "SUM(IF(`flow` = 0, `got`, 0))",
    used = "SUM(IF(`flow` = 0, `gave`, 0))",
    got = "SUM(IF(`flow` = 1, `got`, 0))",
    gave = "SUM(IF(`flow` = 1, `gave`, 0))",
    took = "SUM(IF(`flow` = 3, `got`, 0))",
    put = "SUM(IF(`flow` = 3, `gave`, 0))",
}

---Who had the most of one measure
---@param by string made, used, got, gave, took or put
function Sql.people(f, by, limit)
    local params = { f.from, f.to, f.kind }
    local where = filters({ "`day` BETWEEN ? AND ?", "`kind` = ?" }, params, f)
    local columns = {}
    for _, name in ipairs(LogEconomy.MEASURES) do
        columns[#columns + 1] = ORDER[name] .. " AS `" .. name .. "`"
    end
    by = ORDER[by] and by or "made"
    local short = not f.resource and (f.kind == "account" or not f.names)
    return ("SELECT `identifier`, %s, SUM(`n`) AS `n` FROM `%s` WHERE %s GROUP BY `identifier` HAVING `%s` > 0 ORDER BY `%s` DESC LIMIT %d")
        :format(table.concat(columns, ", "), short and "raven_logs_totals_players" or "raven_logs_totals_people", where, by, by, limit), params
end

local function records(f)
    local params = { f.identifiers, LogId.floor(f.fromTime), LogId.floor(f.toTime), f.kind }
    return filters({ "`identifier` IN (?)", "`id` >= ?", "`id` < ?", "`kind` = ?" }, params, f), params
end

local function slotOf(offset, size)
    return ("(`id` + %d) DIV %d"):format(offset * STEP, size * STEP)
end

---Every hour of one player, from the records themselves
---@param f table identifiers, fromTime, toTime, kind, names, resource
function Sql.playerHours(f, offset, moves)
    local where, params = records(f)
    table.insert(params, 1, moves)
    table.insert(params, 1, moves)
    return ("SELECT %s AS `slot`, %s AS `flow`, %s FROM `raven_logs_items` WHERE %s GROUP BY 1, 2"):format(slotOf(offset, HOUR), FLOW, SUMS, where), params
end

---The last record of every slot and the very first one say what a player had
function Sql.balance(f, offset, size)
    local where, params = records({ identifiers = f.identifiers, fromTime = f.fromTime, toTime = f.toTime, kind = f.kind, names = f.names })
    local slot = slotOf(offset, size)
    local both = table.move(params, 1, #params, #params + 1, { table.unpack(params) })
    return ("SELECT %s AS `slot`, `identifier`, `name`, `after`, `delta` FROM `raven_logs_items` WHERE `id` IN ("
        .. "SELECT `last` FROM (SELECT MAX(`id`) AS `last` FROM `raven_logs_items` WHERE %s GROUP BY `identifier`, `name`, %s "
        .. "UNION SELECT MIN(`id`) FROM `raven_logs_items` WHERE %s GROUP BY `identifier`, `name`) AS `ends`) ORDER BY `id`")
        :format(slot, where, slot, where), both
end

---What there was in the city
---@param f table kind, names, from, to, hours
function Sql.held(f)
    return "SELECT `slot`, `name`, `amount` FROM `raven_logs_totals_held` WHERE `kind` = ? AND `name` IN (?) AND `span` = ? AND `slot` BETWEEN ? AND ? ORDER BY `slot`",
        { f.kind, f.names, f.hours and 0 or 1, f.from, f.to }
end

---Every hour or day something was counted in
function Sql.heldSlots(f)
    return "SELECT DISTINCT `slot` FROM `raven_logs_totals_held` WHERE `span` = ? AND `slot` BETWEEN ? AND ?", { f.hours and 0 or 1, f.from, f.to }
end

---What was counted takes the place of the last count of the same hour and day
---@param rows table[] { kind, name, amount, holders }
---@param page integer rows in one query
---@return table[] queries for one transaction
function Sql.saveHeld(rows, hour, page)
    local out = {}
    for span, slot in pairs({ [0] = hour, [1] = hour // 24 }) do
        out[#out + 1] = { query = "UPDATE `raven_logs_totals_held` SET `amount` = 0, `holders` = 0 WHERE `span` = ? AND `slot` = ?", values = { span, slot } }
        for from = 1, #rows, page do
            local marks, values = {}, {}
            for i = from, math.min(#rows, from + page - 1) do
                marks[#marks + 1] = "(?, ?, ?, ?, ?, ?)"
                for _, value in ipairs({ span, slot, rows[i][1], LogText.cut(rows[i][2], 64), rows[i][3], rows[i][4] }) do
                    values[#values + 1] = value
                end
            end
            out[#out + 1] = {
                query = "INSERT INTO `raven_logs_totals_held` (`span`, `slot`, `kind`, `name`, `amount`, `holders`) VALUES " .. table.concat(marks, ", ")
                    .. " ON DUPLICATE KEY UPDATE `amount` = VALUES(`amount`), `holders` = VALUES(`holders`)",
                values = values,
            }
        end
    end
    return out
end

return Sql
