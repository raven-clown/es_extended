--@ Trunk size. The first match wins: plate, then model, then vehicle type, then default.
--@ 0 means the vehicle has no trunk, -1 means it has one without a limit.
Config.Capacity = {
    --@ "count": every item counts as 1 | "weight": uses the item weight from the raven_core items table
    mode = "count",

    default = 50,

    --@ Most different items and weapons in one trunk, shown next to the capacity. A number counts for every vehicle.
    --@ A table is looked up like the capacity: plate, then model, then type, then default. 0, -1 or nothing
    --@ means no limit
    slots = {
        default = nil,
        types = {
            -- automobile = 20,
            -- bike = 3,
        },
        models = {
            -- sandking = 40,
        },
        plates = {},
    },

    --@ Server vehicle types: automobile, bike, boat, heli, plane, submarine, trailer, train
    types = {
        automobile = 50,
        bike = 5,
        boat = 100,
        heli = 30,
        plane = 50,
        submarine = 0,
        trailer = 200,
        train = 0,
    },

    --@ Spawn model name (not the display name) -> capacity
    models = {
        elegy = 10,
        italigtb2 = 10,
        fmj = 10,
        sultan2 = 10,
        taipan = 10,
        riata = 150,
        vivanite = 150,
        terminus = 150,
        sandking = 500,
        toros = 400,
        coquette4 = 20,
        jester4 = 60,
        krieger = 20,
        kamacho = 100,
        novak = 100,
        yosemite2 = 100,
        yosemite3 = 100,
    },

    --@ Plate -> capacity
    plates = {},
}
