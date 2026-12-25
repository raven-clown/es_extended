--@ Invitations. distance is in metres, 0 is everywhere. id also allows to type the id of a player
Config.Invite = {
    distance = 15.0,
    id = true,
    seconds = 20,
    --@ Keys of the answer. Players change them in the FiveM key bindings
    yes = "Y",
    no = "N",
}

--@ Days before somebody can join a gang again. 0 is at once
Config.Wait = {
    kick = 7,
    leave = 14,
    disband = 0,
}

--@ A leader sees which gangs somebody was in before inviting them. Without it only the council does
Config.LeaderSeesPast = false

--@ Members who are online read it when somebody joins, leaves, is taken out or changes the rank, about a story of the gang, and
--@ when the welfare reaches a level or the gang wins a prize
Config.Tell = { joined = true, left = true, rank = true, story = true, welfare = true, prizes = true }
