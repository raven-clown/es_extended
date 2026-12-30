--@ The rooms players make in the window of the radio. The channels of config.channels.lua stay as they are, no room can take one

Config.Rooms = {
    --@ The frequencies a room can have, and how many numbers there are behind the point: 0, 1 or 2
    min = 1,
    max = 999.99,
    decimals = 2,

    --@ The voice resource only knows whole channels, 67.67 is this number + 6767 for it. So no room is ever on a channel another script
    --@ uses or has rules for. Change it only when something else is up there
    numbers = 1000000,

    --@ Rooms on the whole server, and how many one player can own. 0 is no limit for a player
    most = 200,
    perPlayer = 1,

    --@ Seconds until a room nobody is in goes away. false keeps it until its owner deletes it
    empty = 60,

    --@ When the owner leaves the room: "next" gives it to whoever is in it the longest, "delete" ends it for everybody,
    --@ "keep" leaves it with the owner until they leave the server
    owner = "next",

    --@ How many letters a password can have
    password = { min = 1, max = 24 },

    --@ Who can lock a room to their job: true is every job but those in notJobs, or a list { "police", "ambulance" }
    jobs = true,
    notJobs = { "unemployed" },

    --@ Who sees the people of a room: "allowed" those who could walk in without a password, "inside" only who is in it, "everyone"
    inside = "allowed",

    --@ Wrong passwords of one player: this many are free, the next one waits so many seconds, each one after it twice as long.
    --@ longest is the most, and after forget seconds without a wrong one it starts again
    tries = { free = 3, wait = 5, longest = 300, forget = 900 },

    --@ The window closes by itself once the player is in a room
    closeOnJoin = false,

    --@ How often the server looks who talks in the rooms somebody has folded open, in ms
    talkEvery = 500,
}
