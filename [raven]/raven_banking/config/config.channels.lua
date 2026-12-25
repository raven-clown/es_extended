--@ What can be done where. Every place in config.places.lua names one of these, and can change single fields for itself

--@ phone is what raven_phone and other scripts use with the exports, it has no window. sign is for places with pays

--@ screen    "atm", "branch" or "sign", how the window looks. false has none
--@ label     in the history: "ATM, Legion Square"
--@ quick     amounts on the buttons, up to five of them
--@ history   shows the history
--@ open, close, settings   opening an account, closing one, changing its name and color
--@ members   inviting people to an account, their rights and limits, answering invitations
--@ features  what is off here although it is on in config.features.lua: { playerId = false }
--@ deposit, withdraw, transfer   false turns it off, true has no limits, or:
--@           most    at once
--@           least   at once
--@           day     per account and day, over every place of this channel. Counted from the history
--@           fee     { flat = 10, percent = 1.5 }, on top of the amount. The money is gone

Config.Channels = {
    atm = {
        screen = "atm",
        label = "ATM",
        quick = { 1000, 5000, 10000, 20000, 50000 },
        history = true,
        deposit = { most = 100000 },
        withdraw = { most = 50000 },
        transfer = true,
        open = false,
        close = false,
        settings = false,
        members = false,
    },
    branch = {
        screen = "branch",
        label = "Branch",
        quick = { 1000, 5000, 10000, 50000, 100000 },
        history = true,
        deposit = true,
        withdraw = true,
        transfer = true,
        open = true,
        close = true,
        settings = true,
        members = true,
    },
    phone = {
        screen = false,
        label = "Phone",
        history = true,
        transfer = { most = 100000, day = 500000 },
        --@ A phone that does not know confirm would only say no to a large transfer
        features = { confirm = false },
    },
    sign = {
        screen = "sign",
        label = "Sign",
        quick = { 100, 500, 1000, 5000, 10000 },
        transfer = { most = 100000 },
    },
}
