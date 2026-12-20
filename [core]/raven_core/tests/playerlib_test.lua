local w

local function copy(value)
    if type(value) == "function" then
        return nil
    end
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end

local function copyAll(...)
    local args = table.pack(...)
    for i = 1, args.n do
        args[i] = copy(args[i])
    end
    return table.unpack(args, 1, args.n)
end

local function dispatch(resource, name, ...)
    local list = w.handlers[name]
    if not list then
        return
    end
    local previous = w.invoker
    w.invoker = resource
    for i = 1, #list do
        list[i](copyAll(...))
    end
    w.invoker = previous
end

local methods = {}
for _, name in ipairs({ "getAccount", "addAccountMoney", "removeAccountMoney", "setAccountMoney", "addInventoryItem", "removeInventoryItem", "setJob", "setGroup" }) do
    methods[name] = load_module("raven_core/server/classes/player/functions/" .. name .. ".lua")
end

local function boot()
    w = { handlers = {}, exported = {}, calls = {}, invoker = nil, coreUp = true }

    Config = { Accounts = {}, RateLimits = {}, InventorySyncInterval = 50, Duty = { Enabled = false } }
    Core = {}
    ESX = {
        Players = {},
        AccountsIndex = { money = 1, bank = 2 },
        Items = {
            bread = { name = "bread", label = "Bread", weight = 1, limit = -1 },
            water = { name = "water", label = "Water", weight = 1, limit = -1 },
        },
        Jobs = {
            police = { id = 3, name = "police", label = "Police", grades = { ["0"] = { name = "cadet", label = "Cadet", salary = 100 }, ["2"] = { name = "sergeant", label = "Sergeant", salary = 500 } } },
            unemployed = { id = 1, name = "unemployed", label = "Unemployed", grades = { ["0"] = { name = "unemployed", label = "Unemployed", salary = 50 } } },
        },
        Trace = function() end,
        Math = { Round = function(v) return math.floor(v + 0.5) end },
    }
    ESX.DoesJobExist = function(job, grade) return ESX.Jobs[job] ~= nil and ESX.Jobs[job].grades[tostring(grade)] ~= nil end

    GetGameTimer = function() return 0 end
    SetTimeout = function() end
    RegisterNetEvent = function() end
    TriggerClientEvent = function() end
    TriggerLatentClientEvent = function() end
    ExecuteCommand = function() end
    AddEventHandler = function() end
    Player = function() return { state = { set = function() end } } end
    exports = setmetatable({}, { __call = function(_, name, fn) w.exported[name] = fn end })

    load_module("raven_core/server/modules/guard.lua")
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function() end
    Core.QueueInventorySync = function() end
    Core.HasDuty = function() return false end
    Core.AddPlayerToJob = function() end
    Core.RemovePlayerFromJob = function() end
    Core.IsPlayerAdmin = function() return false end
    Core.AnnouncePlayerGroup = function() end
    Core.CommandSuggestions = {}

    load_module("raven_core/server/modules/reads.lua")

    w.exported.RunStaticPlayerMethod = function(src, method, ...)
        local xPlayer = ESX.Players[src]
        if xPlayer then
            return xPlayer[method](...)
        end
    end

    TriggerEvent = function(name, ...)
        dispatch("raven_core", name, ...)
    end
end

