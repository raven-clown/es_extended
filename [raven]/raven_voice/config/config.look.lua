--@ The small plate. Everything in it can also be changed for the whole look in html/custom.css
Config.Plate = {
    --@ The corner it hangs on: "left" or "right", and "top" or "bottom", with the distance in pixels of a 1920x1080 screen
    side = "right",
    edge = "bottom",
    x = 30,
    y = 30,
    --@ 1.0 is the usual size
    scale = 1.0,

    --@ What stands in it
    range = true,
    radio = true,
    call = true,

    --@ While raven_hud runs it shows the range, so the plate stays away. The part that says the own microphone is off can still
    --@ come up above it. false leaves that out as well
    withHud = { x = 30, y = 74 },

    --@ The resource that shows the range itself
    hud = "raven_hud",

    --@ Gone while the pause menu or the big map is open
    hideInPause = true,
}
