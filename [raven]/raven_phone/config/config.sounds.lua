--@ Sounds are notes and not files: "E5:120" is the E of the fifth octave for 120 ms, "-:80" a rest, "C5+E5:200" two at once
--@ voice is "bell", "soft", "pluck" or "motor". Their names in Settings are in config.locale.lua as tone_<name>
Config.Tones = {
    --@ Alarms, timers and calls. Played again until the player stops it
    rings = {
        { name = "drift", voice = "bell", notes = "E5:180 G#5:180 B5:360 G#5:180 E5:180 -:240 F#5:180 A5:180 C#6:360 -:600" },
        { name = "harbor", voice = "soft", notes = "C4+G4:420 E4+B4:420 A3+E4:840 -:300 F4+C5:420 E4+B4:840 -:600" },
        { name = "signal", voice = "pluck", notes = "A5:90 -:60 A5:90 -:60 E6:180 -:420 A5:90 -:60 A5:90 -:60 D6:180 -:700" },
        { name = "lantern", voice = "bell", notes = "D5:240 A5:240 F#5:240 D6:480 -:240 B5:240 A5:480 -:800" },
    },
    --@ What the one who calls hears: it rings, and nobody can be reached
    line = {
        { name = "wait", voice = "soft", notes = "A4+C#5:1000 -:3000" },
        { name = "busy", voice = "soft", notes = "G#4:260 -:240 G#4:260 -:240 G#4:260" },
    },
    --@ Notifications
    pings = {
        { name = "drop", voice = "bell", notes = "B5:70 E6:200" },
        { name = "tap", voice = "pluck", notes = "G5:60 -:40 G5:90" },
        { name = "glass", voice = "bell", notes = "E6+G#6:260" },
        { name = "low", voice = "soft", notes = "A3+E4:260" },
    },
}

--@ A phone that is silent vibrates. Players choose in Settings: always, only while it is silent, or never
Config.Vibrate = {
    enable = true,
    --@ Percent, how loud the humming is. It does not follow the volume of the phone
    volume = 45,
    --@ Notes like above. ring is played again until it is over
    ring = "D3:700 -:300 D3:700 -:1100",
    ping = "D3:130 -:90 D3:190",
    --@ How far the phone trembles on the screen, in pixels. 0 = not at all
    shake = 2,
}

--@ People next to a player hear the phone ring. The louder it is set and the nearer they are, the more. A silent phone is heard by
--@ nobody, also when it vibrates
Config.Around = {
    enable = true,
    --@ What they hear: calls, alarms and timers, messages and other notifications
    calls = true,
    alarms = false,
    notices = false,
    --@ Metres
    range = 14.0,
    --@ From 0 to 1, against what the owner hears
    volume = 0.7,
    --@ Most people one phone is heard by, and most phones one player hears at once
    most = 24,
    heard = 4,
    --@ How often it looks who is near while it is loud, in ms
    look = 700,
}

Config.Alarm = {
    --@ Seconds until an alarm or timer stops by itself
    ring = 60,
    --@ Minutes until it rings again
    snooze = 5,
    --@ Minutes of the timers that start with one tap
    quick = { 1, 3, 5, 10, 30 },
}

--@ Do not disturb. Times are minutes after midnight
Config.Quiet = {
    --@ Minutes of the first button
    minutes = 60,
    --@ What the button "until" means
    morning = 420,
    --@ The plan when somebody turns it on
    from = 1320,
    to = 420,
    --@ A second call of the same number within so many minutes is let through
    again = 3,
}
