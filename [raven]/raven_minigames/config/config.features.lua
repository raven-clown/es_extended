--@ true or false for each. A game that is off can not be started, not by a preset and not by a script, start answers nil. A preset
--@ with an instead (config.presets.lua) goes on with that one
Config.Features = {
    --@ The two looks. Config.Look.style says which one is used, a script can ask for the other one while it is on
    scene = true,
    card = true,

    bar = true,
    ring = true,
    twobuttons = true,
    keys = true,
    hold = true,
    balance = true,
    memory = true,
    code = true,
    pulse = true,
    stack = true,
    weld = true,
    align = true,
    pressure = true,
    route = true,
    wires = true,
    targets = true,
    pins = true,
    tension = true,
    dial = true,
    drill = true,
    terminal = true,
    breach = true,
    signal = true,
    print = true,
}