local function startLib(beforeLib)
    IsDuplicityVersion = function() return true end
    GetInvokingResource = function() return w.invoker end
    AddEventHandler = function(name, fn)
        w.handlers[name] = w.handlers[name] or {}
        w.handlers[name][#w.handlers[name] + 1] = fn
    end
    exports = setmetatable({}, {
        __index = function(_, resource)
            return setmetatable({}, {
                __index = function(_, name)
                    return function(_, ...)
                        w.calls[#w.calls + 1] = resource .. ":" .. name
                        if resource ~= "raven_core" or not w.coreUp or not w.exported[name] then
                            error("No such export " .. name .. " in resource " .. resource)
                        end
                        return copyAll(w.exported[name](copyAll(...)))
                    end
                end,
            })
        end,
    })
    w.handlers = {}
    RavenPlayer = nil
    ESX.RawAddEventHandler = nil
    if beforeLib then
        beforeLib()
    end
    return load_module("raven_core/lib/player.lua")
end

local function listenFirst(name, fn)
    w.handlers[name] = w.handlers[name] or {}
    table.insert(w.handlers[name], 1, fn)
end

local function join(id, identifier)
    local self = {
        source = id,
        playerId = id,
        license = "license:" .. id,
        identifier = identifier or ("char1:" .. id),
        name = "P" .. id,
        group = "user",
        job = { id = 3, name = "police", label = "Police", grade = 2, grade_name = "sergeant", grade_label = "Sergeant", grade_salary = 500, onDuty = true },
        accounts = {
            { name = "money", money = 100, round = true, index = 1 },
            { name = "bank", money = 2500, round = true, index = 2 },
        },
        inventory = { bread = { name = "bread", count = 3, label = "Bread", weight = 1 } },
        weight = 3,
        maxWeight = 24,
        metadata = {},
    }
    self.triggerEvent = function() end
    for name, fn in pairs(methods) do
        self[name] = function(...) return fn(self, ...) end
    end
    ESX.Players[id] = self
    return self
end

local function drop(id)
    ESX.Players[id].dropping = true
    TriggerEvent("esx:playerDropped", id, "left")
    ESX.Players[id] = nil
end

local function fetches()
    local n = 0
    for i = 1, #w.calls do
        if w.calls[i] == "raven_core:getFields" then
            n = n + 1
        end
    end
    return n
end

local function sameWithoutCalls(read)
    local first = read()
    local before = #w.calls
    eq(read(), first)
    eq(#w.calls, before, "a second read asked the core again")
    return first
end

test("first_read_fills_the_copy_and_later_reads_stay_local", function()
    boot()
    join(1, "char1:abc")
    local P = startLib()
    eq(P, RavenPlayer)
    eq(P.getIdentifier(1), "char1:abc")
    eq(P.getMoney(1), 100)
    eq(P.getMoney(1, "bank"), 2500)
    eq(P.getItemCount(1, "bread"), 3)
    eq(P.getJobName(1), "police")
    eq(P.getJobGrade(1), 2)
    eq(P.getGroup(1), "user")
    eq(P.isLoaded(1), true)
    eq(fetches(), 1)
end)

test("unknown_players_read_as_nil_and_are_not_cached", function()
    boot()
    local P = startLib()
    eq(P.getMoney(5), nil)
    eq(P.getItemCount(5, "bread"), nil)
    eq(P.hasItem(5, "bread"), false)
    eq(P.isLoaded(5), false)
    eq(P.getMoney(nil), nil)
    join(5)
    eq(P.getMoney(5), 100)
end)

test("string_ids_read_the_same_player", function()
    boot()
    join(3)
    local P = startLib()
    eq(P.getMoney("3"), 100)
    eq(P.getMoney(3), 100)
    eq(fetches(), 1)
end)

test("leaving_clears_the_copy", function()
    boot()
    join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    drop(1)
    eq(P.getMoney(1), nil)
    eq(P.isLoaded(1), false)
end)

test("a_player_being_dropped_is_answered_but_not_cached", function()
    boot()
    local p = join(1, "char1:abc")
    local P = startLib()
    p.dropping = true
    eq(P.getIdentifier(1), "char1:abc")
    join(1, "char2:abc")
    eq(P.getIdentifier(1), "char2:abc")
end)

test("the_resource_reads_its_player_in_its_own_drop_handler", function()
    boot()
    join(1, "char1:abc")
    join(2, "char1:def")
    local P = startLib()
    eq(P.getMoney(1), 100)
    local seen = {}
    AddEventHandler("esx:playerDropped", function(id)
        seen[id] = { P.getIdentifier(id), P.getMoney(id), P.getItemCount(id, "bread") }
    end)
    drop(1)
    drop(2)
    eq(seen, { { "char1:abc", 100, 3 }, { "char1:def", 100, 3 } })
    eq(P.getIdentifier(1), nil)
    eq(P.getIdentifier(2), nil)
end)

test("relog_reads_the_new_character", function()
    boot()
    join(1, "char1:abc")
    local P = startLib()
    eq(P.getIdentifier(1), "char1:abc")
    drop(1)
    local p = join(1, "char2:abc")
    p.accounts[1].money = 7
    eq(P.getIdentifier(1), "char2:abc")
    eq(P.getMoney(1), 7)
end)

test("job_changes_update_the_copy", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getJobName(1), "police")
    p.setJob("unemployed", 0)
    eq(sameWithoutCalls(function() return P.getJobName(1) end), "unemployed")
    eq(P.getJobGrade(1), 0)
    eq(P.getJob(1).grade_label, "Unemployed")
    eq(fetches(), 1)
end)

test("money_changes_update_the_copy", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    p.addAccountMoney("money", 50)
    eq(sameWithoutCalls(function() return P.getMoney(1) end), 150)
    p.removeAccountMoney("Bank", 500)
    eq(P.getMoney(1, "bank"), 2000)
    p.setAccountMoney("money", 9)
    eq(P.getMoney(1), 9)
    eq(sameWithoutCalls(function() return P.getAccounts(1) end), { money = 9, bank = 2000 })
    eq(fetches(), 1)
end)

test("the_value_comes_from_the_core_not_from_the_event", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    eq(P.getItemCount(1, "bread"), 3)
    p.accounts[1].money = 130
    p.inventory.bread.count = 8
    TriggerEvent("esx:playerDataChanged", 1, "accounts", 999999)
    TriggerEvent("esx:playerDataChanged", 1, "items", "bread", 500)
    eq(P.getMoney(1), 130)
    eq(P.getItemCount(1, "bread"), 8)
end)

test("item_changes_update_the_copy", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getItemCount(1, "water"), 0)
    p.addInventoryItem("water", 2)
    eq(sameWithoutCalls(function() return P.getItemCount(1, "water") end), 2)
    eq(P.hasItem(1, "water", 2), true)
    eq(P.hasItem(1, "water", 3), false)
    p.removeInventoryItem("bread", 3)
    eq(P.getItemCount(1, "bread"), 0)
    eq(P.hasItem(1, "bread"), false)
    eq(sameWithoutCalls(function() return P.getItemCounts(1) end), { water = 2 })
    eq(fetches(), 1)
end)

test("listing_items_after_changes_refreshes_every_changed_one", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getItemCounts(1), { bread = 3 })
    p.addInventoryItem("water", 2)
    p.removeInventoryItem("bread", 1)
    eq(P.getItemCounts(1), { bread = 2, water = 2 })
    p.removeInventoryItem("water", 2)
    eq(P.getItemCounts(1, { "water", "bread" }), { water = 0, bread = 2 })
    eq(P.getItemCounts(1), { bread = 2 })
end)

