--@ The camera app. It is off until camera in config.features.lua is true. It shows the game inside the phone and saves pictures the
--@ way Config.Pictures says: how many, how large and where
Config.Camera = {
    --@ How often the page draws the picture, in frames for each second. It only draws while the camera is on the screen
    fps = 30,
    --@ Selfies
    front = true,
    --@ The steps of the zoom, 1 is what the eye sees. The wheel of the mouse goes smoothly from the first to the last
    zoom = { 0.5, 1, 2, 5, 10 },
    --@ How far the angle of 1 reaches from the top to the bottom, in degrees
    angle = 50.0,
    --@ Seconds to wait before a picture is taken, 0 is none. A click goes to the next one
    timers = { 0, 3, 10 },
    --@ "upright" is 3 to 4, "wide" is 16 to 9, "square" is as wide as high. The first one is there when the camera opens
    shapes = { "upright", "wide", "square" },
    --@ Lines that split the picture into thirds
    grid = true,
    --@ The player makes the picture lighter or darker before it is taken
    light = true,

    --@ A light for the moment of the picture, only seen by who takes it. color is red, green, blue. enable = false: no button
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
    --@ Degrees for a drag over the whole width of the phone
    drag = 70.0,
}
