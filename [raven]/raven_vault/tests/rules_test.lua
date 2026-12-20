load_module("raven_vault/shared/domain/vault.lua")

local function who(job, grade, admin, items)
    return {
        identifier = "me", job = job, grade = grade,
        admin = function() return admin == true end,
        count = function(name) return items and items[name] or 0 end,
    }
end

local function near(value)
    return function() return value end
end

test("a_job_map_asks_for_the_job_and_its_grade", function()
    eq(VaultRules.gradeOk(nil, nil, nil), true)
    eq(VaultRules.gradeOk({ police = 2 }, "police", 2), true)
    eq(VaultRules.gradeOk({ police = 2 }, "police", 1), false)
    eq(VaultRules.gradeOk({ police = 0 }, "taxi", 5), false)
    eq(VaultRules.gradeOk({ police = 0 }, nil, nil), false)
end)

test("shared_and_personal_vaults_are_stored_under_their_own_names", function()
    eq(VaultRules.storageId({ shared = true }, "gang", "me"), "shared:gang")
    eq(VaultRules.storageId({ shared = true, id = "society:police" }, "police", "me"), "society:police")
    eq(VaultRules.storageId({}, "personal", "me"), "player:me")
    eq(VaultRules.personalId({ id = "house" }, "me"), "house:me")
    eq(VaultRules.personalId(nil, "me"), "player:me")
end)

test("every_personal_vault_of_a_character_is_listed_once", function()
    local vaults = { a = {}, b = { id = "house" }, c = { id = "house" }, d = { shared = true, id = "society:x" } }
    eq(VaultRules.personalIds(vaults, "me"), { "house:me", "player:me" })
end)

test("one_of_the_asked_items_is_enough", function()
    eq(VaultRules.hasAny(nil, who()), true)
    eq(VaultRules.hasAny({ "key", "card" }, who("a", 0, false, { card = 1 })), true)
    eq(VaultRules.hasAny({ "key" }, who("a", 0, false, { key = 0 })), false)
end)

test("why_a_vault_stays_shut", function()
    local vault = { cfg = { jobs = { police = 0 } }, items = { "key" } }
    local at = { coords = true }
    eq(VaultRules.accessError(who("taxi", 0), vault, at, near(true)), "no_access")
    eq(VaultRules.accessError(who("police", 0), vault, at, near(true)), "need_item")
    eq(VaultRules.accessError(who("police", 0, false, { key = 1 }), vault, at, near(false)), "too_far")
    eq(VaultRules.accessError(who("police", 0, false, { key = 1 }), vault, at, near(true)), nil)
    eq(VaultRules.accessError(who("police", 0, false, { key = 1 }), vault, {}, near(false)), nil)
end)

test("an_admin_session_needs_only_to_stay_admin", function()
    local vault = { cfg = { jobs = { police = 0 } }, items = { "key" } }
    eq(VaultRules.accessError(who("taxi", 0, true), vault, { admin = true }, near(false)), nil)
    eq(VaultRules.accessError(who("taxi", 0, false), vault, { admin = true }, near(true)), "no_access")
end)
