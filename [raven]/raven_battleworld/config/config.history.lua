--@ What stays of every match: the history, rankings, numbers of each person, corrected results, and what is shown and said at the end

--@ Features.history
Config.History = {
    --@ Matches the list loads at once
    page = 20,
}

--@ Features.ranking
Config.Ranking = {
    --@ Matches somebody needs before they are in the ranking of players, so nobody is first with a single one
    least = 5,
    --@ Months of a season, counted from January: 1, 2, 3, 4, 6 or 12
    season = 3,
    --@ Lines of a ranking
    rows = 100,
    --@ Seconds a ranking is remembered before the database is asked again. Matches that end in the meantime show up after it
    keep = 60,
    --@ What the window starts with. period is "day", "month", "season" or "ever", sort is "points", "kda", "kills", "rate" for the share of matches they won, "revives" or "mvps"
    period = "month",
    sort = "points",
    --@ Points other scripts gave with addPoints count in the ranking by points. They are always kept and shown apart
    extra = true,
}

--@ Features.stats: the page of one person
Config.Stats = {
    --@ Whose page can be opened: "all" everybody's, "own" only the own one. The council always sees all of them
    open = "all",
    --@ Matches of the line
    line = 20,
}

--@ Features.play: the best moment of a match, shown again with copies of the people who were there
Config.Play = {
    --@ Seconds in which kills and getting up others count as one moment
    within = 8,
    --@ Seconds it starts before the first and ends after the last of them
    lead = 2.5,
    tail = 1.5,
    --@ Whoever was this near is in it as well, in meters, and how many people are shown at most
    near = 25.0,
    people = 10,
    --@ What it takes at least, in points: a kill 10, getting somebody up 6, the kill that ends a round 4, won alone 9
    least = 20,
    --@ false shows the player in a pose with the order of what they did, without playing it again
    again = true,
    --@ Metres of the camera behind the player, and above
    camera = { back = 4.2, up = 1.9 },
    --@ What the copies do. A missing one is left out, for a gun aim takes the place of swing
    anims = {
        idle = { dict = "move_m@generic", clip = "idle" },
        walk = { dict = "move_m@generic", clip = "walk" },
        run = { dict = "move_m@generic", clip = "run" },
        swing = { dict = "melee@large_wpn@streamed_core", clip = "ground_attack_on_spot" },
        aim = { dict = "combat@aim_variations@1h@gang", clip = "aim_variation_a" },
        help = { dict = "mini@cpr@char_a@cpr_str", clip = "cpr_pumpchest" },
        down = { dict = "dead", clip = "dead_a" },
    },
}

--@ Features.announce: one line at the end of a match with the winner, the score and the best player. Whoever fights somewhere else does
--@ not see it
Config.Announce = {
    --@ "all" everybody on the server, "gangs" both gangs
    to = "gangs",
}

--@ Features.extra: points and numbers other scripts add with exports.raven_battleworld
Config.Extra = {
    --@ The most one call can add
    most = 100000,
    --@ Numbers a script can register at the same time
    stats = 20,
}
