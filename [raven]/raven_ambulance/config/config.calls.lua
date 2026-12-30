--@ Calling for help while down. A button that can do nothing is not shown

Config.Calls = {
    medic = {
        cooldown = 180,         --@ seconds
        --@ On the map of every medic on duty until the player is up
        blip = { sprite = 153, color = 1, scale = 1.0 },
    },
    gang = {
        cooldown = 180,
        --@ An item the player has to have, false for none. It is not used up
        item = false,
        --@ Which memberships of raven_gangsystem are called, by its types. The members of all of them are told
        types = { "gang", "family" },
        blip = { sprite = 310, color = 1, scale = 1.0 },
        seconds = 300,          --@ how long the place stays on the map of the members
    },
    --@ Calls and messages to the number of the medics on the phone, Features.dispatch.service
    phone = {
        service = "ambulance",  --@ the name in Config.Services of raven_phone
        minutes = 30,           --@ a case nobody took is gone after so many minutes
    },
    --@ The team in an event, for a mode with a help button
    team = {
        blip = { sprite = 153, color = 3, scale = 0.9 },
        seconds = 60,
    },
}
