--@ Everything else in the menu. Distances are in meters and measured by the server

Config.Card = {
    distance = 3.0,
    seconds = 15,       --@ how long it stays. The key of the menu closes it earlier
    far = 6.0,          --@ it goes away when they are further apart than this
    place = "right",    --@ "left", "center" or "right"
    bottom = 6,         --@ percent of the screen below it

    --@ Jobs that count as having none, the line is left out then
    jobless = { "unemployed" },
    --@ Types of raven_gangsystem that are on the card. The names stand in this order, the logo is the one of the first
    groups = { "gang", "mc", "lady", "family" },
}

Config.Escort = {
    distance = 2.0,
    pose = "escort",    --@ the pose of raven_hold
}

--@ Putting somebody in handcuffs into a vehicle. It has to stand still and be unlocked
Config.Seats = {
    distance = 4.0,     --@ to the vehicle
    near = 3.0,         --@ to the person
    front = true,       --@ the seat next to the driver, when every other one is taken
}

Config.Search = {
    distance = 2.0,
}

Config.Owner = {
    distance = 6.0,
}

Config.Impound = {
    distance = 4.0,
    seconds = 10,
    --@ true: only empty vehicles. false: only the seat of the driver has to be empty
    empty = true,
    reason = "police",  --@ the pound of raven_garage, see Config.Pounds there
    anim = { scenario = "CODE_HUMAN_MEDIC_TIME_OF_DEATH" },
}
