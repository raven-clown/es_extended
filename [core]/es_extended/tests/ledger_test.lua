Core = {}
Config = {}
local now = 1000
local invoking = nil
local thread
local sent = {}
GetCurrentResourceName = function() return "es_extended" end
GetGameTimer = function() return now end
GetInvokingResource = function() return invoking end
GetResourceState = function() return "started" end
CreateThread = function(fn) thread = fn end
RegisterNetEvent = function() end
AddEventHandler = function() end
exports = setmetatable({
    raven_logs = { items = function(_, batch) sent[#sent + 1] = batch end },
}, { __call = function() end })

load_module("[core]/es_extended/server/modules/ledger.lua")

local function flush()
    local waits = 0
    Wait = function()
        waits = waits + 1
        if waits > 1 then
            error("stop")
        end
    end
    pcall(thread)
    local batch = sent[#sent] or {}
    sent = {}
    return batch
end

local a = { source = 1, identifier = "char1:a", license = "license:a", name = "A" }
local b = { source = 2, identifier = "char1:b", license = "license:b", name = "B" }

test("remove_and_add_in_the_same_ms_pair_into_a_move", function()
    now = now + 10
    invoking = "raven_inventory"
    Core.Ledger(a, "item", "bread", -3, 2)
    Core.Ledger(b, "item", "bread", 3, 3)
    local batch = flush()
    eq(#batch, 2)
    eq(batch[1].move ~= nil, true)
    eq(batch[1].move, batch[2].move)
    eq(batch[1].peer, "char1:b")
    eq(batch[2].peer, "char1:a")
    eq(batch[2].peerChar, "A")
    eq(batch[1].resource, "raven_inventory")
end)

test("different_amounts_or_ms_do_not_pair", function()
    now = now + 10
    Core.Ledger(a, "item", "bread", -3, 2)
    Core.Ledger(b, "item", "bread", 2, 3)
    now = now + 1
    Core.Ledger(b, "item", "bread", 3, 6)
    local batch = flush()
    eq(#batch, 3)
    for i = 1, 3 do
        eq(batch[i].move, nil)
    end
end)

test("same_player_twice_does_not_pair", function()
    now = now + 10
    Core.Ledger(a, "item", "bread", -1, 1)
    Core.Ledger(a, "item", "bread", 1, 2)
    local batch = flush()
    eq(batch[1].move, nil)
end)

test("cash_to_bank_on_one_player_is_linked_as_a_conversion", function()
    now = now + 10
    invoking = "raven_bank"
    Core.Ledger(a, "account", "money", -500, 0)
    Core.Ledger(a, "account", "bank", 500, 1500)
    local batch = flush()
    eq(batch[1].move ~= nil, true)
    eq(batch[1].move, batch[2].move)
    eq(batch[1].peer, "char1:a")
end)

test("conversion_never_links_items_or_same_account", function()
    now = now + 10
    Core.Ledger(a, "account", "bank", -500, 0)
    Core.Ledger(a, "account", "bank", 500, 500)
    Core.Ledger(a, "item", "bread", -1, 0)
    Core.Ledger(a, "item", "water", 1, 1)
    local batch = flush()
    for i = 1, 4 do
        eq(batch[i].move, nil)
    end
end)

test("exact_name_pair_wins_over_a_conversion", function()
    now = now + 10
    Core.Ledger(a, "account", "money", -100, 0)
    Core.Ledger(b, "account", "money", 100, 100)
    Core.Ledger(a, "account", "bank", 100, 100)
    local batch = flush()
    eq(batch[1].move, batch[2].move)
    eq(batch[1].peer, "char1:b")
    eq(batch[3].move, nil)
end)

test("storage_rows_use_the_holder_and_pair_with_the_caller", function()
    now = now + 10
    invoking = "police_job"
    Core.Ledger(a, "item", "weed", -5, 0)
    invoking = "raven_vault"
    Core.LedgerHolder({ holder = "raven_vaults:society:police", origin = "police_job", kind = "items", name = "weed", delta = 5, after = 12 })
    Core.LedgerHolder({ holder = "raven_vaults:x", kind = "nope", name = "weed", delta = 5 })
    Core.LedgerHolder({ holder = "", kind = "items", name = "weed", delta = 5 })
    local batch = flush()
    eq(#batch, 2)
    eq(batch[2].identifier, "raven_vaults:society:police")
    eq(batch[2].place, "raven_vaults:society:police")
    eq(batch[2].kind, "item")
    eq(batch[2].resource, "police_job")
    eq(batch[2].license, nil)
    eq(batch[1].move, batch[2].move)
    eq(batch[1].peer, "raven_vaults:society:police")
end)

test("context_from_the_calling_resource_applies_only_in_the_same_ms", function()
    now = now + 10
    invoking = "raven_vault"
    Core.SetLedgerContext("raven_vault", { event = "raven_vault:take", by = 1 })
    Core.SetLedgerContext("raven_vault", { place = "vault:7", reason = "take" })
    Core.Ledger(a, "item", "bread", 1, 3)
    now = now + 1
    Core.Ledger(a, "item", "bread", 1, 4)
    local batch = flush()
    eq(batch[1].event, "raven_vault:take")
    eq(batch[1].by, 1)
    eq(batch[1].place, "vault:7")
    eq(batch[1].reason, "take")
    eq(batch[2].event, nil)
    eq(batch[2].place, nil)
end)

test("explicit_reason_wins_and_zero_change_is_skipped", function()
    now = now + 10
    invoking = "shop"
    Core.SetLedgerContext("shop", { reason = "ctx" })
    Core.Ledger(a, "account", "money", 0, 5)
    Core.Ledger(a, "account", "money", -5, 0, "bought bread")
    local batch = flush()
    eq(#batch, 1)
    eq(batch[1].reason, "bought bread")
    eq(batch[1].kind, "account")
end)

test("conversion_key_never_links_two_different_players", function()
    now = now + 10
    invoking = "bank_job"
    local c = { source = 3, identifier = "char1:c", license = "license:c", name = "C" }
    Core.Ledger(a, "account", "money", -100, 0)
    Core.Ledger(c, "account", "bank", 100, 100)
    Core.Ledger(b, "account", "money", 100, 100)
    local batch = flush()
    eq(batch[2].move, nil)
    eq(batch[1].move, batch[3].move)
    eq(batch[1].peer, "char1:b")
end)

test("rows_done_for_different_players_never_pair", function()
    now = now + 10
    invoking = "food"
    Core.SetLedgerContext("food", { by = 1 })
    Core.Ledger(a, "item", "bread", -1, 0)
    Core.SetLedgerContext("food", { by = 2 })
    Core.Ledger(b, "item", "bread", 1, 1)
    local batch = flush()
    eq(batch[1].move, nil)
    eq(batch[2].move, nil)
end)

test("whole_and_float_amounts_still_pair", function()
    now = now + 10
    invoking = "raven_vault"
    Core.Ledger(a, "account", "money", -5, 0)
    Core.LedgerHolder({ holder = "vault:1", kind = "account", name = "money", delta = 5.0, after = 5 })
    local batch = flush()
    eq(batch[1].move ~= nil, true)
    eq(batch[1].move, batch[2].move)
end)

test("failed_hand_off_keeps_the_rows", function()
    now = now + 10
    invoking = "shop"
    local real = exports.raven_logs.items
    exports.raven_logs.items = function() error("not ready") end
    local printed = print
    print = function() end
    Core.Ledger(a, "item", "water", 1, 1)
    flush()
    print = printed
    exports.raven_logs.items = real
    local batch = flush()
    eq(#batch, 1)
    eq(batch[1].name, "water")
end)
