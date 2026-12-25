--@ What medics do. The server looks at the start and again at the end: a medic on duty who is not down, close enough, somebody who
--@ needs it, the item is there and nobody else treats the same person. Items and money only move when it worked

--@ The key of the menu. Players can change it in the settings of the game
Config.Menu = {
    key = "F6",
    command = "medicmenu",
    align = "top-right",
}

--@ What a revive costs, chosen by the medic. label is what everybody reads.
--@ With Features.zones the price comes from Config.Zones, and only those with always = true can still be chosen instead
Config.Prices = {
    { label = "In the city", price = 1500 },
    { label = "Outside the city", price = 2000 },
    { label = "Up north", price = 2500 },
    { label = "Shady work", price = 2000, always = true },
    { label = "Hard to reach", price = 3500 },
}

--@   item, count   what is used up, item = false for nothing
--@   seconds       how long it takes. It stops when the medic walks away, dies or cancels
--@   distance      meters to the patient
--@   health        percent of the health afterwards for a revive, percent on top for heal
--@   price         on the bill. 0 writes none. revive takes it from Config.Prices
--@   anim          { dict, clip, flag } or { scenario }
Config.Treatments = {
    revive = {
        item = "i_medkit", count = 1, seconds = 5, distance = 2.0, health = 20,
        anim = { dict = "mini@cpr@char_a@cpr_str", clip = "cpr_pumpchest", flag = 1 },
    },
    --@ One item and one bill for each of them, the nearest first
    group = {
        item = "i_medkit", count = 1, seconds = 5, distance = 5.0, most = 10, health = 20, price = 1500,
        anim = { dict = "mini@cpr@char_a@cpr_str", clip = "cpr_pumpchest", flag = 1 },
    },
    heal = {
        item = "i_medkit", count = 1, seconds = 3, distance = 2.0, health = 100, price = 1000,
        anim = { scenario = "CODE_HUMAN_MEDIC_TEND_TO_DEAD" },
    },
    --@ status: at least this much afterwards, percent
    saline = {
        item = "i_saline", count = 1, seconds = 3, distance = 2.0, price = 1000, status = { hunger = 30, thirst = 30 },
        anim = { scenario = "CODE_HUMAN_MEDIC_TEND_TO_DEAD" },
    },
}

--@ Looking at a card and picking somebody up, meters
Config.Reach = { card = 3.0, carry = 4.0 }

--@ The pose of raven_hold a medic carries somebody in. nil takes the first one
Config.CarryPose = nil

--@ Laying bodies down in front of the medic
Config.Gather = {
    distances = { 5, 10, 15, 20 },
    cooldown = 20,      --@ seconds for each medic
    most = 20,
}

--@ Places where a player treats themself while no medic is on duty, Features.desk. It is paid with cash
Config.Desk = {
    price = 700,
    seconds = 5,
    health = 100,       --@ percent they get back, on top of what they have
    key = "E",
    points = {
        { coords = vec3(308.42, -595.19, 43.28), radius = 1.5 },
    },
}
