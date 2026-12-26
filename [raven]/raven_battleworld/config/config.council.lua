--@ What the council does while a match runs, and how players ask for it. Who the council is stands in config.general.lua

--@ Features.watch: flying through a match unseen
Config.Watch = {
    --@ Meters a second, and with the key for running held
    speed = 12.0,
    fast = 45.0,
    --@ Names, health, armour and buffs are seen over everybody this near, in meters
    names = 150.0,
    --@ How high over the middle of the arena it starts
    height = 20.0,
}

--@ Features.correct: putting a match right
Config.Correct = {
    --@ Seconds one press gives or takes, and the most at once
    step = 30,
    most = 600,
}

--@ Features.chat, reports, unstuck and agree
Config.Reports = {
    --@ Seconds until a report nobody took is shown again and written into the log
    remind = 60,
    --@ Letters of one line
    length = 160,
    --@ Seconds between two lines to the council, and between two lines to the own side
    every = 5,
    team = 1,
    --@ Seconds a new line stays on the screen while nobody writes
    shown = 10,
    --@ Open reports that are kept at the same time. The older ones stay in the database
    most = 100,
    --@ Seconds without a hit before somebody who is stuck may go back to the base
    calm = 10,
    --@ Seconds of the pause both heads agree on
    pause = 120,
}
