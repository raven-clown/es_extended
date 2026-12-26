--@ How the score bar, the table and the list of kills look: "theme" are the quiet plates of the bag and the garage, "slant" are slanted
--@ plates in the colours of the gangs. Both show the same
Config.Look = "theme"
--@ Every player can pick the other one in the window
Config.LookChoice = true

--@ The size of everything raven_battleworld draws, 0.8 to 1.3
Config.Scale = 1.0

--@ Keys. Every player can change them in the settings of the game
Config.Keys = {
    table = "TAB",
    --@ Joining when the side is called
    join = "Y",
    --@ Back to the base during a break
    base = "G",
    --@ Ready to skip a break
    ready = "F5",
    --@ Lockers of the base, getting somebody up
    use = "E",
    gang = "G",
    --@ Writing to the own side and to the council
    chat = "U",
}

Config.Bar = {
    --@ Pixels from the top at 1080, and the size
    top = 16,
    scale = 1.0,
    --@ Seconds at the end of a round in which the time is red
    hurry = 10,
}

Config.Feed = {
    --@ "right" or "left", pixels from the top and from that side at 1080
    side = "right",
    top = 112,
    edge = 30,
    scale = 1.0,
    rows = 4,
    seconds = 6,
}

Config.BuffBar = { bottom = 44, scale = 1.0 }

--@ Colours of a side that has none of its own
Config.Colors = { "#0aaffb", "#f0924a" }

--@ Seconds of the big screens after the last round. The summary stays until it is closed or the break is over
Config.Finale = { winner = 5.2, victory = 7 }

--@ Who stands in the line of the winners, the best one in the middle
Config.Victory = { most = 5, anims = {
    { dict = "anim@mp_player_intcelebrationmale@thumbs_up", clip = "thumbs_up" },
    { dict = "anim@mp_player_intcelebrationmale@salute", clip = "salute" },
    { dict = "amb@world_human_hang_out_street@male_c@idle_a", clip = "idle_b" },
} }

--@ Sounds of the game: { name, set }. false is silent
Config.Sounds = {
    count = { "3_2_1", "HUD_MINI_GAME_SOUNDSET" },
    go = { "GO", "HUD_MINI_GAME_SOUNDSET" },
    win = { "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET" },
    lose = { "LOSER", "HUD_AWARDS" },
    --@ Nobody won the round
    over = { "ERROR", "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    --@ Both badges meet
    clash = { "Bed", "WastedSounds" },
    ring = { "TIMER_STOP", "HUD_MINI_GAME_SOUNDSET" },
}
