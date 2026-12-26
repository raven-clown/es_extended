--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, no loop runs for it, and the server
--@ refuses it. Exports for other scripts still work. A table with all of its options off is the same as false, only the pay goes on by itself

--@ window      the window of the agency
--@ duty        coming on duty and leaving it. The job needs a line in Config.Duty.Jobs of raven_core, a job without one is always on duty
--@             points     at the places of the agency
--@             button     in the window
--@ shifts      the server writes down how long everybody was on duty
--@ idle        time in one place does not count, see Config.Idle
--@ gear        items that are given when somebody comes on duty and taken back afterwards
--@
--@ phone       the number of each member. Needs raven_phone
--@ invite      asking somebody to join
--@             near       a list of who stands close
--@             id         by server id, wherever they are
--@ rank        changing the rank of somebody, also while they are away
--@ kick        the same for throwing them out
--@ quit        leaving the agency
--@
--@ history     the page with everything that happened, and the last lines of it in the overview
--@ bank        what is in the account of the agency, and a button that opens raven_banking
--@
--@ pay         members are paid out of the account of the agency, see config.pay.lua. Turn off the pay of raven_core for them first
--@             now        a leader can pay before the time has come
--@             extras     a leader can add a bonus or a deduction
--@             rules      a leader can change the rules in the window

Config.Features = {
    window = true,
    duty = { points = true, button = true },
    shifts = true,
    idle = true,
    gear = false,

    phone = true,
    invite = { near = true, id = true },
    rank = true,
    kick = true,
    quit = true,

    history = true,
    bank = true,

    pay = false,
}
