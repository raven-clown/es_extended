AddType("family", {
    label = "Family",
    tiers = {
        { name = "Gold", members = 20, reserve = 0, cars = 8, vault = 4, shop = 3, welfare = 3 },
        { name = "Silver", members = 15, reserve = 0, cars = 5, vault = 2, shop = 2, welfare = 2 },
        { name = "Bronze", members = 10, reserve = 0, cars = 3, vault = 0, shop = 1, welfare = 1 },
    },
    vaults = {
        { name = "gang" },
        { name = "gang_boss", least = "elder" },
    },
    ranks = {
        { name = "leader", label = "Head", rights = "all" },
        { name = "elder", label = "Elder", rights = { "invite", "kick", "rank", "seen", "notice", "history", "car_take", "car_put", "car_rules", "vault_open", "vault_put", "vault_take", "vault_craft", "bank_see", "bank_in", "bank_out", "bank_bill", "ticket_trade", "shop_buy", "welfare_take", "reward_take" } },
        { name = "member", label = "Relative", rights = { "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "bank_see", "bank_in", "ticket_trade" } },
    },
})
