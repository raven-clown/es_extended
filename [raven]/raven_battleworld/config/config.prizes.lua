--@ Prizes for the winners and for the best player of a match. Only used when Config.Features.prizes is turned on, it is off at first.
--@ A prize is written down together with the result and given once: whoever is not there gets it when they come back, and whoever has no
--@ room for it gets it as soon as there is some. A result the council corrects later does not move prizes any more
Config.Prizes = {
    --@ The kinds of matches that have prizes
    modes = { gangs = true, citizens = true, open = false },
    --@ Only matches that counted for the ranking, so the rules of Config.Points against matches among friends count here as well
    ranked = true,
    --@ People of each side who have to have played
    least = 3,
    --@ The part of the rounds somebody has to have played, 0.5 is half of them
    rounds = 0.5,
    --@ Matches a day one person can win prizes in, 0 is without a limit
    each = 3,

    --@ What everybody of the side that won gets, and what the best player gets on top. { account = "money", count = 5000 } is money of an
    --@ account of your framework, { item = "food_bread", count = 5 } an item. {} gives nothing. Nobody wins a walkover
    winner = {
        { account = "money", count = 5000 },
    },
    mvp = {
        { account = "money", count = 5000 },
    },
}
