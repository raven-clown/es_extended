--@ How everything on the screen moves. Players can turn it off for themselves in Settings
Config.Motion = {
    enable = true,
    --@ Percent: 100 is as below, 50 twice as quick, 200 half as quick
    length = 100,
    --@ The curve of every movement, as in cubic-bezier
    curve = { 0.22, 1.0, 0.36, 1.0 },
    --@ In ms
    times = {
        --@ The phone comes up and goes away
        open = 320,
        close = 250,
        --@ An app opens, a page of it, a sheet from below, a banner from above
        app = 280,
        page = 250,
        sheet = 250,
        banner = 250,
        --@ The top of the screen grows for a call
        island = 260,
        --@ The lock screen, and icons that move
        lock = 260,
        icons = 260,
        --@ Panels and calls fade in
        fade = 200,
        --@ Switches and colours, small and quick ones
        normal = 250,
        quick = 150,
        --@ The rings of an incoming call or an alarm
        wave = 2600,
    },
}
