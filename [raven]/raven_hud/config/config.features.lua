--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, nothing keeps running for it,
--@ and the server refuses it. An option that is left out keeps its default

--@ status      the plate below the map
--@             health, armour, stamina, id, date, clock
--@ needs       the round ones next to it. air only shows under water
--@             food, water, air
--@ voice       how far your voice reaches. Hidden without pma-voice
--@ duty        how many are on duty
--@             police, medics
--@ dials       everything about the vehicle you are in
--@             tyres      each tyre on its own
--@             flat       a line that names the flat tyre, middle mode
--@             doors, lamps, signals, handbrake, lock, fuel, engine
--@ panel       the car panel
--@             doors, hood, trunk, windows, seats, engine, hazard
--@ belt        the seat belt. Off: no key, no sign, and the game decides who flies out of a window
--@             warning    a few beeps while driving without it
--@             throw      a hard crash without it throws a player through the windscreen, with it never
--@             keep       it has to be opened before getting out
--@ sounds      belt, warning
--@ map         show       "always", "vehicle" or "never"
--@             place      moves the map of the game above the plate. false leaves it where the game or another script has it
--@             bars       hides the health and armour bars the game draws below its map
--@ notify      raven_notify makes room for what stands in its way
--@ hide        when everything goes away by itself
--@             pause      the pause menu
--@             down       the player is down
--@             fade       the screen is dark

Config.Features = {
    status = { health = true, armour = true, stamina = true, id = true, date = true, clock = true },
    needs = { food = true, water = true, air = true },
    voice = true,
    duty = { police = true, medics = true },
    dials = { tyres = true, flat = true, doors = true, lamps = true, signals = true, handbrake = true, lock = true, fuel = true, engine = true },
    panel = { doors = true, hood = true, trunk = true, windows = true, seats = true, engine = true, hazard = true },
    belt = { warning = true, throw = true, keep = false },
    sounds = { belt = true, warning = true },
    map = { show = "vehicle", place = true, bars = true },
    notify = true,
    hide = { pause = true, down = true, fade = true },
}
