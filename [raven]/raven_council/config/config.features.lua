--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, no loop runs for it, and the server
--@ refuses it. Exports for other scripts still work, and whoever has community service already goes on with it.
--@ A table with all of its options off is the same as false

--@ menu        the menu of the council
--@ actions     in it: what raven_police lends the council, the card, searching, escorting and the curfew
--@ bill        in it: writing a bill. Needs raven_billing
--@ gangs       in it: the page for gangs. Needs raven_gangsystem
--@ agency      in it: duty and members. Needs raven_agency
--@
--@ service     giving community service
--@             near       to somebody who stands close
--@             id         by server id, wherever they are
--@ change      adding tasks and taking some off
--@ cancel      ending it early
--@ history     who ordered what
--@ police      the jobs of Config.Police may do this too, for example instead of jail. Off at first
--@
--@ area        whoever leaves the place is brought back
--@ peace       what somebody with community service can not do
--@             car        being in a vehicle
--@             fight      punching, aiming and shooting
--@ show        what they see
--@             text       what to do and how much is left
--@             prop       the rubbish itself
--@             marker     an arrow over it
--@             blip       its place on the map

Config.Features = {
    menu = true,
    actions = true,
    bill = true,
    gangs = true,
    agency = true,

    service = { near = true, id = true },
    change = true,
    cancel = true,
    history = true,
    police = false,

    area = true,
    peace = { car = true, fight = true },
    show = { text = true, prop = true, marker = true, blip = true },
}
