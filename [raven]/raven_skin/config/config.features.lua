--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, and the server refuses it

--@ creation   the panel for new characters. Off, the slider menu of raven_core does it
--@ shops      the shops of config.shops.lua
--@            cash       paying with cash
--@            bank       paying from the bank
--@ view       turn       turning the character with the mouse
--@            zoom       coming closer with the wheel
--@            light      a light on the character
--@            people     hiding other players nearby, only on the screen of who looks
--@ search     a field to search pieces by their number or name
--@ wardrobe   outfits to keep and to wear again, see config.wardrobe.lua
--@            save       keeping new ones
--@            buy        buying more slots
--@            send       sending one to somebody nearby, who has to accept it
--@ locks      pieces only for a job, a gang, a rank or an item, see config.locks.lua
--@            show       locked pieces stay in the list with the reason, false hides them
--@            guard      takes locked pieces off again when an old script or the game of a player puts them on for a while
--@ staff      the staff menu, see config.staff.lua

Config.Features = {
    creation = true,
    shops = { cash = true, bank = true },
    view = { turn = true, zoom = true, light = true, people = true },
    search = true,
    wardrobe = { save = true, buy = true, send = true },
    locks = { show = true, guard = true },
    staff = true,
}
