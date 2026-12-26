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

--@ enable    false: this kind does not exist. Accounts of it keep their money and come back with it
--@ prefix    the first digits of its numbers, 1 to 4, not starting with 0. Accounts that exist keep their number
--@ color     a name of Config.Colors
--@ create    how a player opens one, without it nobody can:
--@           most    how many of this kind one player owns at the same time, 0 is no limit
--@           price   { account = "bank", count = 5000 }, "bank" or "money". Without it opening is free
--@           jobs    { police = 2 } only for police from grade 2 up, { police = true } for everyone there
--@           require what the player needs, for example { groups = { vip = true } }, see meetsRequirement of raven_core
--@ share     other players can be members:
--@           most       people in it, the owner too
--@           default    a set of config.rights.lua, what a new member starts with
--@           ask        false adds them at once, without an invitation they have to accept
--@           perPlayer  in how many of this kind one player is, their own included, 0 is no limit
--@           equal      true: an account of two, and both of them may do everything
--@ close     only for equal ones:
--@           both    the other one has to agree
--@           split   what is left goes to both, one half each. Without it the one who closes gets it
--@           days    when the other one does not answer for this long, it can be closed without them. false waits forever
--@ jobs      the account belongs to a job and not to a player. It is made at the start and nobody can close it:
--@           label   its name, what others read when it pays them
--@           most    accounts of this job, whoever has the right people can open more. 1 when left out
--@           grades  from which grade on somebody has which set of config.rights.lua
--@           limits  from which grade on somebody can take out how much: { [3] = { once = 50000, day = 200000 } }, {} is no limit
--@           duty    true: money only leaves while they are on duty
--@           change  false: rights and limits of the grades stay as they are here. Otherwise whoever has the right people changes them
--@           give    a set, the most that can be given to grades and members in the game. The right people only comes from here
--@ gangs     the account belongs to a gang, one for each. It is only there with Config.Features.gang. The bank makes it when a member
--@           first looks at their accounts, and what a rank may do is chosen in the gang:
--@           limits  how much one member takes out, bills count too: { [1] = {}, [3] = { once = 50000, day = 200000 } }. 1 is the leader,
--@                   2 the rank below. A rank that is not in here has the limits of the closest one above it, {} is no limit
--@           types   only these types of gangs, for example { "gang", "family" }. false is every type
--@           rest    who gets what is left when a gang is gone for good: "leader" is the last leader, "job:police" or the number of an
--@                   account as a text goes there. false leaves it in the account. While a gang can still be brought back the
--@                   money waits for it
--@           days    a gang that disappeared while the bank was stopped counts as gone after this long. Keep it longer than
--@                   Config.KeepDisbanded of raven_gangsystem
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
    couple = {
        enable = true,
        label = "Couple account",
        prefix = "120",
        color = "rose",
        create = { most = 1, price = { account = "bank", count = 5000 } },
        share = { equal = true, perPlayer = 1 },
        close = { both = true, split = true, days = 7 },
    },
    family = {
        enable = true,
        label = "Family account",
        prefix = "130",
        color = "green",
        create = { most = 1, price = { account = "bank", count = 10000 } },
        share = { most = 15, default = "deposit", perPlayer = 1 },
    },
    shared = {
        enable = true,
        label = "Shared account",
        prefix = "140",
        color = "violet",
        create = { most = 2, price = { account = "bank", count = 5000 } },
        share = { most = 5, default = "member" },
    },
    agency = {
        enable = true,
        label = "Agency account",
        prefix = "200",
        color = "slate",
        share = { most = 20, default = "deposit" },
        jobs = {
            police = {
                label = "Police",
                most = 3,
                grades = { [0] = "deposit", [2] = "view", [3] = "spend", [4] = "manager" },
                limits = { [3] = { once = 50000, day = 200000 }, [4] = {} },
                duty = true,
            },
            ambulance = {
                label = "Ambulance",
                most = 3,
                grades = { [0] = "deposit", [2] = "spend", [3] = "manager" },
                limits = { [2] = { once = 50000, day = 200000 }, [3] = {} },
                duty = true,
            },
            council = {
                label = "Council",
                most = 3,
                grades = { [0] = "deposit", [2] = "spend", [3] = "manager" },
                limits = { [2] = { once = 50000, day = 200000 }, [3] = {} },
                duty = true,
            },
            mechanic = {
                label = "Mechanic",
                grades = { [0] = "deposit", [3] = "spend", [4] = "manager" },
            },
        },
    },
    gang = {
        enable = true,
        label = "Gang account",
        prefix = "300",
        color = "violet",
        gangs = { limits = {}, types = false, rest = "leader", days = 30 },
    },
}
