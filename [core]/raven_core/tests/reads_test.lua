local exported, admins

local function boot()
    exported, admins = {}, {}
    Config = {}
    ESX = { Players = {}, AccountsIndex = { money = 1, bank = 2, black_money = 3 } }
    Core = {
        IsPlayerAdmin = function(id) return admins[id] == true end,
        CountItem = function(xPlayer, name) return xPlayer.inventory[name] and xPlayer.inventory[name].count or 0 end,
    }
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    load_module("raven_core/server/modules/reads.lua")
end

local function join(id, opts)
    opts = opts or {}
    local xPlayer = {
        source = id,
        identifier = opts.identifier or ("char1:" .. id),
        name = opts.name or ("Player " .. id),
        group = opts.group or "user",
        job = { id = 3, name = "police", label = "Police", grade = 2, grade_name = "sergeant", grade_label = "Sergeant", grade_salary = 500, onDuty = true },
        accounts = {
            { name = "money", money = 100, label = "Cash", index = 1 },
            { name = "bank", money = 2500, label = "Bank", index = 2 },
            { name = "black_money", money = 0, label = "Dirty", index = 3 },
        },
        inventory = {
            bread = { name = "bread", count = 3, label = "Bread", weight = 1 },
            water = { name = "water", count = 1, label = "Water", weight = 1 },
        },
        weight = 4,
        maxWeight = 24,
        getMoney = function() error("exports must not call methods") end,
    }
    ESX.Players[id] = xPlayer
    return xPlayer
end

test("identity_reads_return_plain_values", function()
    boot()
    join(1, { identifier = "char1:abc", name = "Ann", group = "admin" })
    eq(exported.getIdentifier(1), "char1:abc")
    eq(exported.getName(1), "Ann")
    eq(exported.getGroup(1), "admin")
end)

test("unknown_players_read_as_nil", function()
    boot()
    join(1)
    for _, name in ipairs({ "getIdentifier", "getName", "getGroup", "getJob", "getMoney", "getAccounts", "getItemCount", "getItemCounts", "isAdmin" }) do
        eq(exported[name](2, "bread"), nil, name)
        eq(exported[name](nil), nil, name .. " nil id")
    end
    eq(exported.getFields(2, { "identifier" }), nil)
end)

test("string_ids_are_accepted", function()
    boot()
    join(7, { identifier = "char1:x" })
    eq(exported.getIdentifier("7"), "char1:x")
    eq(exported.getMoney("7"), 100)
end)

test("a_player_being_dropped_is_still_answered_and_marked", function()
    boot()
    local p = join(1)
    eq(exported.getFields(1, { "identifier", "dropping" }), { identifier = "char1:1", dropping = false })
    p.dropping = true
    eq(exported.getIdentifier(1), "char1:1")
    eq(exported.getMoney(1), 100)
    eq(exported.getFields(1, { "identifier", "dropping" }), { identifier = "char1:1", dropping = true })
end)

test("getJob_returns_a_copy", function()
    boot()
    local p = join(1)
    local job = exported.getJob(1)
    eq(job, { id = 3, name = "police", label = "Police", grade = 2, grade_name = "sergeant", grade_label = "Sergeant", grade_salary = 500, onDuty = true })
    eq(rawequal(job, p.job), false)
    job.name = "changed"
    eq(p.job.name, "police")
end)

test("getMoney_reads_one_account", function()
    boot()
    join(1)
    eq(exported.getMoney(1), 100)
    eq(exported.getMoney(1, "money"), 100)
    eq(exported.getMoney(1, "bank"), 2500)
    eq(exported.getMoney(1, "Bank"), 2500)
    eq(exported.getMoney(1, "black_money"), 0)
    eq(exported.getMoney(1, "gold"), nil)
    eq(exported.getMoney(1, 5), nil)
end)

test("getAccounts_returns_a_name_to_money_map", function()
    boot()
    local p = join(1)
    local accounts = exported.getAccounts(1)
    eq(accounts, { money = 100, bank = 2500, black_money = 0 })
    accounts.money = 1
    eq(p.accounts[1].money, 100)
end)

test("getItemCount_is_zero_for_items_not_held", function()
    boot()
    join(1)
    eq(exported.getItemCount(1, "bread"), 3)
    eq(exported.getItemCount(1, "phone"), 0)
    eq(exported.getItemCount(1, nil), 0)
end)

test("getItemCounts_reads_a_list_or_everything", function()
    boot()
    join(1)
    eq(exported.getItemCounts(1, { "bread", "phone" }), { bread = 3, phone = 0 })
    eq(exported.getItemCounts(1), { bread = 3, water = 1 })
end)

test("getItemCounts_skips_names_that_are_not_strings", function()
    boot()
    join(1)
    eq(exported.getItemCounts(1, { "bread", nil, "water" }), { bread = 3, water = 1 })
    eq(exported.getItemCounts(1, { 0 / 0, "bread" }), { bread = 3 })
end)

test("getItemCounts_skips_empty_entries", function()
    boot()
    local p = join(1)
    p.inventory.water.count = 0
    eq(exported.getItemCounts(1), { bread = 3 })
end)

test("getFields_returns_only_the_fields_asked_for", function()
    boot()
    local p = join(1, { identifier = "char1:a", group = "mod" })
    admins[1] = true
    local fields = exported.getFields(1, { "identifier", "group", "job", "accounts", "items", "weight", "maxWeight", "isAdmin", "name" })
    eq(fields, {
        identifier = "char1:a",
        group = "mod",
        name = "Player 1",
        job = { id = 3, name = "police", label = "Police", grade = 2, grade_name = "sergeant", grade_label = "Sergeant", grade_salary = 500, onDuty = true },
        accounts = { money = 100, bank = 2500, black_money = 0 },
        items = { bread = 3, water = 1 },
        weight = 4,
        maxWeight = 24,
        isAdmin = true,
    })
    eq(rawequal(fields.job, p.job), false)
end)

test("getFields_takes_one_name_and_skips_unknown_ones", function()
    boot()
    join(1)
    eq(exported.getFields(1, "identifier"), { identifier = "char1:1" })
    eq(exported.getFields(1, { "inventory", "getMoney", "license", "identifier" }), { identifier = "char1:1" })
    eq(exported.getFields(1, 5), {})
    eq(exported.getFields(1), {})
end)

test("isAdmin_asks_the_core", function()
    boot()
    join(1)
    join(2)
    admins[2] = true
    eq(exported.isAdmin(1), false)
    eq(exported.isAdmin(2), true)
end)
