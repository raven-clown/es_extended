Config = {}

--@ The raven and the versions in the server console when raven_core is not on the server. With raven_core its config/console.lua decides
--@   Mark       the small raven in front of the start report. Scripts that start together share one report, it is there while one of them has it on
--@   Updates    whether a newer version of this script is out, one question to the release page for all of them. Nothing is downloaded
--@ false instead of the table leaves this script out of the report
Config.StartReport = { Mark = true, Updates = true }

--@ A rule says which players something is for. It is used all over these files:
--@   true                                        everyone
--@   false                                       nobody
--@   { groups = { "admin", "superadmin" } }      players of these groups
--@   { jobs = { "ambulance", police = 2 } }      players with one of these jobs, police from grade 2 up
--@   { groups = { "admin" }, jobs = { "police" } }   one of them is enough
--@   { sameJob = true }                          only between two players of the same job
--@   { except = { jobs = { "unemployed" } } }    everyone but these. Works together with groups and jobs too

--@ Who counts as staff. Used for the mode "staff" below and anywhere you write Config.Staff
Config.Staff = { groups = { "admin", "superadmin" } }

--@ Who sees names at all
Config.Viewers = true

--@ Players whose name nobody sees, except the ones in see. The first line that fits a player counts.
--@ Example that hides staff from everyone but staff:
--@ Config.Hidden = { { of = Config.Staff, see = Config.Staff } }
Config.Hidden = {}

--@ What holds after a start: "everyone", "staff" (only staff sees names) or "off".
--@ Staff changes it in the game with Config.Commands.server, for everyone at once
Config.Mode = "everyone"

--@ true keeps what staff set with that command after a restart
Config.RememberMode = true

--@ "toggle" shows names until the player turns them off with the key, "hold" only while the key is held down
Config.Show = "toggle"

--@ Names are on for a player who never touched the key
Config.ShowAtStart = true

--@ Every player keeps their own choice of names and ping after they leave
Config.RememberChoice = true

--@ name = false leaves a command out, key = false gives it no key. Players change the keys in the settings of the game
Config.Commands = {
    --@ Turns names on and off, or shows them while it is held (Config.Show)
    toggle = { name = "togglename", key = "L" },
    --@ Turns only the ping on and off
    ping = { name = "toggleping", key = "F11" },
    --@ For the whole server: /names everyone, /names staff, /names off, and one part: /names ping off, /names ping on
    server = { name = "names", who = Config.Staff },
    --@ Hides the own name from others, /hidename 12 the one of player 12. Again shows it. who is a rule
    hide = { name = "hidename", who = Config.Staff },
}

--@ How far away a name shows, in meters. A part can have a shorter distance of its own in config.parts.lua
Config.Distance = 15.0

--@ Names of the nearest players when there are more of them around, 32 at most
Config.Max = 24

--@ The own name over the own head. true, false or a rule
Config.Self = false

--@ Who sees names through walls. true, false or a rule
Config.ThroughWalls = false

--@ When a name is left out, no matter who looks. An invisible player never has a name
Config.HideWhen = {
    dead = false,
    inVehicle = false,
    --@ Sneaking, with the stealth key of the game
    sneaking = false,
    --@ Everyone's name while the own player is in a vehicle or aims a weapon
    selfInVehicle = false,
    selfAiming = false,
}

--@ true hides names while the pause menu is open
Config.HideInPause = true

--@ A player with a mask on gets Config.Locale.unknown instead of their name
Config.Mask = {
    enable = false,
    --@ Numbers of masks that do not cover the face. 0 is no mask
    ignore = { 0 },
    --@ Who still reads the name
    see = Config.Staff,
}

--@ raven_logs category for hidden names and for what the command changes for everyone. "" writes nothing down
Config.LogCategory = "admin"

--@ Which name shows: "character" (the name in the game) or "account" (the name of the Steam or FiveM account)
Config.Name = "character"

--@ Seconds between two updates of the ping. Players ask only for the names they see
Config.PingSeconds = 8

--@ How often the client looks who is around, in ms. The names follow their player in every frame either way
Config.Refresh = 200

--@ Labels a script or staff can give a player: exports.raven_playersname:set(playerId, { tag = "vip" }).
--@ The server sends only the name of the entry. color is one from config.look.lua or your own like "#b48cff"
Config.Tags = {
    staff = { text = "Staff", color = "danger" },
    vip = { text = "VIP", color = "warning" },
    event = { text = "Event", color = "accent" },
}

--@ Tags players get by themselves. The first line that fits counts, a tag from the export goes before it.
--@ Example: { tag = "staff", of = Config.Staff }
Config.AutoTags = {}

--@ How a job is written in the part "job". A job that is not in the list shows its name from the server
Config.Jobs = {
    police = "Police",
    ambulance = "EMS",
    mechanic = "Mechanic",
    unemployed = "",
}
