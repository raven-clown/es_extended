--@ Asking somebody to join. They have to say yes themselves
Config.Invite = {
    seconds = 20,       --@ time to answer
    near = 10.0,        --@ meters, the list of who stands close
    most = 12,          --@ people in that list
    --@ Seconds until the same agency can ask the same person again after a no
    again = 60,
    --@ false: whoever is in another agency of config.agencies.lua has to leave it first
    poach = true,
    --@ The keys of the card. Players can change them in the settings of the game
    keys = { yes = "E", no = "Q" },
    --@ Where the card is on the screen: "left" or "right", and percent from the top
    place = { side = "right", top = 36 },
}

Config.Kick = {
    --@ Letters of the reason. It is always needed
    least = 3,
    most = 100,
}
