--@ Colors an account can have. The player picks one, kinds without a color start with the first
Config.Colors = {
    { name = "blue", hex = "#0aaffb" },
    { name = "green", hex = "#2fb380" },
    { name = "gold", hex = "#e0a53c" },
    { name = "violet", hex = "#8a78f0" },
    { name = "rose", hex = "#e06a96" },
    { name = "slate", hex = "#8590a8" },
}

--@ Kinds of accounts. The key is saved in the database, letters, numbers and _ only. Do not rename one that is in use

--@ prefix   the first digits of its numbers, 1 to 4, not starting with 0. Accounts that exist keep their number
--@ color    a name of Config.Colors
--@ create   how a player opens one, without it nobody can:
--@          most    how many of this kind one player has at the same time, 0 is no limit
--@          price   { account = "bank", count = 5000 }, "bank" or "money". Without it opening is free
--@          jobs    { police = 2 } only for police from grade 2 up, { police = true } for everyone there
--@          require what the player needs, for example { groups = { vip = true } }, see meetsRequirement of raven_core
--@ main is the account every player has. Its money is the bank account of the framework

Config.Accounts = {
    main = {
        label = "Main account",
        prefix = "100",
        color = "blue",
    },
    personal = {
        label = "Savings account",
        prefix = "110",
        color = "gold",
        create = {
            most = 2,
            price = { account = "bank", count = 5000 },
        },
    },
}
