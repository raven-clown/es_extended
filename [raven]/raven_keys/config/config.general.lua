Config = Config or {}

--@ "raven_core", or "esx" for ESX Legacy (change the dependency in fxmanifest.lua too)
Config.Framework = "raven_core"

--@ Default key, players can change it in Settings > Key Bindings > FiveM
Config.Key = "U"

--@ How far a vehicle may be to lock or unlock it (metres)
Config.Distance = 8.0

--@ Vehicles near the player sent to the server per press, nearest first
Config.Candidates = 6

--@ Minimum time between two presses (ms)
Config.Cooldown = 1200

--@ What players see and hear when a vehicle locks or unlocks. false turns a part off
--@ Range        metres around the vehicle where players see and hear it
--@ OwnerOnly    only the player who pressed the key sees and hears it
--@ Sound        lock and unlock are game sounds: { name = "...", set = "..." }
--@ Horn         ms of horn when the vehicle locks, 0 for none
--@ Flash        blinks of the lights
--@ Animation    of the player on foot. Use Config.Hooks.Animation for one of your own
Config.Effects = {
    Range = 60.0,
    OwnerOnly = false,
    Sound = {
        lock = { name = "Remote_Control_Close", set = "PI_Menu_Sounds" },
        unlock = { name = "Remote_Control_Open", set = "PI_Menu_Sounds" },
    },
    Horn = 0,
    Flash = { lock = 2, unlock = 1 },
    Animation = { dict = "anim@mp_player_intmenu@key_fob@", clip = "fob_click_fp" },
}

--@ true keeps the people inside a locked vehicle from getting out until it is unlocked
Config.KeepInside = false

--@ true lets a dead player lock and unlock
Config.UseWhileDead = false

--@ Pressing the key while inside a vehicle works on that vehicle
Config.Inside = true

--@ raven_logs category. "" turns every log off
Config.LogCategory = "keys"

--@ Turn one kind of log off with false
Config.Logs = {
    --@ Locked or unlocked a car of somebody else, with a key they got, a rental or a rule of Config.Hooks.CanUse
    -- ["Key used"] = false,
    --@ The same for a car of their own. Many lines on a busy server
    ["Own key used"] = false,
    -- ["Key given"] = false,
    -- ["Key taken"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- locked = false,
}
