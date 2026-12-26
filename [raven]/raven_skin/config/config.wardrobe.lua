--@ Outfits players keep. Every character has its own

Config.Wardrobe = {
    --@ Slots a new character has, and how many they can have at most
    slots = 5,
    most = 15,
    --@ One more slot
    price = 5000,

    --@ Sending an outfit: meters to the other player, and seconds they have to accept it
    distance = 5,
    seconds = 20,
    --@ The names of the characters in the list and in the question, false shows only their server id
    names = true,
    --@ Keys for the answer (players can rebind them in the game settings)
    keys = { yes = "E", no = "Q" },

    --@ Wardrobes that are not in a shop, for example in a changing room. Everything of a shop works here: points, radius, key, text,
    --@ label, who, marker, blip, title, ped, object. Houses and clothing racks of other scripts use the export openWardrobe
    places = {
        -- { points = vector3(452.9, -992.3, 30.7), label = "Changing room", who = { jobs = { police = 0 } }, marker = { sprite = 27, size = 1.0, distance = 8.0 } },
    },
}