test("names_that_are_not_strings_are_skipped", function()
    boot()
    join(1)
    local P = startLib()
    eq(P.getItemCounts(1, { "bread", nil, "water" }), { bread = 3, water = 0 })
    eq(P.getItemCounts(1, { 0 / 0, "bread" }), { bread = 3 })
    eq(P.getItemCount(1, 0 / 0), 0)
    eq(P.hasItem(1, 0 / 0), false)
end)

test("group_changes_update_the_copy", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getGroup(1), "user")
    p.setGroup("admin")
    eq(sameWithoutCalls(function() return P.getGroup(1) end), "admin")
end)

test("money_written_by_an_earlier_listener_is_not_overwritten", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    listenFirst("esx:addAccountMoney", function()
        p.removeAccountMoney("money", 10)
    end)
    p.addAccountMoney("money", 100)
    eq(p.accounts[1].money, 190)
    eq(P.getMoney(1), 190)
end)

test("items_written_by_an_earlier_listener_are_not_overwritten", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getItemCount(1, "water"), 0)
    listenFirst("esx:onAddInventoryItem", function()
        p.removeInventoryItem("water", 4)
    end)
    p.addInventoryItem("water", 5)
    eq(P.getItemCount(1, "water"), 1)
end)

test("a_job_set_by_an_earlier_listener_is_not_overwritten", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getJobName(1), "police")
    listenFirst("esx:setJob", function(_, job)
        if job.name == "unemployed" then
            p.setJob("police", 0)
        end
    end)
    p.setJob("unemployed", 0)
    eq(P.getJobName(1), "police")
    eq(P.getJobGrade(1), 0)
