AddType("family", {
    label = "Family",
    tiers = {
        { name = "Gold", members = 20, reserve = 0, cars = 8 },
        { name = "Silver", members = 15, reserve = 0, cars = 5 },
        { name = "Bronze", members = 10, reserve = 0, cars = 3 },
    },
    ranks = {
        { name = "leader", label = "Head", rights = "all" },
        { name = "elder", label = "Elder", rights = { "invite", "kick", "rank", "seen", "notice", "history", "car_take", "car_put", "car_rules", "bank_see", "bank_in", "bank_out", "bank_bill" } },
        { name = "member", label = "Relative", rights = { "seen", "history", "car_take", "car_put", "bank_see", "bank_in" } },
    },
})
