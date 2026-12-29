--@ The plate at a plant. More can be changed in html/custom.css
Config.Look = {
    --@ Larger or smaller, 0.6 to 1.6
    scale = 1.0,
    --@ Metres over the ground
    height = 1.0,
    --@ What the plate shows. The name, the bar of the growth and the keys are always there
    show = { water = true, fertiliser = true, time = true },
    colors = {
        --@ The bar of the growth and everything that is good
        value = "#0aaffb",
        --@ Dry
        danger = "#ff5d5d",
    },
    --@ The dots of features.effects: red, green, blue and how solid, 0 to 255. size is in metres
    marks = { ready = { 10, 175, 251, 210 }, dry = { 255, 93, 93, 210 }, size = 0.07 },
}
