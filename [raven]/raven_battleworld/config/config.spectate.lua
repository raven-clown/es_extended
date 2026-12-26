--@ Features.spectate: watching a match from outside. Whoever watches stays where they are, the match is built again on their screen, and
--@ everything is seen later than it happened. Members of the gangs that fight can not watch, nor can anybody who is or was in the match
Config.Spectate = {
    --@ Seconds everything is seen later. The longer it is, the less it helps somebody who tells the players
    delay = 30,
    --@ Whether a new room can be watched. Whoever creates it can change that
    usual = true,
    --@ How many people can watch one match at the same time. Each one costs about 3 KB a second in a match of 60 people
    most = 50,
    --@ How often a second everybody's place is written down, 2 to 10. More is smoother and costs more
    steps = 4,
    --@ Names are seen over everybody this near, in meters
    names = 60.0,
    --@ The camera behind the player that is watched: meters it starts with, the nearest, the farthest, and how high it aims
    camera = { usual = 4.0, near = 1.6, far = 12.0, up = 0.6 },
    --@ Seconds after somebody went down until the camera goes on to who did it, false stays until the player changes it
    on = 2.5,
}
