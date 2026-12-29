--@ The movement while somebody talks on the radio
Config.Animation = {
    dict = "random@arrests",
    name = "generic_radio_enter",
    --@ Also while sitting in a vehicle
    inVehicles = true,
}

--@ Letting off a shot ends talking on the radio
Config.StopWhenShooting = false

--@ How voices sound that come over the radio and the phone. left and right are how loud each side is, 0.0 to 1.0
Config.Effects = {
    radio = { left = 1.0, right = 0.25 },
    call = { left = 0.1, right = 0.5 },
    --@ The radio sound stays on a voice for so many ms after the key is let go, so the last word does not jump
    tail = 250,
}

--@ The click, made by the page itself. hz is the pitch, ms the length and noise how much rushing is in it, 0.0 to 1.0
Config.Clicks = {
    on = { hz = 1250, ms = 55, noise = 0.55 },
    off = { hz = 820, ms = 75, noise = 0.7 },
}
