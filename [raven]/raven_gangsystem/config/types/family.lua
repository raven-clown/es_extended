AddType("family", {
    label = "Family",
    tiers = {
        { name = "Gold", members = 20, reserve = 0, cars = 8, vault = 4 },
        { name = "Silver", members = 15, reserve = 0, cars = 5, vault = 2 },
        { name = "Bronze", members = 10, reserve = 0, cars = 3, vault = 0 },
    },
    vaults = {
        { name = "gang" },
        { name = "gang_boss", least = "elder" },
    },
    ranks = {
        { name = "leader", label = "Head", rights = "all" },
        { name = "elder", label = "Elder", rights = { "invite", "kick", "rank", "seen", "notice", "history", "car_take", "car_put", "car_rules", "vault_open", "vault_put", "vault_take", "vault_craft", "bank_see", "bank_in", "bank_out", "bank_bill" } },
        { name = "member", label = "Relative", rights = { "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "bank_see", "bank_in" } },
    },
})