end)

test("a_read_reached_from_an_earlier_listener_already_sees_the_change", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq({ P.getMoney(1), P.getItemCount(1, "water"), P.getJobName(1), P.getGroup(1) }, { 100, 0, "police", "user" })
    local seen = {}
    listenFirst("esx:addAccountMoney", function() seen.added = P.getMoney(1) end)
    listenFirst("esx:removeAccountMoney", function() seen.removed = P.getMoney(1) end)
    listenFirst("esx:setAccountMoney", function() seen.set = P.getMoney(1) end)
    listenFirst("esx:onAddInventoryItem", function() seen.gained = P.getItemCount(1, "water") end)
    listenFirst("esx:onRemoveInventoryItem", function() seen.lost = P.getItemCount(1, "water") end)
    listenFirst("esx:setJob", function() seen.job = P.getJobName(1) end)
    listenFirst("esx:setGroup", function() seen.group = P.getGroup(1) end)
    p.addAccountMoney("money", 50)
    p.removeAccountMoney("money", 30)
    p.setAccountMoney("money", 7)
    p.addInventoryItem("water", 4)
    p.removeInventoryItem("water", 1)
    p.setJob("unemployed", 0)
    p.setGroup("admin")
    eq(seen, { added = 150, removed = 120, set = 7, gained = 4, lost = 3, job = "unemployed", group = "admin" })
end)

