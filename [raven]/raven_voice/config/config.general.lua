Config = {}

--@ What can be turned off as a whole is in config.features.lua, the radio in config.radio.lua, the small plate in config.look.lua.
--@
--@ The settings of pma-voice in server.cfg (setr voice_...) are still read and win over these files, so nothing has to be moved.
--@ The README has the list of them

--@ The sound of voices near a player, for a server that sets none of the three convars itself:
--@   "native"  the sound of the game, with walls and rooms. Its distances are short, a unit is about three metres
--@   "3d"      from the direction of the player, without walls
--@   "2d"      the same on both ears
--@   false     leave the convars alone
Config.Audio = "native"

--@ How far a voice goes, { distance, name }. The key goes through them from the first to the last.
--@ Other scripts read the names, the texts a player sees are in config.locale.lua
Config.Ranges = {
    --@ With Config.Audio = "native"
    native = {
        { 1.5, "Whisper" },
        { 3.0, "Normal" },
        { 6.0, "Shouting" },
    },
    --@ With every other sound, in metres
    plain = {
        { 3.0, "Whisper" },
        { 7.0, "Normal" },
        { 15.0, "Shouting" },
    },
}

--@ Which of them a player starts with
Config.StartRange = 2

--@ Keys a player can change in the settings of the game. "" keeps the command without a key.
--@ A key only counts for players who never had this resource, the others keep what they have
Config.Keys = {
    --@ How far the voice goes. F11 of pma-voice belongs to raven_playersname
    range = "Z",
    --@ The own microphone off and on
    mute = "SEMICOLON",
    --@ Hold to talk on the radio
    radio = "LMENU",
    --@ A second push to talk, for a controller
    second = "LUP_INDEX",
}

--@ How loud a new player hears these, 0 to 100. What a player sets with /vol stays on their computer
Config.Volume = {
    radio = 60,
    call = 60,
    --@ The click when somebody starts to talk on the radio, and when they stop
    clickOn = 10,
    clickOff = 3,
}

--@ How often a player's game looks who is near enough to hear them, in ms
Config.Refresh = 200

--@ Every so many looks everything is told to the voice server again, in case it lost something
Config.RewriteEvery = 10

--@ Seconds a player is muted with /muteply <id> [seconds] when no time is given
Config.MuteSeconds = 900

--@ true: only the server puts players on a channel, and a game that asks for one is refused. raven_radiolist and raven_phone ask
--@ their server, so both work with it. A script that calls setRadioChannel or setCallChannel on the client does not. Leaving
--@ a channel is always allowed
Config.ServerDecides = {
    radio = false,
    calls = false,
}

--@ How often the game of one player may ask for something: so many times in so many ms. The last wish always counts
Config.Limits = {
    channel = { 6, 3000 },
    talk = { 12, 3000 },
    --@ The highest number of a channel, so high that a phone can use a telephone number for a call
    highest = 9007199254740991,
}

--@ Players who come to a channel or leave it within this time go out together, in ms
Config.Update = 50

--@ A voice server on another machine: a second server that runs this resource and nothing else.
--@ address "" is the voice server of this server
Config.External = {
    address = "",
    port = 0,
    --@ For that second server: nobody can join it to play
    refuseJoins = false,
}

--@ Names other scripts know the voice resource by. Its exports answer under all of them. "pma-voice" and "tokovoip_script" are
--@ also in the manifest as provided, for scripts that depend on them; "mumble-voip", "tokovoip" and "toko-voip" can be added in both places
Config.OldNames = { "pma-voice", "tokovoip_script" }
