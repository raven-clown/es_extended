AddType("mc", {
    label = "MC",
    ranks = {
        { name = "leader", label = "President", rights = "all" },
        { name = "deputy", label = "Vice president", rights = { "invite", "kick", "rank", "reserve", "seen", "notice", "history", "car_take", "car_put", "car_rules", "vault_open", "vault_put", "vault_take", "vault_craft", "bank_see", "bank_in", "bank_out", "bank_bill", "ticket_trade", "shop_buy", "welfare_take", "reward_take" } },
        { name = "sergeant", label = "Sergeant", rights = { "invite", "kick", "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "vault_take", "bank_see", "bank_in" } },
        { name = "member", label = "Rider", rights = { "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "bank_see", "bank_in" } },
        { name = "prospect", label = "Prospect", rights = { "seen" } },
    },
})
