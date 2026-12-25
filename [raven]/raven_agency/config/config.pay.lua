--@ Features.pay: what members get for their time and their work, paid out of the account of the agency. Everything here can be another one
--@ for a single agency, see pay in config.agencies.lua. What a leader changes in the game counts before this file
--@
--@ raven_core has a pay of its own. Turn it off for every agency that is paid here, otherwise they get both:
--@ Rules = { police = false } in config/server/paycheck.lua

Config.Pay = {
    --@ "day", "week", "month", or false: only when a leader presses the button
    every = "week",
    day = 7,                --@ of the week, 1 is Monday and 7 is Sunday, or of the month
    at = "23:59",           --@ by the clock of the server

    --@ Percent of every bill that was paid. It goes to whoever did the work, the rest stays in the account
    share = 60,
    --@ When several people did it: percent of the share for who took it first, the others get the same part each of what is left
    taker = 60,
    --@ For every piece of work, no matter whether its bill was paid
    perCase = 200,
    --@ false: only who took it first gets perCase and fast
    helpers = true,
    --@ On top, when they were there so many seconds after they took it. within = 0 has none
    fast = { within = 180, bonus = 150 },
    --@ For an hour on duty, by grade. A grade that is not in here gets what the one below it gets
    salary = { [0] = 1000, [1] = 1200, [2] = 1500, [3] = 1800 },

    --@ Percent of what somebody earned that stays in the account, and of what it is taken
    fund = 10,
    from = { share = true, bonus = true, salary = true },

    --@ The most a leader can set in the game. extra is what one member can get by hand, and what they can
    --@ lose, between two times to pay. Paying in between does not start it again. With every = false it is within seven days
    most = { share = 100, perCase = 2000, bonus = 2000, salary = 5000, fund = 100, extra = 50000 },

    --@ Days everything is kept, 60 at least. A bill that changes later than that does not count any more
    keep = 180,
}
