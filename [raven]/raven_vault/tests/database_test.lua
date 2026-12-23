local calls = {}

local function record(kind)
    return { await = function(sql, params)
        calls[#calls + 1] = { kind, sql:gsub("%s+", " "), params }
    end }
end

MySQL = { query = record("query"), single = record("single"), update = record("update"), scalar = record("scalar"), ready = function(fn) fn() end }
Config = {}
load_module("raven_vault/config/config.database.lua")

test("saving_writes_every_row_in_one_statement", function()
    calls = {}
    Config.DatabaseSave({ { "a", "{1}", "{2}", "{3}" }, { "b", "{4}", "{5}", "{6}" } })
    eq(#calls, 1)
    eq(calls[1][2], "INSERT INTO `raven_vault` (`id`, `items`, `accounts`, `weapons`) VALUES (?, ?, ?, ?), (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)")
    eq(calls[1][3], { "a", "{1}", "{2}", "{3}", "b", "{4}", "{5}", "{6}" })
end)

test("a_name_is_looked_up_as_it_is_written", function()
    calls = {}
    Config.DatabaseFind("items", "lock_pick%", "", 500)
    eq(calls[1][3], { "", '%"lock\\_pick\\%"%' })
    eq(calls[1][2], "SELECT `id` AS `id` FROM `raven_vault` WHERE `id` > ? AND `items` LIKE ? ORDER BY `id` LIMIT 500")
end)

test("lists_go_in_as_one_parameter", function()
    calls = {}
    Config.DatabaseLoadMany({ "a", "b" })
    Config.DatabaseDelete({ "a", "b" })
    eq(calls[1][3], { { "a", "b" } })
    eq(calls[2][2], "DELETE FROM `raven_vault` WHERE `id` IN (?)")
end)

test("owned_vaults_members_and_history_go_in_as_parameters", function()
    calls = {}
    Config.DatabaseOwnedSave({ { "a", "family", "char:1", "Name", "Home", 2, 1, 5 } })
    Config.DatabaseMembersSave({ { "a", "char:2", "B", 3 }, { "a", "char:3", "C", 1 } })
    Config.DatabaseHistoryAdd({ { "a", 9, "char:2", "B", 1, 1, "bread", 4 } })
    eq(calls[1][3], { "a", "family", "char:1", "Name", "Home", 2, 1, 5 })
    eq(calls[1][2]:find("`owner` = VALUES(`owner`)", 1, true) ~= nil, true)
    eq(calls[2][3], { "a", "char:2", "B", 3, "a", "char:3", "C", 1 })
    eq(calls[2][2]:find("VALUES (?, ?, ?, ?), (?, ?, ?, ?) ON DUPLICATE", 1, true) ~= nil, true)
    eq(calls[3][3], { "a", 9, "char:2", "B", 1, 1, "bread", 4 })
end)

test("a_deleted_vault_goes_first_and_its_history_a_little_at_a_time", function()
    calls = {}
    Config.DatabaseOwnedDelete("a")
    Config.DatabaseHistoryForget("a", 2000)
    eq(calls[1][2], "DELETE FROM `raven_vault_owned` WHERE `id` = ?")
    eq(calls[3], { "update", "DELETE FROM `raven_vault_history` WHERE `vault` = ? LIMIT 2000", { "a" } })
end)

test("history_is_read_from_the_last_line_on_and_narrowed_down", function()
    calls = {}
    Config.DatabaseHistoryRead("a", 0, 30)
    Config.DatabaseHistoryRead("a", 77, 30, "char:2", 1)
    eq(calls[1][3], { "a" })
    eq(calls[2][3], { "a", 77, "char:2", 1 })
    eq(calls[2][2]:match("WHERE .+$"), "WHERE `vault` = ? AND `n` < ? AND `identifier` = ? AND `act` = ? ORDER BY `n` DESC LIMIT 30")
end)
