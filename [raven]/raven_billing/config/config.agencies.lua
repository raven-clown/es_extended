--@ The four kinds of bills
--@   minutes    until the money is taken by itself. Only time on the server counts, and only after the player saw the bill. 0 is at once
--@   accept     true: the player has to accept it first. Only for invoice
--@   answer     seconds to accept it, after that it is gone
Config.Kinds = {
    fine = { minutes = 10 },
    invoice = { minutes = 30, accept = true, answer = 120 },
    admin = { minutes = 0 },
    script = { minutes = 30 },
}

--@ Against bills that are written for fun. 0 is no limit. An agency can have limits of its own
--@   again      minutes until the same person can get the same reason again
--@   issuer     what one player can write in an hour, sum is all of them together
--@   target     what one player can get in an hour, from everybody together
--@   high       somebody who owes more than this only gets more from the grade high of the agency
Config.Limits = {
    again = 10,
    issuer = { count = 30, sum = 1000000 },
    target = { count = 8, sum = 500000 },
    high = 1000000,
}

--@ Who can write bills. The name is the name of the job
--@   label      what the player reads
--@   kinds      "fine", "invoice" or both
--@   duty       true only on duty
--@   distance   meters to the player
--@   grades     the most one bill can be, from this grade up: { [0] = 5000, [2] = 50000 }. true instead of a number is no limit.
--@              A grade below the first one writes no bills
--@   templates  the reasons to choose from. min and max are what one of them can cost, amount = 500 instead is a fixed price
--@   custom     from this grade up a reason of their own can be written, false for nobody
--@   account    where the money goes: an account of the bank, for example "job:police". Without that account it waits here until there
--@              is one. false lets it vanish, which takes money out of the game
--@   cancel     from this grade up a bill of the agency can be cancelled, false for nobody
--@   judge      from this grade up a player decides about disputed bills, never about their own ones. false leaves it to staff. The same
--@              as cancel when it is left out
--@   office     from this grade up the window with disputes, debtors, income and writers opens, false for nobody. The same as cancel when
--@              it is left out
--@   high       from this grade up also for somebody who owes more than Config.Limits.high, false for nobody
--@   minutes, accept, limits    like above, only for this agency
--@   enable     false takes it away
Config.Agencies = {
    police = {
        label = "Police",
        kinds = { "fine" },
        duty = true,
        distance = 10.0,
        grades = { [0] = 5000, [2] = 50000, [4] = 200000 },
        templates = {
            { code = "speeding", label = "Speeding", min = 500, max = 5000 },
            { code = "reckless", label = "Reckless driving", min = 1000, max = 10000 },
            { code = "red_light", label = "Red light", amount = 500 },
            { code = "parking", label = "Wrong parking", amount = 300 },
            { code = "no_license", label = "No license", min = 1000, max = 5000 },
            { code = "disorder", label = "Disorderly conduct", min = 500, max = 3000 },
            { code = "resisting", label = "Resisting an officer", min = 2000, max = 15000 },
            { code = "weapon", label = "Illegal weapon", min = 10000, max = 50000 },
        },
        custom = 3,
        account = "job:police",
        cancel = 3,
        judge = 3,
        office = 3,
        high = 3,
    },
    ambulance = {
        label = "Medical service",
        kinds = { "invoice" },
        duty = true,
        distance = 10.0,
        grades = { [0] = 20000 },
        templates = {
            { code = "treatment", label = "Treatment", min = 200, max = 2000 },
            { code = "surgery", label = "Surgery", min = 2000, max = 10000 },
            { code = "transport", label = "Transport", amount = 500 },
            { code = "medicine", label = "Medicine", min = 50, max = 1500 },
        },
        custom = 2,
        account = "job:ambulance",
        cancel = 3,
        judge = 3,
        office = 3,
        high = 2,
    },
    council = {
        label = "City council",
        kinds = { "fine" },
        duty = true,
        distance = 10.0,
        grades = { [0] = 5000, [1] = 50000, [2] = 200000 },
        templates = {
            { code = "littering", label = "Littering", amount = 500 },
            { code = "noise", label = "Noise", min = 500, max = 3000 },
            { code = "permit", label = "No permit", min = 1000, max = 20000 },
            { code = "damage", label = "Damage to the city", min = 1000, max = 50000 },
            { code = "contempt", label = "Contempt of the council", min = 2000, max = 20000 },
        },
        custom = 1,
        account = "job:council",
        cancel = 3,
        judge = 3,
        office = 3,
        high = 3,
    },
    mechanic = {
        label = "Workshop",
        kinds = { "invoice" },
        duty = true,
        distance = 10.0,
        grades = { [0] = 30000, [2] = 150000 },
        templates = {
            { code = "repair", label = "Repair", min = 200, max = 10000 },
            { code = "tow", label = "Towing", min = 300, max = 1500 },
            { code = "parts", label = "Parts", min = 100, max = 50000 },
            { code = "paint", label = "Paint", min = 200, max = 5000 },
        },
        custom = 1,
        account = "job:mechanic",
        cancel = 3,
        judge = 3,
        office = 3,
        high = 2,
    },
}
