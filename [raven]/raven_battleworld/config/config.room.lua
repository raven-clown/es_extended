--@ What a new room starts with, and how far whoever creates it can change that. usual is the start, least and most the ends, step one press.
--@ least = most leaves no choice. The page remembers what somebody used the last time
Config.Room = {
    --@ People on each side, 30 is the most there can be
    size = { usual = 5, least = 1, most = 30 },
    --@ The buttons for it. Every number in between can be typed
    sizes = { 5, 10, 15, 20, 25, 30 },
    --@ Rounds a side has to win
    need = { usual = 3, least = 1, most = 10, step = 1 },
    --@ Seconds a round lasts. Then the side with more people standing wins, then the one with more health
    time = { usual = 300, least = 60, most = 900, step = 30 },
    --@ How often one player gets somebody of the own side up in one round, 0 is never
    revives = { usual = 1, least = 0, most = 5, step = 1 },

    --@ "melee", "all" or "kit" for the first one of Config.Kits
    weapons = "melee",
    --@ Which vaults of raven_vault the locker opens: "none", "personal", "gang" or "both"
    locker = "both",
    --@ Starts by itself when both sides are full
    auto = true,
    --@ Asks the members of both sides to join
    call = true,
    --@ Members of a side hurt each other
    friendly = false,

    --@ Seconds a room waits for people. Then it starts with enough of them, or it is closed
    wait = 300,
    --@ How much of each side has to be there for that: 0.6 is 3 of 5. At least one
    enough = 0.6,
    --@ Seconds before a full room starts
    countdown = 10,
    --@ Seconds the card with the key to join is shown
    ask = 20,
    --@ Rooms at the same time, and how many one player can have
    open = 20,
    each = 2,
}

--@ Seconds between two rounds. field: everybody stays where they are and buffs run out, base: at the own base with the locker, final:
--@ after the last round, before everybody goes back to where they were. 0 leaves one out
Config.Break = { field = 60, base = 60, final = 60 }
--@ How far a room can change them
Config.BreakLimits = { least = 0, most = 300, step = 15 }

--@ Rank points of raven_gangsystem for a match
Config.Points = {
    on = true,
    win = 3,
    draw = 1,
    lose = 0,
    --@ Whoever creates the room can change them, up to most
    change = true,
    most = 20,
    --@ People on each side it takes to count
    least = 3,
    --@ How many matches of the same two gangs count on one day
    pair = 3,
    --@ Points of one mode: { win = 5, draw = 2, lose = 0 }. nil takes the ones above
    modes = { gangs = nil, citizens = nil, open = nil },
    --@ The board of raven_gangsystem they go to, a name of Config.Ranking.groups there
    group = "event",
}

--@ The story two gangs have: "match" is one point for a match, "round" one for each round, false none
Config.Story = { count = "match" }
