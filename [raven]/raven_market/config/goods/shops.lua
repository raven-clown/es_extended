--@ Shops for money. A place in config.places.lua names one of them. More files in this folder are loaded as well

--@ label         the name over the popup
--@ categories    { name, label, icon } in the order they are shown. icon is one of: food, drink, tools, tech, health, wear, weapon, car,
--@               home, box. A shop without categories shows everything at once
--@ pay           { "cash" }, { "bank" } or both. A place can say it again only for itself
--@ tax           percent on top of a payment from the bank, instead of the one in Config.Pay
--@ jobs          { police = 0 } only sells to these jobs, wherever it is
--@
--@ goods, each entry is an item or a weapon:
--@   item        "food_bread", with count, how many of it are sold together
--@   weapon      "WEAPON_BAT", with ammo
--@   price       a whole number from 1, for one of it or for the count together
--@   label       replaces the name of the item
--@   category    the name of one of the categories
--@   max         how often it can be bought at once, 100 when left out, 1000 at most
--@   jobs        { mechanic = 2 } only sells it to these jobs. Others see it closed
--@
--@ An item the server does not have is left out, and the console says so

AddShop("general", {
    label = "General store",
    categories = {
        { name = "food", label = "Food", icon = "food" },
        { name = "drink", label = "Drinks", icon = "drink" },
        { name = "tools", label = "Tools", icon = "tools" },
        { name = "tech", label = "Electronics", icon = "tech" },
    },
    goods = {
        { item = "food_bread", price = 15, category = "food" },
        { item = "food_water", price = 10, category = "drink" },
        { item = "tool_phone", price = 1500, category = "tech", max = 1 },
        { item = "tool_radio", price = 900, category = "tech", max = 1 },
        { item = "med_bandage", count = 5, price = 250, category = "tools" },
        { item = "tool_fixkit", price = 1200, category = "tools", max = 5 },
        { weapon = "WEAPON_FLASHLIGHT", price = 400, category = "tools" },
    },
})

AddShop("police", {
    label = "Police supplies",
    jobs = { police = 0 },
    goods = {
        { weapon = "WEAPON_NIGHTSTICK", price = 200 },
        { weapon = "WEAPON_FLASHLIGHT", price = 150 },
        { weapon = "WEAPON_STUNGUN", price = 800 },
        { weapon = "WEAPON_COMBATPISTOL", ammo = 60, price = 2500, jobs = { police = 1 } },
        { item = "med_bandage", count = 5, price = 100, max = 5 },
    },
})
