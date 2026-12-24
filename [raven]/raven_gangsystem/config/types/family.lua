AddType("family", {
    label = "Family",
    tiers = {
        { name = "Gold", members = 20, reserve = 0 },
        { name = "Silver", members = 15, reserve = 0 },
        { name = "Bronze", members = 10, reserve = 0 },
    },
    ranks = {
        { name = "leader", label = "Head", rights = "all" },
        { name = "elder", label = "Elder", rights = { "invite", "kick", "rank", "seen", "notice", "history" } },
        { name = "member", label = "Relative", rights = { "seen", "history" } },
    },
})
