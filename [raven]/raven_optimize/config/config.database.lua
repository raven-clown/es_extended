--@ Every database call of raven_optimize goes through this file

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

--@ { { name, type, primary } } for every column, {} when there is no such table
function Config.DatabaseColumns(name)
    local rows = MySQL.query.await(
        "SELECT `COLUMN_NAME` AS `name`, `DATA_TYPE` AS `type`, `COLUMN_KEY` AS `key` FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ?",
        { name }) or {}
    for i = 1, #rows do
        rows[i] = { name = rows[i].name, type = tostring(rows[i].type):lower(), primary = rows[i].key == "PRI" }
    end
    return rows
end

--@ What makes a row old. rule.kind is "date", "day", "seconds" or "ms", rule.age is in seconds. A day without
--@ a time counts from its end. A number too small for its unit (before 2001 in seconds) is not a time and stays
local OLD <const> = {
    date = "`%s` > '1971-01-01' AND `%s` < NOW() - INTERVAL %d SECOND",
    day = "`%s` > '1971-01-01' AND `%s` < CURDATE() - INTERVAL CEIL(%d / 86400) DAY",
    seconds = "`%s` >= 1000000000 AND `%s` < UNIX_TIMESTAMP() - %d",
    ms = "`%s` >= 100000000000 AND `%s` < (UNIX_TIMESTAMP() - %d) * 1000",
}

local function old(rule)
    local text = OLD[rule.kind]:format(rule.column, rule.column, rule.age)
    return rule.where and ("%s AND (%s)"):format(text, rule.where) or text
end

--@ The newest number in the time column, to see that it is what the rule says
function Config.DatabaseNewest(rule)
    return tonumber(MySQL.scalar.await(("SELECT MAX(`%s`) FROM `%s`"):format(rule.column, rule.table)))
end

function Config.DatabaseCount(rule)
    return tonumber(MySQL.scalar.await(("SELECT COUNT(*) FROM `%s` WHERE %s"):format(rule.table, old(rule)))) or 0
end

--@ The keys of the next old rows, in order. after is the last key of the step before
function Config.DatabaseOld(rule, after, limit)
    local sql, params = ("SELECT `%s` AS `id` FROM `%s` WHERE %s"):format(rule.key, rule.table, old(rule)), {}
    if after ~= nil then
        sql, params = ("%s AND `%s` > ?"):format(sql, rule.key), { after }
    end
    local rows = MySQL.query.await(("%s ORDER BY `%s` LIMIT %d"):format(sql, rule.key, limit), params) or {}
    local ids = {}
    for i = 1, #rows do
        ids[i] = rows[i].id
    end
    return ids
end

--@ Looks at the age again, a row that was renewed meanwhile stays. Returns how many rows are gone
function Config.DatabaseDelete(rule, ids)
    return tonumber(MySQL.update.await(("DELETE FROM `%s` WHERE `%s` IN (?) AND %s"):format(rule.table, rule.key, old(rule)), { ids })) or 0
end
