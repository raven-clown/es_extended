Config = {}

--@ The raven and the versions in the server console when raven_core is not on the server. With raven_core its config/console.lua decides
--@   Mark       the small raven in front of the start report. Scripts that start together share one report, it is there while one of them has it on
--@   Updates    whether a newer version of this script is out, one question to the release page for all of them. Nothing is downloaded
--@ false instead of the table leaves this script out of the report
Config.StartReport = { Mark = true, Updates = true }

--@ Where a game shows when a script does not say: "top-left", "top-center", "top-right", "middle-left", "middle-center",
--@ "middle-right", "bottom-left", "bottom-center", "bottom-right", or "random" for another place every time
Config.Position = "bottom-center"

--@ The places "random" picks from
Config.RandomPositions = { "top-center", "middle-left", "middle-center", "middle-right", "bottom-center" }

--@ Room between a game and the edge of the screen, in pixels of a 1080p screen. A position can have its own
Config.Margin = {
    x = 40,
    y = 120,
    ["top-center"] = { y = 90 },
}

--@ How hard a game is when a script does not say, one of the names below
Config.Difficulty = "normal"

--@ Every level multiplies what the game asks for. speed 1.5 is one and a half times as fast, zone 0.8 a smaller place to hit,
--@ time 0.7 less time. Add your own the same way and use its name
Config.Difficulties = {
    easy = { speed = 0.75, zone = 1.4, time = 1.4 },
    normal = { speed = 1.0, zone = 1.0, time = 1.0 },
    hard = { speed = 1.25, zone = 0.8, time = 0.85 },
    extreme = { speed = 1.5, zone = 0.65, time = 0.7 },
}

--@ The player can give up with this key, which counts as lost: "ESCAPE", "BACK" or a key from config.games.lua. A script can turn
--@ that off for its own game
Config.Cancel = true
Config.CancelKey = "ESCAPE"

--@ ms the player has to look at the game before it begins
Config.Delay = 800

--@ ms the result stays on the screen. The script gets its answer before that
Config.ResultTime = 800

--@ The game is lost when this happens to the player. damage counts health and armor
Config.StopWhen = {
    dead = true,
    ragdoll = true,
    damage = false,
}

--@ true lets the player walk and drive during a game. The keys of the game then also do what they do in GTA, so the controls in
--@ MoveOff are off meanwhile. A script can set move for its own game
Config.Move = false
Config.MoveOff = { 23, 24, 25, 37, 38, 44, 45, 47, 58, 75, 140, 141, 142, 143, 257, 263, 264 }

--@ false turns every sound off. A script can turn it off for its own game with sound = false.
--@ An entry is a game sound { name = "...", set = "..." }, the name of a sound in config.sounds.lua of raven_notify, or false
Config.Sounds = {
    start = false,
    --@ One of several steps was right: a letter, a digit, a pad
    step = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    hit = { name = "CONFIRM_BEEP", set = "HUD_MINI_GAME_SOUNDSET" },
    perfect = { name = "CHECKPOINT_PERFECT", set = "HUD_MINI_GAME_SOUNDSET" },
    miss = { name = "ERROR", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    won = { name = "CHALLENGE_UNLOCKED", set = "HUD_AWARDS" },
    lost = { name = "LOSER", set = "HUD_AWARDS" },
}

--@ raven_logs category for wins that were not possible: sooner than the game allows or with too many mistakes. "" writes nothing down
Config.LogCategory = "anticheat"

--@ A command to try the games: /minigame ring hard. false turns it off
Config.TestCommand = false

--@ style: "scene" draws the thing itself straight on the picture of the game, without a frame or a background. "card" puts it on a
--@ card with a header. A game, a preset and a script can have its own look = "card".
--@ parts: what stands around a game, false leaves it out. title and hint are the two lines, rounds how many are done, misses how
--@ many mistakes are left, time the time that is left, cancel the key that gives up. The title is also where the result is
--@ written at the end. parts = { hint = false } works for a game, a preset and a script too, whatever is not named stays as it
--@ is here
--@ Size and colours. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, written like "#0aaffb" or "rgba(12, 15, 23, 0.86)"
Config.Look = {
    style = "scene",
    parts = {
        title = true,
        hint = true,
        rounds = true,
        misses = true,
        time = true,
        cancel = true,
    },
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}

Config.Texts = {
    won = "Done",
    --@ Won with every round perfect
    perfect = "Perfect",
    lost = "Failed",
    time = "Out of time",
    cancel = "Give up",
    watch = "Watch",
    repeatIt = "Your turn",
    --@ In front of the number of mistakes a player can still make. A game can have its own: left = "Picks left"
    left = "Mistakes left",
    --@ Behind the seconds that are left to hold out
    seconds = "s",
    --@ Around the scenes of drill, signal, terminal and breach
    heat = "Heat",
    strength = "Strength",
    frequency = "Frequency",
    tryIt = "Try it",
    inPlace = "in place",
    wanted = "Take these",
}
