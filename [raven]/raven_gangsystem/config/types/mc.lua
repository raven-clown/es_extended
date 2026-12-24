AddType("mc", {
    label = "MC",
    ranks = {
        { name = "leader", label = "President", rights = "all" },
        { name = "deputy", label = "Vice president", rights = { "invite", "kick", "rank", "reserve", "seen", "notice", "history", "car_take", "car_put", "car_rules", "bank_see", "bank_in", "bank_out", "bank_bill" } },
        { name = "sergeant", label = "Sergeant", rights = { "invite", "kick", "seen", "history", "car_take", "car_put", "bank_see", "bank_in" } },
        { name = "member", label = "Rider", rights = { "seen", "history", "car_take", "car_put", "bank_see", "bank_in" } },
        { name = "prospect", label = "Prospect", rights = { "seen" } },
    },
})
