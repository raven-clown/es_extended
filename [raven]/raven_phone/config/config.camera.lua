--@ The camera app. It is off until camera in config.features.lua is true. The phone goes away and the player looks through its camera
--@ with the whole screen. Pictures are saved the way Config.Pictures says: how many, how large and where
Config.Camera = {
    --@ A letter, a digit, "ENTER", "SPACE", "TAB", "BACKSPACE", "ESCAPE", "UP", "DOWN", "LEFT" or "RIGHT". With false the button is
    --@ gone and what it does as well. Keys of other resources still work while the camera is open, so a key should not be used twice
    keys = {
        take = "ENTER",
        --@ Escape always does this, whatever is written here
        leave = "ESCAPE",
        --@ The camera higher and lower, held
        higher = "UP",
        lower = "DOWN",
        shape = "G",
        blur = "F",
        timer = "V",
        flash = "H",
        --@ Tilted to the left and the right, held
        left = "Q",
        right = "E",
        grid = "Z",
        look = "R",
        front = "C",
        --@ Only while it is a selfie
        pose = "Y",
    },
    --@ The left button of the mouse takes a picture as well
    click = true,
    --@ How far the mouse turns the camera
    mouse = 6.0,

    --@ Selfies
    front = true,
    --@ The wheel of the mouse goes from the first to the last, 1 is what the eye sees
    zoom = { 0.5, 1, 2, 5, 10 },
    --@ How far the angle of 1 reaches from the top to the bottom, in degrees
    angle = 50.0,
    --@ Seconds to wait before a picture is taken, 0 is none
    timers = { 0, 3, 10 },
    --@ Width to height of the picture, "full" is the whole screen. shape is the one the camera starts with
    shapes = { "1:1", "4:3", "3:4", "16:9", "9:16", "full" },
    shape = "4:3",
    --@ Lines that split the picture into thirds, when the camera starts
    grid = true,
    --@ Metres lower and higher, and how fast in metres a second
    height = { -0.6, 0.5, speed = 0.7 },
    --@ Degrees to both sides, and how fast in degrees a second
    roll = { most = 45.0, speed = 40.0 },
    --@ What is in front of and behind the middle of the picture gets soft. strength is 0 to 1
    blur = { enable = true, strength = 1.0 },

    --@ A light for the moment of the picture, only seen by who takes it. color is red, green, blue
    flash = { enable = true, color = { 255, 246, 230 }, distance = 14.0, brightness = 6.0, ms = 450 },

    --@ Looks of a picture, in the camera and in the photos app. The name is a text in config.locale.lua: look_<name>
    --@ light, contrast and colour: 1 is as it was, 0 none, 2 twice as much. warm: -1 is cold, 1 is warm. fade: 0 to 1, how much of
    --@ the black is gone
    looks = {
        { name = "vivid", light = 1.03, contrast = 1.12, colour = 1.35, warm = 0.0, fade = 0.0 },
        { name = "golden", light = 1.04, contrast = 1.02, colour = 1.1, warm = 0.45, fade = 0.05 },
        { name = "cold", light = 1.0, contrast = 1.08, colour = 0.9, warm = -0.4, fade = 0.0 },
        { name = "film", light = 1.05, contrast = 0.9, colour = 0.82, warm = 0.15, fade = 0.35 },
        { name = "night", light = 0.86, contrast = 1.25, colour = 0.75, warm = -0.25, fade = 0.0 },
        { name = "mono", light = 1.02, contrast = 1.12, colour = 0.0, warm = 0.0, fade = 0.0 },
        { name = "chalk", light = 1.1, contrast = 0.85, colour = 0.0, warm = 0.1, fade = 0.3 },
    },
    --@ How often the frame is drawn again while a look is chosen, in frames for each second. Without a look nothing is drawn
    fps = 40,

    --@ What the arm does, seen by everybody. dict and name are animations of the game
    back = { dict = "cellphone@", name = "cellphone_photo_idle" },
    selfie = { dict = "cellphone@self", name = "selfie" },
    --@ Poses for a selfie. The name is a text in config.locale.lua: pose_<name>. An empty list has no button
    poses = {
        { name = "peace", dict = "cellphone@self@franklin@", anim = "peace" },
        { name = "coast", dict = "cellphone@self@franklin@", anim = "west_coast" },
        { name = "chest", dict = "cellphone@self@franklin@", anim = "chest_bump" },
        { name = "point", dict = "cellphone@self@michael@", anim = "finger_point" },
        { name = "chin", dict = "cellphone@self@michael@", anim = "run_chin" },
        { name = "neck", dict = "cellphone@self@michael@", anim = "stretch_neck" },
    },

    --@ Where the camera is, in metres. back: over the feet and in front of the body. selfie: in front of the face, to its side and
    --@ above it, and how far it can be moved around the face, in degrees
    place = {
        back = { up = 0.62, ahead = 0.35 },
        selfie = { ahead = 0.72, side = 0.12, up = 0.06, turn = 50.0, tilt = 28.0 },
    },
}
