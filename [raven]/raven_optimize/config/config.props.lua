Config = Config or {}

--@ Props on players: a phone in the hand, a bag on the back. Every client creates them for itself, so they cost the server
--@ no object to sync and they work with client objects blocked (sv_entityLockdown or Entities in the anticheat of raven_core).
--@ Scripts call exports.raven_optimize:attach, see the README. false turns it off and attach answers false, "off"
Config.ShareProps = true

--@ Props with a name. A script gives only the name, and only a number travels.
--@   model  the prop
--@   bone   the bone of the ped it is on: 57005 right hand, 18905 left hand, 24818 back, 28422 and 60309 the hands for holding
--@   pos    how far from the bone, in meters
--@   rot    how it is turned, in degrees
Config.Props = {
    phone = { model = "prop_npc_phone_02", bone = 28422 },
    clipboard = { model = "p_amb_clipboard_01", bone = 60309 },
    -- backpack = { model = "p_michael_backpack_s", bone = 24818, pos = vector3(0.07, -0.11, -0.05), rot = vector3(0.0, 90.0, 175.0) },
}

--@ Models a script may use without a name, on top of the ones above. Players can send what they like, so only what is
--@ in one of the two lists is shown to others
Config.Models = {
    "prop_tool_hammer",
    "prop_tool_wrench",
}

--@ How many props one player can have from client scripts, and as many again from server scripts
Config.MostProps = 4

--@ How far from its bone a prop without a name may be, in meters
Config.MostOffset = 1.5

--@ Props are there for players closer than this many meters. They go away a little further out
Config.Distance = 60.0

--@ How often a client looks who came near, in ms. A prop that is put on or taken off shows at once
Config.Scan = 1000

--@ How long a model may take to load, in ms
Config.LoadTime = 5000

--@ The shortest time between two changes of one player that are sent on, in ms. What changes in between is sent together
Config.SendGap = 250
