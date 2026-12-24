--@ Stories: fights two gangs agree on, drawn up by the council. story = true in Config.Features turns them on
Config.Story = {
    --@ Stories a gang can have at the same time, waiting ones count
    most = 1,

    --@ What a new contract starts with. need is the points that win at once, 0 lets the time decide alone
    fights = 9,
    need = 5,
    days = 4,

    --@ Letters of a text in the contract, and the highest stake. The stake is only written down, no money moves
    text = 120,
    stake = 1000000000,

    --@ While two gangs fight. The council and scripts still can
    lock = {
        --@ Nobody new comes in
        join = false,
        --@ Nobody leaves or is taken out
        leave = false,
    },

    --@ The bar on top of the screen for a start, new points and an end. who is "gangs", the members of both, or "all"
    banner = { who = "gangs", seconds = 5 },

    rate = {
        --@ Only stories that ended in the last days count, 0 counts all of them
        days = 0,
        --@ Won and lost stories before the win rate is shown
        least = 1,
        --@ Results in the row beside it
        last = 7,
    },
}
