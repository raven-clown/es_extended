--@ The twenty four games and what each one uses when a script does not say. Every value can be different in a preset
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

    --@ A lock cut open. Hold the last key to lift the pin and let go on the line. Too far breaks the pick, too short only lets the
    --@ pin fall again. The first two keys go to another pin. length is the number of pins, up to 8
    pins = {
        label = "Pick the lock",
        hint = "Lift every pin to the line and let go",
        icon = "lock",
        keys = { "A", "D", "W" },
        rounds = 1,
        misses = 2,
        left = "Picks left",
        time = 45000,
        speed = 1.0,
        faster = 1.1,
        length = 5,
        --@ How exact it has to be, in percent of the way of a pin, 30 at most
        zone = 14,
    },

    --@ Find the angle with the mouse, then hold the key to turn the lock. Far from the right angle it stops early and the pick bends.
    --@ Always with the mouse
    tension = {
        label = "Turn the lock",
        hint = "Find the angle with the mouse, then turn. Let go when it shakes",
        icon = "lock",
        keys = { "D" },
        mouse = true,
        rounds = 1,
        misses = 2,
        left = "Picks left",
        time = 45000,
        speed = 1.0,
        faster = 1.0,
        --@ How much of the half circle is right, in percent, 30 at most
        zone = 8,
        --@ ms the pick can take in a lock that does not turn
        slack = 1100,
    },

    --@ The dial of a safe. Turn the way of the arrow and watch the line: it jumps on the right number. Turning back there sets it,
    --@ turning back anywhere else is a mistake. The first key turns left, the second right. length is how many numbers, up to 6
    dial = {
        label = "Open the safe",
        hint = "Turn until the line jumps, then turn back",
        icon = "vault",
        keys = { "A", "D" },
        rounds = 1,
        misses = 2,
        time = 60000,
        speed = 1.0,
        faster = 1.0,
        length = 3,
        --@ How many of the 100 numbers count as right, 10 at most
        zone = 4,
    },

    --@ Hold the key to drill and let the bit cool down before it breaks. length is the number of plates, up to 5
    drill = {
        label = "Drill the safe",
        hint = "Hold to drill, let it cool before it breaks",
        icon = "tool",
        keys = { "W" },
        rounds = 1,
        misses = 1,
        left = "Bits left",
        time = 40000,
        speed = 1.0,
        faster = 1.0,
        length = 3,
        --@ ms of drilling for all plates
        hold = 9000,
        --@ Percent it gets hotter in a second, 70 at most, and percent it cools down, 10 at least
        power = 26,
        drain = 45,
    },

    --@ One of the words is the password. A wrong one tells how many of its letters are in the right place. Keys: up, down, try
    terminal = {
        label = "Guess the password",
        hint = "Find the word that fits every clue",
        icon = "key",
        keys = { "W", "S", "E" },
        rounds = 1,
        misses = 3,
        left = "Tries left",
        time = 60000,
        speed = 1.0,
        faster = 1.0,
        --@ Letters of a word. Without two words of that length another one is used
        length = 5,
        --@ Words to choose from, 3 to 12
        choices = 8,
        --@ Your own words, 3 to 10 letters from A to Z and digits
        words = {
            "ALARM", "ALERT", "BLADE", "BLAME", "BOARD", "BRAND", "CABLE", "CARGO", "CHAIN", "CHAIR", "CLOCK", "CLOUD", "CRANE", "CRATE",
            "DRAIN", "DRIVE", "GRADE", "GRAND", "GUARD", "LASER", "LAYER", "METAL", "MODEL", "MOTOR", "PANEL", "PAPER", "PLANE", "PLATE",
            "POWER", "TOWER", "TRACE", "TRADE", "TRAIN", "TRUCK", "WATER",
            "CARBON", "BANKER", "BARREL", "BUTTON", "CAMERA", "CASTLE", "HARBOR", "HARDEN", "MARKET", "MASTER", "SENSOR", "SERVER", "SILVER", "SIGNAL",
            "CODE", "CORE", "DATA", "DISK", "FILE", "GATE", "LINE", "LINK", "LOCK", "NODE",
        },
    },

    --@ Take the wanted codes one after another, first from the lit row, then from the column of that code, then from its row and so
    --@ on. A code that leads nowhere is a mistake too. Keys: up, left, down, right, take. The mouse works too while mouse is true
    breach = {
        label = "Break in",
        hint = "Take the codes from the lit line",
        icon = "radio",
        keys = { "W", "A", "S", "D", "SPACE" },
        mouse = true,
        rounds = 1,
        misses = 2,
        time = 60000,
        speed = 1.0,
        faster = 1.0,
        --@ Codes on every side, 3 to 6
        grid = 5,
        --@ Codes to take, two more than the grid at most
        length = 4,
    },

    --@ Bring one wave onto the other. Keys: slower, faster, stronger, weaker. There are no mistakes in this one, only the time
    signal = {
        label = "Copy the signal",
        hint = "Bring the blue line onto the white one",
        icon = "radio",
        keys = { "A", "D", "W", "S" },
        rounds = 2,
        misses = 0,
        time = 40000,
        speed = 1.0,
        faster = 1.1,
        --@ How close is close enough, in percent, 30 at most
        zone = 12,
        --@ ms both have to stay together
        hold = 900,
        --@ How much the white line moves, 0 keeps it still
        pull = 0.5,
    },

    --@ A print in slices. Slide each one back and let go where the lines meet. There are no mistakes in this one, only the time.
    --@ length is how many slices are off, up to 8
    print = {
        label = "Match the print",
        hint = "Slide every slice until the lines meet",
        icon = "user",
        keys = { "A", "D" },
        rounds = 1,
        misses = 0,
        time = 30000,
        speed = 1.0,
        faster = 1.0,
        length = 4,
        --@ How exact it has to be, in percent, 30 at most
        zone = 12,
    },
}
