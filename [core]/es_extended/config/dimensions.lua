--@ Dimension system (routing buckets) built into the core, one shared broker for every resource
--@ Server side:  exports.es_extended:setDimension(playerId, 'event')  /  xPlayer.setDimension('event')
--@               getDimension(playerId)  getDimensionCount('event')  getDimensionPlayers('event')
--@               getDimensions()  getAvailableDimensions(playerId)  canEnterDimension(playerId, 'event')
--@ Client side:  exports.es_extended:getDimension()   and the event 'esx:dimensionChanged'
Config.Dimensions = {
    Enabled = true,

    --@ Named dimensions
    --@   bucket       routing bucket number of this dimension
    --@   instanced    true = per-room dimension, a new bucket per "key" is taken from range automatically and returned when empty
    --@   range        bucket number range of an instanced dimension { first, last }
    --@   max          most players (per room when instanced), left out = no limit
    --@   population   false = no ambient NPCs or traffic in this dimension
    --@   lockdown     'inactive' | 'relaxed' | 'strict' locks client entity creation in this dimension
    --@   access       entry conditions { jobs, duty, groups, items, meta, any } same as outfits in config/skin.lua
    --@   hidden       true = not shown by getAvailableDimensions
    List = {
        main = { bucket = 0, label = 'Main' },

        -- event = { bucket = 100, label = 'Event', max = 64, population = false },
        -- police_training = { bucket = 101, label = 'Training', access = { jobs = { police = 0 }, duty = true } },
        -- apartment = { instanced = true, range = { 10000, 19999 }, max = 8, population = false, hidden = true },
    },

    --@ Changing dimension while in a vehicle
    --@   'follow' the vehicle and every passenger move with the driver (passengers need access too)
    --@   'block'  not allowed while in a vehicle
    --@   'leave'  only the player moves, the vehicle stays behind
    --@ Default | 'follow' @string
    Vehicles = 'follow',

    --@ Walk-in points that move players to another dimension
    --@   id        point name, must be unique
    --@   coords    position  radius  range
    --@   from      only usable from this dimension (left out = any)
    --@   to        destination dimension
    --@   instance  room key when the destination is instanced ('player' = the player's own private room)
    --@   target    vector4 to teleport to after the move (left out = stay in place)
    --@   key       control to press, for example 38 (E). Left out = moves as soon as the player walks in
    --@   label     help text when a key is needed
    --@   vehicles  overrides Vehicles for this point only
    Portals = {
        -- { id = 'event_in', coords = vector3(215.8, -810.1, 30.7), radius = 3.0, from = 'main', to = 'event', key = 38, label = 'Press ~INPUT_CONTEXT~ to enter the event' },
        -- { id = 'event_out', coords = vector3(215.8, -810.1, 30.7), radius = 3.0, from = 'event', to = 'main', key = 38, label = 'Press ~INPUT_CONTEXT~ to leave' },
        -- { id = 'drive_in', coords = vector3(-75.1, -818.9, 326.2), radius = 6.0, from = 'main', to = 'event', vehicles = 'follow' },
    },

    --@ Admin commands (false = disabled)
    Commands = {
        list = "dimensions", --@ list dimensions and player counts
        set = "dimension", --@ /dimension [id] [dimension name or bucket number]
    },
}

--@ Spawn points and crowd spreading, stops everyone piling onto one spot until clients freeze (for example after a restart when everyone joins at once)
Config.Spawn = {
    --@ Spawn points for new characters, and the fallback when there is no last position
    --@   max     how many players may be within radius of this point at once, left out = no limit
    --@   scatter random spawn offset around the point, meters (only for flat open ground), left out = exact point
    Points = {
        { coords = vector4(222.2027, -864.0162, 30.2922, 1.0), radius = 30.0, max = 40 },
        -- { coords = vector4(-1037.6, -2737.6, 20.1, 330.0), radius = 30.0, max = 40 },
    },

    --@ How a point is picked: 'balanced' (fewest players) | 'random' (random among points not full). Default | 'balanced' @string
    Mode = 'balanced',

    --@ When every point is full, or a player's last position is too crowded, they go to a temporary overflow dimension
    --@ They move back to the main dimension on their own once they walk further than LeaveDistance from that spot
    Overflow = {
        Enabled = true,
        Range = { 20000, 20099 }, --@ bucket range used for overflow dimensions
        PerInstance = 40, --@ players per overflow room
        LeaveDistance = 60.0, --@ walking further than this moves the player back to the main dimension
    },

    --@ Returning players spawn at their last position. If more than Max players are within Radius, they go to overflow the same way
    LastPosition = {
        Radius = 40.0,
        Max = 60,
    },
}
