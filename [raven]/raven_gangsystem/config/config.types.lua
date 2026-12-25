Config.Types = {}

--@ Each file in config/types adds one type. What it leaves out comes from Config.Defaults
function AddType(name, def)
    Config.Types[#Config.Types + 1] = { name = name, def = def }
end

--@ Rights in the order of the window. A right of a feature that is off is not shown and nobody has it.
--@ Another script asks for a right with exports.raven_gangsystem:hasRight(playerId, "bank_see")
Config.Rights = {
    { group = "people", name = "invite", feature = "invite" },
    { group = "people", name = "kick", feature = "kick" },
    { group = "people", name = "rank", feature = "promote" },
    { group = "people", name = "reserve", feature = "reserve" },
    { group = "people", name = "seen", feature = "seen" },
    { group = "gang", name = "notice", feature = "notice" },
    { group = "gang", name = "edit" },
    { group = "gang", name = "history", feature = "history" },
    { group = "cars", name = "car_take", feature = "cars", resource = "raven_garage" },
    { group = "cars", name = "car_put", feature = "cars", resource = "raven_garage" },
    { group = "cars", name = "car_remove", feature = "cars", resource = "raven_garage" },
    { group = "cars", name = "car_rules", feature = "carRules", resource = "raven_garage" },
    { group = "cars", name = "car_lock", feature = "carLock", resource = "raven_garage" },
    { group = "vault", name = "vault_open", feature = "vault", resource = "raven_vault" },
    { group = "vault", name = "vault_put", feature = "vault", resource = "raven_vault" },
    { group = "vault", name = "vault_take", feature = "vault", resource = "raven_vault" },
    { group = "vault", name = "vault_craft", feature = "vault", resource = "raven_vault" },
    { group = "bank", name = "bank_see", feature = "bank", resource = "raven_banking" },
    { group = "bank", name = "bank_in", feature = "bank", resource = "raven_banking" },
    { group = "bank", name = "bank_out", feature = "bank", resource = "raven_banking" },
    { group = "bank", name = "bank_bill", feature = "bankBills", resource = { "raven_banking", "raven_billing" } },
    { group = "bank", name = "bank_manage", feature = "bank", resource = "raven_banking" },
    { group = "goods", name = "ticket_trade", feature = "tickets" },
    { group = "goods", name = "shop_buy", feature = "shop" },
    { group = "goods", name = "welfare_take", feature = "welfare" },
    { group = "goods", name = "reward_take", feature = "prizes" },
    --@ Rights of your own script. They are shown while it runs, resource can be a list too. label is the text of the window
    -- { group = "gang", name = "smuggle", resource = "my_smuggling", label = "Start a smuggling run" },
}

Config.Defaults = {
    --@ The name of the type in the window
    label = "Gang",
    --@ The most gangs of this type. nil is as many as you like
    most = nil,
    --@ Who can join: sex = "f" or "m", and jobs, groups, ranks, items or meta as in raven_core's meetsRequirement
    require = nil,
    --@ What is off for this type, for example { reserve = false }
    features = {},

    --@ From the best to the lowest. members and reserve are how many fit in, the council can change members for a single gang.
    --@ cars is how many vehicles, without it Config.Garage.most counts. vault is which entry of `levels` in raven_vault the vaults
    --@ have, 0 is the size they start with. shop is the highest `level` it can buy in the shop, welfare how many levels of the
    --@ welfare it can reach, 0 is none. A tier can have features, color, cards and job of its own
    tiers = {
        { name = "S", members = 20, reserve = 4, cars = 10, vault = 4, shop = 3, welfare = 3 },
        { name = "A", members = 20, reserve = 4, cars = 8, vault = 3, shop = 3, welfare = 3 },
        { name = "B", members = 20, reserve = 2, cars = 6, vault = 2, shop = 2, welfare = 2 },
        { name = "C", members = 15, reserve = 0, cars = 4, vault = 1, shop = 1, welfare = 1 },
        { name = "F", members = 10, reserve = 0, cars = 2, vault = 0, shop = 0, welfare = 1 },
    },
    --@ What it sells and its welfare, as in Config.Shop.goods and Config.Welfare. nil is what stands there
    shop = nil,
    welfare = nil,
    --@ What the best gangs of a month win, as in Config.Prizes.places. nil is what stands there, {} is nothing
    prizes = nil,

    --@ The vaults, by their name in config/config.vaults.lua of raven_vault. With least only this rank and the ones above it open it
    vaults = {
        { name = "gang" },
        { name = "gang_boss", least = "deputy" },
    },

    --@ From the highest to the lowest. The first one is the leader, there is always one. New members get the last one.
    --@ name never changes once gangs exist, label is what players read. "all" is every right
    ranks = {
        { name = "leader", label = "Leader", rights = "all" },
        { name = "deputy", label = "Deputy", rights = { "invite", "kick", "rank", "reserve", "seen", "notice", "history", "car_take", "car_put", "car_rules", "vault_open", "vault_put", "vault_take", "vault_craft", "bank_see", "bank_in", "bank_out", "bank_bill", "ticket_trade", "shop_buy", "welfare_take", "reward_take" } },
        { name = "member", label = "Member", rights = { "invite", "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "bank_see", "bank_in", "ticket_trade" } },
    },
    --@ The rights of a reserve, whatever their rank is
    reserve = { "seen" },

    --@ With cards = true: { gang_card = 1 }. Taken back when somebody leaves, at the next login if they were offline
    cards = nil,
    --@ With job = true: { name = "ballas", grade = 0 }, and leave is what they are afterwards. Members lose the job they had
    job = nil,
}
