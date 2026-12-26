--@ Leaders of a gang challenge another gang without the council. Off until challenge is turned on in config.features.lua.
--@ A leader of the other gang has to accept, then the room opens and both sides join as usual. Nothing of it is written down, so a server
--@ that starts again has no open challenges
Config.Challenge = {
    --@ Minutes the other gang has to answer, 1 to 120
    answer = 10,
    --@ Minutes until the same gang can challenge again, also after it took one back. 0 is without a limit
    every = 5,
    --@ Whether these matches can give rank points, always as many as Config.Points says. Two gangs that are friends could make them up
    --@ between each other, so it is off
    rank = false,
    --@ Whether they can count for the story two gangs have
    story = false,
}
