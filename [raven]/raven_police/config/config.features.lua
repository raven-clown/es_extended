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
--@ match       during a match of raven_battleworld nobody in it is handcuffed, walked along, seated, searched or charged, and does it to nobody.
--@             Handcuffs rest until it is over
--@
--@ board       the board of cases
--@             cards      a small card for a new case
--@             officers   the other officers on the map
--@             merge      the same thing reported again close by is one case
--@             latest     what was closed last, below the open cases
--@ history     looking through old cases, for grades with the right "history". They are written down either way
--@
--@ charge      charging somebody next to the officer: a fine, or a fine and jail
--@             change     grades with the right "change" set other numbers
--@             case       closing the own case with it
--@ jail        time in jail. Without it there are only fines
--@             card       the time that is left, on the screen of the prisoner
--@             clothes    prison clothes over their own ones
--@             revive     who dies in jail gets up in jail. Needs raven_ambulance
--@             announce   the whole city reads who went to jail. Off until it is true here
--@ records     looking people up: charges, unpaid fines and times in jail
--@ wanted      warrants
--@             watch      the lighter kind: officers look out for somebody
--@             badge      it shows on the identity card and with the owner of a vehicle
--@
--@ curfew      areas people have to leave for a while, with their entry in the menu
--@             map        the circle on the map
--@             edge       the edge in the world, only for who is close to it
--@             warn       whoever walks in gets some seconds to leave, then a message
--@ chase       the key of the handcuffs in a vehicle: everybody close by counts down together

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
    match = true,

    board = { cards = true, officers = true, merge = true, latest = true },
    history = true,

    charge = { change = true, case = true },
    jail = { card = true, clothes = true, revive = true, announce = false },
    records = true,
    wanted = { watch = true, badge = true },

    curfew = { map = true, edge = true, warn = true },
    chase = true,
}
