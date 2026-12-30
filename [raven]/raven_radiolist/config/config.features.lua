--@ Every part has its own switch. false takes it off the screen and the server refuses it
Config.Features = {
    --@ The window with the rooms. false brings the plain radio back: one field for the channel, and no rooms at all
    window = true,

    --@ Players make rooms of their own. Without it only scripts do, with createRoom
    create = true,

    --@ A room can have a password
    password = true,

    --@ A room can be locked to the job of the player who makes it
    jobRooms = true,

    --@ The owner changes the frequency, the password and the kind of the room, or deletes it
    settings = true,

    --@ The field that looks through the rooms
    search = true,

    --@ A room folds open and shows who is in it
    people = true,

    --@ Who talks in a room that is folded open
    talking = true,

    --@ The channels of config.channels.lua stand above the rooms, for those who may use them
    fixed = true,

    --@ Buttons for the own radio: nobody hears you, and you hear nobody
    mute = true,
    deafen = true,

    --@ A picture next to the name, one of the given ones
    avatars = true,

    --@ The profile picture of the phone as the picture. The choice only shows with a raven_phone that has the export getPicture
    phonePicture = true,

    --@ A picture from a link. The server loads it, see config.pictures.lua
    ownPicture = true,

    --@ What was refused, made and deleted goes to the logs, see Config.Logs
    logs = true,
}
