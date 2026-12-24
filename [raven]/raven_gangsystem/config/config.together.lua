--@ What members who are on the server share. map, radio and names in Config.Features turn each on, and a type or a tier can turn it off

--@ Members see each other on the map, with raven_squad
Config.Map = {
    resource = "raven_squad",
    --@ The squad in config/squads of raven_squad that says how they look and how often they move
    like = "gang",
    --@ %s is the tag of the gang
    label = "[%s]",
}

--@ Every gang has a channel, with raven_radiolist. It needs the same channels as private in config/config.channels.lua there:
--@ { 900, to = 949, private = true }. Gangs that find none free have no radio, the console says so
Config.Radio = {
    resource = "raven_radiolist",
    first = 900,
    last = 949,
}

--@ The tag of the gang above the head, with raven_playersname. Everybody who sees the name sees who is in which gang
Config.Names = {
    resource = "raven_playersname",
}
