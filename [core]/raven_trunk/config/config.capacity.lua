--@ Trunk size. The first match wins: plate, then model, then vehicle type, then default.
--@ 0 means the vehicle has no trunk.
Config.Capacity = {
    --@ "count": every item counts as 1 | "weight": uses the item weight from the es_extended items table
    mode = "count",

    default = 50,

    --@ Max different items and weapons in one trunk. nil means no limit
    slots = nil,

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
