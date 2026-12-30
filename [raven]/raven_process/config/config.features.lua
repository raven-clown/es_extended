--@ Every part on its own. What is off is gone from the screen, and the server refuses it

--@ THE WAYS TO WORK. A place with a way that is off is not on the map
--@ hand        one press is one round
--@ steady      one press, then round after round until the goods are gone
--@ batch       one press, everything comes at the end. Who stops earlier gets what is done
--@ furnace     fill it, walk away, come back
--@ chain       several stations one after the other
--@
--@ WHAT A PLACE OR A RECIPE CAN USE
--@ helpers     more people at one point are faster
--@ tools       things that have to be in the bag, and may break
--@ boosts      things in the bag that make it faster
--@ fuel        what a furnace burns
--@ rates       several rates of one recipe to choose from, like 3 for 1 or 25 for 10. Off leaves the first one
--@ choices     recipes where the player picks what comes out. Off leaves the first one
--@ bonus       things that come on top now and then
--@ extras      the chance for one more
--@ games       small games of raven_minigames, by hand and in a chain. A won game only raises the chance for one more
--@ levels      levels and experience of raven_alljob
--@ gangs       places for gangs, needs raven_gangsystem. Off closes these places
--@ police      places that need police in the city. Off opens them without
--@ hours       opening hours
--@
--@ HOW IT FEELS
--@ arrows      the arrow keys choose between several recipes at a point. Off always takes the first, its rates can still be chosen
--@ stop        a key to stop, and the button to stop a furnace
--@ effects     smoke, sparks, light and sounds of config.effects.lua
--@ blips       places on the map
--@ hud         the panel while somebody works. The furnaces always have their window
--@ offer       the same panel before the work begins: how many rounds the bag is enough for, what is left over and the rates. Off shows
--@             the line of text at the point instead
--@ chances     how likely something is, on the cards. Off only shows that it may come
--@ output      counting what somebody makes in an hour

Config.Features = {
    hand = true,
    steady = true,
    batch = true,
    furnace = true,
    chain = true,

    helpers = true,
    tools = true,
    boosts = true,
    fuel = true,
    rates = true,
    choices = true,
    bonus = true,
    extras = true,
    games = true,
    levels = true,
    gangs = true,
    police = true,
    hours = true,

    arrows = true,
    stop = true,
    effects = true,
    blips = true,
    hud = true,
    offer = true,
    chances = true,
    output = true,
}
