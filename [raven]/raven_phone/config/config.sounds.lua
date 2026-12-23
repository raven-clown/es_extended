--@ Sounds are notes and not files: "E5:120" is the E of the fifth octave for 120 ms, "-:80" a rest, "C5+E5:200" two at once
--@ voice is "bell", "soft" or "pluck". Their names in Settings are in config.locale.lua as tone_<name>
Config.Tones = {
    --@ Alarms and timers. Played again until the player stops it
    rings = {
        { name = "drift", voice = "bell", notes = "E5:180 G#5:180 B5:360 G#5:180 E5:180 -:240 F#5:180 A5:180 C#6:360 -:600" },
        { name = "harbor", voice = "soft", notes = "C4+G4:420 E4+B4:420 A3+E4:840 -:300 F4+C5:420 E4+B4:840 -:600" },
        { name = "signal", voice = "pluck", notes = "A5:90 -:60 A5:90 -:60 E6:180 -:420 A5:90 -:60 A5:90 -:60 D6:180 -:700" },
        { name = "lantern", voice = "bell", notes = "D5:240 A5:240 F#5:240 D6:480 -:240 B5:240 A5:480 -:800" },
    },
    --@ Notifications
    pings = {
        { name = "drop", voice = "bell", notes = "B5:70 E6:200" },
        { name = "tap", voice = "pluck", notes = "G5:60 -:40 G5:90" },
        { name = "glass", voice = "bell", notes = "E6+G#6:260" },
        { name = "low", voice = "soft", notes = "A3+E4:260" },
    },
}
