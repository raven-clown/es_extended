AddType("mc", {
    label = "MC",
    ranks = {
        { name = "leader", label = "President", rights = "all" },
        { name = "deputy", label = "Vice president", rights = { "invite", "kick", "rank", "reserve", "seen", "notice", "history" } },
        { name = "sergeant", label = "Sergeant", rights = { "invite", "kick", "seen", "history" } },
        { name = "member", label = "Rider", rights = { "seen", "history" } },
        { name = "prospect", label = "Prospect", rights = { "seen" } },
    },
})