test("a_change_is_announced_after_the_ledger_row_and_before_the_public_event", function()
    boot()
    local p = join(1)
    local order = {}
    Core.Ledger = function() order[#order + 1] = "ledger" end
    local fire = TriggerEvent
    TriggerEvent = function(name, ...)
        order[#order + 1] = name
        fire(name, ...)
    end
    local function seen(write)
        order = {}
        write()
        return order
    end
    eq(seen(function() p.addAccountMoney("money", 1) end), { "ledger", "esx:playerDataChanged", "esx:addAccountMoney" })
    eq(seen(function() p.removeAccountMoney("money", 1) end), { "ledger", "esx:playerDataChanged", "esx:removeAccountMoney" })
    eq(seen(function() p.setAccountMoney("money", 1) end), { "ledger", "esx:playerDataChanged", "esx:setAccountMoney" })
    eq(seen(function() p.addInventoryItem("water", 2) end), { "ledger", "esx:playerDataChanged", "esx:onAddInventoryItem" })
    eq(seen(function() p.removeInventoryItem("water", 1) end), { "ledger", "esx:playerDataChanged", "esx:onRemoveInventoryItem" })
end)

test("events_for_players_not_in_the_copy_are_ignored", function()
    boot()
    local p = join(1)
    local P = startLib()
    p.addAccountMoney("money", 5)
    p.addInventoryItem("water", 1)
    eq(fetches(), 0)
    eq(P.getMoney(1), 105)
    eq(P.getItemCount(1, "water"), 1)
end)

test("events_from_other_resources_are_ignored", function()
    boot()
    join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    local before = #w.calls
    dispatch("cheat", "esx:playerDataChanged", 1, "accounts")
    dispatch("cheat", "esx:playerDataChanged", 1, "job")
    dispatch("cheat", "esx:playerDataChanged", 1, "items", "bread")
    dispatch("cheat", "esx:playerDropped", 1)
    eq(P.getMoney(1), 100)
    eq(P.getJobName(1), "police")
    eq(P.getItemCount(1, "bread"), 3)
    eq(#w.calls, before)
end)

test("core_restart_drops_every_copy", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    w.coreUp = false
    dispatch("raven_core", "onResourceStop", "raven_core")
    eq(P.getMoney(1), nil)
    p.accounts[1].money = 40
    w.coreUp = true
    dispatch("raven_core", "onResourceStart", "raven_core")
    eq(P.getMoney(1), 40)
end)

test("other_resources_stopping_keep_the_copy", function()
    boot()
    join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    dispatch("raven_logs", "onResourceStop", "raven_logs")
    eq(P.getMoney(1), 100)
    eq(fetches(), 1)
end)

test("restarting_the_resource_that_loads_the_lib_starts_clean", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    p.accounts[1].money = 70
    P = startLib()
    eq(P.getMoney(1), 70)
    p.addAccountMoney("money", 5)
    eq(P.getMoney(1), 75)
end)

test("the_lib_does_not_change_the_event_recorded_for_the_item_ledger", function()
    boot()
    local p = join(1)
    local stamped
    local net = {}
    local P = startLib(function()
        ESX.GetPlayerFromId = function(_, _, event) stamped = event end
        ESX.GetPlayerIdFromIdentifier = function() end
        RegisterNetEvent = function(name, fn) net[name] = fn end
        GetResourceState = function() return "started" end
        GetCurrentResourceName = function() return "shop" end
        local shared, mocked = ESX, exports
        exports = { raven_core = { getSharedObject = function() return shared end } }
        load_module("raven_core/core.lua")
        exports = mocked
    end)
    eq(P.getMoney(1), 100)
    RegisterNetEvent("shop:buy", function()
        p.removeAccountMoney("money", 10)
        p.addInventoryItem("water", 1)
        ESX.GetPlayerFromId(1)
    end)
    net["shop:buy"]()
    eq(stamped, "shop:buy")
    eq(P.getMoney(1), 90)
end)

test("reads_return_copies", function()
    boot()
    join(1)
    local P = startLib()
    local job = P.getJob(1)
    job.name = "changed"
    eq(P.getJobName(1), "police")
    local accounts = P.getAccounts(1)
    accounts.money = 0
    eq(P.getMoney(1), 100)
    local items = P.getItemCounts(1)
    items.bread = 0
    eq(P.getItemCount(1, "bread"), 3)
end)

test("writes_go_through_the_core_methods", function()
    boot()
    local p = join(1)
    local P = startLib()
    eq(P.getMoney(1), 100)
    eq(P.call(1, "addAccountMoney", "money", 11, "test"), true)
    eq(p.accounts[1].money, 111)
    eq(P.getMoney(1), 111)
    eq(P.call(9, "addAccountMoney", "money", 1), nil)
end)

test("a_stopped_core_reads_as_nil_and_refuses_writes_loudly", function()
    boot()
    join(1)
    w.coreUp = false
    local P = startLib()
    eq(P.getMoney(1), nil)
    eq(P.isLoaded(1), false)
    eq(pcall(P.call, 1, "addAccountMoney", "money", 1), false)
end)

test("the_lib_does_nothing_on_the_client", function()
    boot()
    IsDuplicityVersion = function() return false end
    RavenPlayer = nil
    w.handlers = {}
    AddEventHandler = function(name) w.handlers[name] = true end
    load_module("raven_core/lib/player.lua")
    eq(RavenPlayer, nil)
    eq(next(w.handlers), nil)
end)
