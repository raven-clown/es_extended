local calls = {}

local function record(kind)
    return { await = function(sql, params)
        calls[#calls + 1] = { kind, sql:gsub("%s+", " "), params }
    end }
end

MySQL = { query = record("query"), single = record("single"), update = record("update"), scalar = record("scalar"), ready = function(fn) fn() end }
Config = {}
load_module("raven_trunk/config/config.database.lua")

test("saving_writes_every_row_in_one_statement", function()
    calls = {}
    Config.DatabaseSave({ { "a", "{1}", "{2}", "{3}" }, { "b", "{4}", "{5}", "{6}" } })
    eq(#calls, 1)
    eq(calls[1][2], "INSERT INTO `raven_trunk` (`plate`, `items`, `accounts`, `weapons`) VALUES (?, ?, ?, ?), (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)")
    eq(calls[1][3], { "a", "{1}", "{2}", "{3}", "b", "{4}", "{5}", "{6}" })
end)

test("a_name_is_looked_up_as_it_is_written", function()
    calls = {}
    Config.DatabaseFind("items", "lock_pick%", "", 500)
    eq(calls[1][3], { "", '%"lock\\_pick\\%"%' })
    eq(calls[1][2], "SELECT `plate` AS `id` FROM `raven_trunk` WHERE `plate` > ? AND `items` LIKE ? ORDER BY `plate` LIMIT 500")
end)

test("lists_go_in_as_one_parameter", function()
    calls = {}
    Config.DatabaseLoadMany({ "a", "b" })
    Config.DatabaseDelete({ "a", "b" })
    eq(calls[1][3], { { "a", "b" } })
    eq(calls[2][2], "DELETE FROM `raven_trunk` WHERE `plate` IN (?)")
end)
