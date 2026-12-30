--@ Items with a number of uses. The bag shows them as one item with a bar and what is left in it
--@ Every number that can be left becomes an item name of its own, made by the core: tool_can with 8 uses is tool_can__0_8 to tool_can__0_0
--@ in a bag, a trunk or a log. Nothing has to be added to the items table but the main name. Scripts go on asking for the main name:
--@ having it counts all pieces, giving it gives a full one, taking it takes the one with the least left
--@
--@ uses      how often it can be used, 1 to 999. Above 100 it still works, but every number is a name that every client keeps
--@ enabled   false = an ordinary item. What players have of it stays theirs. Default | true
--@ carry     how many pieces one player may have, whatever is left in them, from every way in: shop, crafting, ground, trunk, players, staff
--@           Who has more already keeps them. Default | the limit of the item
--@ stack     false = every piece has a slot of its own, true = pieces with the same number left lie together. Default | true
--@ first     which piece a script takes with the main name: "least" or "most" left. The one used last in the bag always comes first. Default | "least"
--@ ending    what the last use leaves: "empty" (can be refilled), "broken" (can only be repaired) or "gone". Default | "empty"
--@ low       the part that is left from which it looks low, 0 to 1. Default | 0.25
--@ images    pictures by state: { full = "name", low = "name", empty = "name", broken = "name" }, names as in the picture folder of the bag
--@           One that is left out shows the picture of the item itself
--@ refill    { price = { { account = "money", count = 50 }, { item = "food_water", count = 1 } }, amount = "full" }. An entry in the menu of the item
--@           price can be left out. amount = how many uses go in for that price, "full" fills it. menu = false: only scripts refill it
--@ repair    the same, for what is worn or broken. only = "broken" repairs nothing that still has uses left
--@ upgrades  steps in order, 9 at most: { { uses = 16, price = { ... }, label = "Heavy vest", images = { ... }, after = "spent" }, ... }
--@           after = what happens to the uses that are gone: "spent" they stay gone, "same" as many are left as before,
--@           "share" the same part is left, "full" it is new. Default | "spent"
--@ was       names the item had before: { old_can = 0, ["old_can_%d"] = "%d" }. Who has one of those has the piece with that many uses now
--@
--@ Fewer uses, another step or an entry that is gone never takes anything away, the console says what does not fit any more
--@ /refreshitems reads this file again while the server runs. More in docs/item-uses.md. Default | the two examples, turned off @table
Config.ItemUses = {
    --@ The watering can of raven_garden. was turns the cans from before into this one, with the water that is in them
    tool_can = {
        enabled = false,
        uses = 5,
        carry = 1,
        ending = "empty",
        images = { empty = "tool_can_empty" },
        refill = { price = { { item = "food_water", count = 1 } } },
        was = { tool_wateringcan = 0, ["tool_wateringcan_%d"] = "%d" },
    },

    gear_vest = {
        enabled = false,
        uses = 8,
        carry = 1,
        ending = "broken",
        images = { low = "gear_vest_worn", broken = "gear_vest_broken" },
        repair = { price = { { item = "mat_fabric", count = 2 }, { account = "money", count = 500 } } },
        upgrades = {
            {
                uses = 16,
                label = "Heavy vest",
                price = { { item = "mat_iron", count = 5 }, { account = "money", count = 2500 } },
                images = { full = "gear_vest_heavy", broken = "gear_vest_heavy_broken" },
                after = "spent",
            },
        },
    },
}
