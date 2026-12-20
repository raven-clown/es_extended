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

--@ Remote sound, light flash and key fob animation
Config.Effects = {
    Sound = true,
    Flash = true,
    Animation = { dict = "anim@mp_player_intmenu@key_fob@", clip = "fob_click_fp" },
}

--@ Pressing the key while inside a vehicle works on that vehicle
Config.Inside = true
