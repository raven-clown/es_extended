--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen and from the menu, no loop runs
--@ for it, and the server refuses it

--@ screen      the panel while a player is down. Off, only the time in a message of raven_notify is left
--@             camera     turning the view around the body
--@             grade      the world behind it loses its colors
--@             medic      how far the next medic is, once one was called
--@ call        calling medics
--@ gang        calling the own gang. Needs raven_gangsystem
--@ move        moving a body that is stuck
--@ giveup      giving up and waking up at a hospital
--@ expire      getting up without help once the time is over. Off, somebody has to help
--@ events      other scripts bring their own buttons and places with setMode
--@
--@ The menu of medics. Needs a menu for ESX.UI.Menu, for example raven_menu
--@ card        looking at the identity card
--@ revive      bringing somebody back
--@ group       bringing everybody back who lies around the medic
--@ heal        health for somebody who is hurt
--@ saline      hunger and thirst, also while somebody is down
--@ bill        the page of raven_billing that writes a bill
--@ carry       picking somebody up and putting them down. Needs raven_hold
--@ gather      bodies around the medic are laid down in front of them
--@
--@ desk        places where players treat themself while no medic is on duty
--@
--@ The window of the medics, config.dispatch.lua. It is there as soon as one of dispatch, history, stats or blacklist is on
--@ dispatch    the cases on a map, and taking them
--@             queue      medics wait in a queue and are asked one after the other
--@             corner     a small card with the own place in the queue
--@             more       asking for another medic
--@             service    who calls or writes to the number of the medics is a case too, also when they are not down. Needs raven_phone
--@ zones       a price for each part of the map, a medic does not choose it any more
--@ history     looking up old cases
--@ stats       what each medic did
--@ blacklist   patients the medics are warned of
--@ calm        somebody who plays with calls can not call for a while

Config.Features = {
    screen = { camera = true, grade = true, medic = true },
    call = true,
    gang = true,
    move = true,
    giveup = true,
    expire = true,
    events = true,

    card = true,
    revive = true,
    group = true,
    heal = true,
    saline = true,
    bill = true,
    carry = true,
    gather = true,

    desk = false,

    dispatch = false,
    zones = false,
    history = false,
    stats = false,
    blacklist = false,
    calm = false,
}
