--@ Matches for later. The council plans them in the window, and the ones in every open by themselves. All times are the clock of the server.
--@ Shortly before its time each one becomes a room, and both sides are asked to join. It does not start earlier, also when it is full
Config.Schedule = {
    --@ Minutes before its time a room opens
    ahead = 10,
    --@ Minutes it waits after its time while there are too few people. A server that was off opens it until then as well
    wait = 10,
    --@ Minutes before its time everybody who is not in it yet is asked again. false does not
    remind = 1,
    --@ How many days ahead the council can plan, how many matches at the same time, and letters of a note (60 at most)
    days = 14,
    most = 30,
    note = 40,

    --@ Matches that open by themselves. A server that starts again before wait is over opens them again:
    --@   at      "20:00"
    --@   days    { "sun", "mon", "tue", "wed", "thu", "fri", "sat" }, every day when it is left out
    --@   note    shown next to it
    --@ and everything a room can have, what is left out is the usual of config.room.lua:
    --@   mode    "gangs", "citizens" or "open", a and b are the ids of the gangs
    --@   arena   a name of Config.Arenas
    --@   size, need, time, field, base, final, revives, weapons = "melee", "all" or "kit", kit = a name of Config.Kits, locker, friendly,
    --@   story, rank, win, draw, lose, limits = { WEAPON_BAT = 3 }, password
    every = {
        -- { at = "20:00", mode = "open", arena = "braddock", size = 3, need = 2 },
        -- { at = "21:00", days = { "sat" }, mode = "gangs", a = 1, b = 2, arena = "soldier", size = 15, note = "Match of the week" },
    },
}
