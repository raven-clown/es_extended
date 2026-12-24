--@ Games with a name of their own: exports.raven_minigames:start("lockpick"). game is one of config.games.lua, instead the one that
--@ is played while game is switched off in config.features.lua. The numbers, keys and hint for game do not go to instead.
--@ Everything else is like in config.games.lua. From the server only the number of the name travels. A script can still change
--@ single values: exports.raven_minigames:start("lockpick", { difficulty = "hard" })
Config.Presets = {
    lockpick = {
        game = "pins",
        instead = "ring",
        anim = { dict = "veh@break_in@0h@p_m_one@", clip = "low_force_entry_ds", flag = 17 },
        freeze = true,
    },
    hotwire = {
        game = "keys",
        label = "Connect the wires",
        icon = "bolt",
        keys = { "1", "2", "3", "4" },
        length = 5,
    },
    safe = {
        game = "dial",
        instead = "code",
        label = "Open the safe",
    },
    repair = {
        game = "bar",
        label = "Tighten the bolts",
        icon = "tool",
        scenario = "WORLD_HUMAN_HAMMERING",
    },
    fishing = {
        game = "twobuttons",
        label = "Reel it in",
        icon = "fish",
        power = 6,
        drain = 18,
        object = "reel",
    },
    firstaid = {
        game = "balance",
        label = "Keep the pressure",
        icon = "heart",
        color = "danger",
    },
}
