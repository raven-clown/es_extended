--@ Every part on its own: true, false, or a table with its options. What is off is gone from the menu and the screen, no loop runs for it, and
--@ the server refuses it. Exports for other scripts still work

--@ menu        the menu on F6. Without it every entry still works through getActions and act
--@
--@ card        looking at the identity card of somebody
--@             job        the line with their job
--@             group      the short and the full name of their gang or family. Needs raven_gangsystem
--@             logo       its logo behind the card, with a touch of its color
--@             photo      a picture instead of the first letters, see Photo in config.functions.server.lua
--@ cuff        handcuffs
--@             key        the key of its own, J
--@             rejoin     whoever leaves the game in handcuffs still has them when they come back soon
--@ escort      walking somebody in handcuffs along. Needs raven_hold
--@ vehicle     putting somebody in handcuffs into a vehicle, and taking them out
--@ search      the page of raven_inventory for searching somebody
--@ owner       whose vehicle this is. Needs raven_garage
--@ impound     sending a vehicle to the pound of raven_garage. Without raven_garage it is only taken away
--@ agency      an entry that opens raven_agency
--@
--@ board       the board of cases
--@             cards      a small card for a new case
--@             officers   the other officers on the map
--@             merge      the same thing reported again close by is one case
--@             latest     what was closed last, below the open cases
--@ history     looking through old cases, for grades with the right "history". They are written down either way

Config.Features = {
    menu = true,

    card = { job = true, group = true, logo = true, photo = true },
    cuff = { key = true, rejoin = true },
    escort = true,
    vehicle = true,
    search = true,
    owner = true,
    impound = true,
    agency = true,

    board = { cards = true, officers = true, merge = true, latest = true },
    history = true,
}
