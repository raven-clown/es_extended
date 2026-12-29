--@ Every part on its own: true, false, or a table with its options. What is off leaves nothing running

--@ crash       a crash goes into the engine. The largest of the three losses counts, times its number here and the number of the
--@             class in config.classes.lua. Without it a car only loses what the game takes by itself
--@             engine, body, tank    how much one lost point of each costs the engine
--@             ignore                a loss smaller than this between two looks is wear of the game and stays as it is
--@ dents       how easily the body bends, times what the car has by itself
--@ shots       how much bullets do to a car, the same way
--@ impacts     how much the game itself takes for a crash, the same way
--@ power       a bad engine pulls less
--@             from       the health it begins at
--@             least      what is left of the power just before the engine dies, 1 is all of it
--@             steps      in how many steps it falls
--@ topspeed    above the speed of config.speeds.lua the engine pulls less and less
--@ stall       an engine at Config.Health.floor is dead and the car does not drive until it is repaired
--@ sputter     one crash that would kill a good engine leaves it running for a moment
--@             left       health it still has after the crash
--@             seconds    how long that lasts
--@ cascade     a bad engine keeps getting worse while it runs
--@             below      the health it begins at
--@             loss       health lost each second
--@ limp        instead of dying the car crawls. Takes the place of stall
--@             power      what is left of the power
--@             speed      km/h, it does not go faster
--@ leave       everyone gets out once the engine is dead and the car stands
--@             after      seconds it has to stand
--@             boats      true: also out of a boat, into the water
--@ notice      the driver is told once when the car breaks down
--@ overturned  a car on its roof or side can not be rocked back onto its wheels
--@ punctures   tyres go flat by themselves
--@             minutes    how long somebody drives until it happens, on average
--@ pads        softer throttle and brake for controllers. 1 is what the game does, more is softer
--@             throttle, brake

Config.Features = {
    crash = { engine = 10, body = 10, tank = 16, ignore = 0.5 },
    dents = { factor = 0.1 },
    shots = { factor = 0.1 },
    impacts = false,
    -- impacts = { factor = 0.5 },
    power = { from = 900, least = 0.4, steps = 8 },
    topspeed = true,
    stall = true,
    sputter = { left = 40, seconds = 4 },
    cascade = false,
    -- cascade = { below = 360, loss = 3 },
    limp = false,
    -- limp = { power = 0.15, speed = 15 },
    leave = { after = 1, boats = false },
    notice = true,
    overturned = false,
    punctures = false,
    -- punctures = { minutes = 120 },
    pads = false,
    -- pads = { throttle = 1.6, brake = 1.6 },
}
