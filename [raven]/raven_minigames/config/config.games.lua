--@ The sixteen games and what each one uses when a script does not say. Every value can be different in a preset
--@ (config.presets.lua) and in the options of a script. In all of them:
--@   rounds      how many times it has to work
--@   misses      mistakes that are forgiven. 0 loses with the first one
--@   time        ms for the whole game, false for no limit but the 10 minutes after which every game ends. A script that asks for
--@               more rounds, length or hold without a time gets more time by itself
--@   speed       1.0 is the normal speed, 2.0 twice as fast
--@   faster      the speed is multiplied by this after every round. 1.0 keeps it
--@   keys        "A" to "Z", "0" to "9", "SPACE", "ENTER", "TAB", "SHIFT", "UP", "DOWN", "LEFT", "RIGHT"
--@   label, hint the two lines on the card, false for none
--@   icon        a name from the list in the README or the address of a picture
--@   color       accent, success, warning, danger, or your own like "#b48cff"
--@   look        "scene" or "card", see Config.Look
--@   parts       what stands around it, for example { hint = false, time = false }
--@   left        the words in front of the mistakes that are left
--@ position, delay, difficulty, cancel, move, freeze, anim, scenario and prop work here too, see the README
Config.Games = {
    --@ A marker runs from side to side. Press the key while it is in the zone
    bar = {
        label = "Hit the mark",
        hint = "Press the key inside the zone",
        icon = "bolt",
        keys = { "E" },
        rounds = 3,
        misses = 1,
        time = 20000,
        speed = 1.0,
        faster = 1.1,
        --@ Width of the zone in percent of the bar, and of the perfect part in percent of the zone. perfect = 0 for none
        zone = 18,
        perfect = 25,
    },

    --@ A needle goes round. Press the key that is shown while the needle is in the zone. Letting it pass is a mistake
    ring = {
        label = "Pick the lock",
        hint = "Press the key when the needle is in the zone",
        icon = "lock",
        keys = { "W", "A", "S", "D" },
        rounds = 4,
        misses = 1,
        time = 30000,
        speed = 1.0,
        faster = 1.08,
        zone = 14,
        perfect = 30,
        --@ true turns the needle the other way round now and then
        reverse = false,
    },

    --@ Press the keys in turn, faster than the bar runs empty. With one key it is that key over and over. Mistakes only cost a bit
    --@ of the bar, so misses does nothing here
    twobuttons = {
        label = "Keep going",
        hint = "Press the keys in turn",
        icon = "tool",
        keys = { "A", "D" },
        rounds = 1,
        misses = 0,
        time = 12000,
        speed = 1.0,
        faster = 1.0,
        --@ Percent one press adds, and percent that is lost every second
        power = 5,
        drain = 12,
        --@ What the scene shows: "jack", a car on a jack, or "reel", a fish on a line
        object = "jack",
    },

    --@ Press the letters in order
    keys = {
        label = "Enter the sequence",
        hint = "Press the letters from left to right",
        icon = "key",
        keys = { "Q", "W", "E", "R", "A", "S", "D", "F" },
        rounds = 2,
        misses = 1,
        time = 12000,
        speed = 1.0,
        faster = 1.0,
        --@ Letters in a row, and how many more every round has
        length = 6,
        grow = 1,
        --@ true gives a new row after a mistake, false goes on with the same letter
        restart = false,
    },

    --@ Hold the key and let go inside the zone
    hold = {
        label = "Find the right pressure",
        hint = "Hold the key and let go inside the zone",
        icon = "water",
        keys = { "SPACE" },
        rounds = 3,
        misses = 1,
        time = 25000,
        speed = 1.0,
        faster = 1.1,
        zone = 16,
        perfect = 30,
    },

    --@ Keep the needle in the middle. The first key pushes it to the left, the second to the right. Falling over is a mistake
    balance = {
        label = "Keep it steady",
        hint = "Hold the needle inside the zone",
        icon = "heart",
        keys = { "A", "D" },
        rounds = 1,
        misses = 1,
        time = 30000,
        speed = 1.0,
        faster = 1.0,
        zone = 34,
        --@ ms the needle has to be in the zone
        hold = 6000,
        --@ How strong it falls to the side
        pull = 1.0,
    },

    --@ Remember the order in which the pads light up. Two to eight keys, arrows are placed like on a keyboard
    memory = {
        label = "Remember the order",
        hint = "Repeat what you see",
        icon = "star",
        keys = { "UP", "LEFT", "DOWN", "RIGHT" },
        rounds = 2,
        misses = 1,
        time = 40000,
        speed = 1.0,
        faster = 1.1,
        length = 4,
        grow = 1,
        --@ ms every pad has
        show = 550,
    },

    --@ The digits run through. Press the key when the one above the column comes up
    code = {
        label = "Crack the code",
        hint = "Stop every digit on the one above it",
        icon = "vault",
        keys = { "E" },
        rounds = 1,
        misses = 2,
        time = 30000,
        speed = 1.0,
        faster = 1.0,
        length = 4,
    },

    --@ Beats run along the line. Press the key while one is on the mark. Letting one pass is a mistake
    pulse = {
        label = "Follow the pulse",
        hint = "Press the key on every beat",
        icon = "heart",
        keys = { "SPACE" },
        rounds = 1,
        misses = 2,
        time = 30000,
        speed = 1.0,
        faster = 1.1,
        --@ Beats in a round
        length = 8,
        --@ Width of the mark in percent of the line, 36 at most
        zone = 11,
    },

    --@ A block slides over the tower. Press the key to drop it, what hangs over is cut off
    stack = {
        label = "Stack the crates",
        hint = "Drop every crate on the one below",
        icon = "box",
        keys = { "SPACE" },
        rounds = 1,
        misses = 1,
        time = 40000,
        speed = 1.0,
        faster = 1.1,
        --@ Blocks to put on top
        length = 6,
    },

    --@ Follow the seam with the torch. The first key goes up, the second down
    weld = {
        label = "Weld the seam",
        hint = "Keep the torch on the line",
        icon = "bolt",
        keys = { "W", "S" },
        rounds = 1,
        misses = 1,
        time = 40000,
        speed = 1.0,
        faster = 1.0,
        --@ How far off still counts, in percent of the height
        zone = 22,
        --@ ms on the seam until it is done, and ms next to it that are a mistake
        hold = 8000,
        slack = 1800,
    },

    --@ Turn the needle onto the sector and keep it there until it locks. The first key turns left, the second right.
    --@ There are no mistakes in this one, only the time
    align = {
        label = "Lock the bearing",
        hint = "Keep the needle in the sector",
        icon = "radio",
        keys = { "A", "D" },
        rounds = 3,
        misses = 0,
        time = 25000,
        speed = 1.0,
        faster = 1.1,
        zone = 26,
        perfect = 30,
        --@ ms in the sector until it locks
        hold = 900,
        --@ How much the sector moves
        pull = 1.0,
    },

    --@ Every tank fills up by itself. Press its key to let it off. A tank that bursts is a mistake, and so is letting one off
    --@ below its line. length is the number of tanks, every one needs a key
    pressure = {
        label = "Hold the pressure",
        hint = "Let a tank off before it bursts",
        icon = "water",
        keys = { "1", "2", "3", "4" },
        rounds = 1,
        misses = 2,
        time = 40000,
        speed = 1.0,
        faster = 1.1,
        length = 4,
        --@ Percent one press lets off
        power = 55,
        --@ ms to last
        hold = 14000,
    },

    --@ Turn the tiles until the signal gets through. Keys in this order: up, left, down, right, turn. The mouse works too while
    --@ mouse is true. There are no mistakes in this one, only the time
    route = {
        label = "Route the signal",
        hint = "Turn the tiles until both ends are connected",
        icon = "radio",
        keys = { "W", "A", "S", "D", "SPACE" },
        mouse = true,
        rounds = 1,
        misses = 0,
        time = 60000,
        speed = 1.0,
        faster = 1.0,
        --@ Tiles on every side, 3 to 6
        grid = 4,
    },

    --@ Plug every wire into the end with the same sign, with the key of that end or the mouse. length is the number of wires,
    --@ every one needs a key, up to 8
    wires = {
        label = "Splice the wires",
        hint = "Connect the ends with the same sign",
        icon = "bolt",
        keys = { "1", "2", "3", "4", "5", "6" },
        mouse = true,
        rounds = 1,
        misses = 1,
        time = 20000,
        speed = 1.0,
        faster = 1.0,
        length = 5,
    },

    --@ Click every target before it is gone. A click next to it is a mistake. Always with the mouse
    targets = {
        label = "Clear the targets",
        hint = "Click every target before it closes",
        icon = "pin",
        keys = {},
        mouse = true,
        rounds = 1,
        misses = 2,
        time = 40000,
        speed = 1.0,
        faster = 1.1,
        --@ Targets in a round
        length = 10,
        --@ ms a target stays
        show = 1300,
        --@ Size of a target in percent of the height of the field
        zone = 20,
    },
}
