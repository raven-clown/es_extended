--@ Stories of the world chat: a picture or a few words with a song, gone after a day. Its parts are in config.features.lua
Config.Stories = {
    hours = 24,
    --@ Letters of the words on it
    length = 160,

    --@ Stories one player has at the same time, how many they can put up within an hour, and seconds between two
    most = 20,
    hourly = 10,
    gap = 10,
    --@ Hearts within an hour
    hearts = 200,

    --@ Circles in the row above the posts. city are those of people the player does not follow, 0 shows only who is followed
    bar = 40,
    city = 12,

    --@ Seconds a story stays on the screen without a song
    seconds = 7,
    --@ Colours behind a story without a picture
    papers = 8,
}
