--@ Pieces that not everybody may wear. Staff can also lock pieces in the game, see config.staff.lua. Those are in the database, the ones
--@ here can only be changed here

--@ part      torso, tshirt, arms, pants, shoes, chain, bags, vest, decals, hat, mask, glasses, ears, watch, bracelet, hair, beard,
--@           eyebrows, chest, makeup, blush or lipstick
--@ pieces    a number, a list of them, or { from, to } in the list
--@ colours   only these colours of the piece, every colour when left out
--@ sex       "male" or "female", both when left out. The same number is another piece on the other body
--@ who       who may wear it, written as in config.shops.lua. { nobody = true } is for nobody
--@
--@ A locked piece can not be bought, worn out of a wardrobe or put on out of an outfit somebody sent. Who wears it already keeps it.
--@ Uniforms and other outfits raven_core puts on top have rules of their own and are not looked at

Config.Locks = {
    list = {
        -- { part = "torso", pieces = { 55, { 60, 65 } }, sex = "male", who = { jobs = { police = 0 } } },
        -- { part = "torso", pieces = 200, colours = { 3, 4 }, who = { gangs = { "HWK" } } },
        -- { part = "mask", pieces = 52, who = { ranks = { vip = 1 }, items = { "gold_mask_card" } } },
        -- { part = "vest", pieces = { { 1, 30 } }, who = { nobody = true } },
    },
}
