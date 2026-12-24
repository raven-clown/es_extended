AddType("mc", {
    label = "MC",
    ranks = {
        { name = "leader", label = "President", rights = "all" },
        { name = "deputy", label = "Vice president", rights = { "invite", "kick", "rank", "reserve", "seen", "notice", "history", "car_take", "car_put", "car_rules" } },
        { name = "sergeant", label = "Sergeant", rights = { "invite", "kick", "seen", "history", "car_take", "car_put" } },
        { name = "member", label = "Rider", rights = { "seen", "history", "car_take", "car_put" } },
        { name = "prospect", label = "Prospect", rights = { "seen" } },
    },
})
