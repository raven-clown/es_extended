--@ The council founds gangs and looks after them. Everything it does is written down, nobody can delete it in the game.
--@ Rights: create, edit, disband, restore, add, kick, rank, wait, protect, log, story, score, points, reset, prize, logo. story draws contracts up,
--@ pauses, ends and cancels them, score sets their points. points gives and takes points of the ranking, reset starts a board again,
--@ prize sets what the places win and only counts with a table in Config.Prizes.council. logo says yes or no to new logos with
--@ logoAsk = true. see is needed for the page itself
Config.Council = {
    --@ [job] = { [grade] = rights }. A grade has what the grades below it have as well
    jobs = {
        council = {
            [0] = { "see" },
            [1] = { "add", "kick", "rank", "wait", "score" },
            [2] = { "create", "edit", "protect", "log", "story", "points", "logo" },
            [3] = { "disband", "restore", "reset", "prize" },
        },
    },
    --@ Admins of the core have every right
    admin = true,
    --@ Only while on duty
    duty = false,

    --@ A council member may not change the gang they are in, nor draw up or count one of its stories, found one for themselves,
    --@ take themselves in or end their own wait. Nor its points, and the board and the prizes of its type. Admins may
    ownGang = false,
    --@ The council may take somebody in who waits or does not fit the conditions of the type
    skipWait = true,
    skipRequire = false,

    --@ Where the page works. Empty is everywhere
    at = {
        -- { coords = vector3(-544.5, -204.8, 38.2), radius = 30.0 },
    },
    --@ Everybody can look up who is in the council
    public = true,
}
