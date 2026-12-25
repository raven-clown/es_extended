--@ The music app and the songs of stories. A clip of YouTube is played by its own player in the page, nothing is downloaded.
--@ enable = false at "music" in config.apps.lua takes the app away, its parts and the songs of stories are in config.features.lua
--@
--@ A link works as it is. Searching by name needs a key of your own for the "YouTube Data API v3", in server.cfg:
--@     set raven_phone_youtube "the key"
--@ Google counts searches for each project, not for each key, and gives 100 a day. More can be asked for there, day is then set to it.
--@ Everything that was found once is kept, so the next one who looks for it needs no search
Config.Music = {
    --@ Searches for the whole server within a day, and for one player within an hour
    day = 95,
    hourly = 6,
    --@ Links and lists of one player within an hour
    asks = 200,
    results = 10,
    --@ "none", "moderate" or "strict"
    safe = "moderate",

    --@ Playlists of one player, songs in one of them, and letters of its name
    lists = 20,
    songs = 100,
    name = 30,

    --@ People next to a player hear the music when the player turns the speaker on. Without it only the player hears it
    speaker = {
        --@ Metres
        range = 16.0,
        --@ From 0 to 1, against what the owner hears
        volume = 0.7,
        --@ Most people one phone is heard by, and most phones one player hears at once
        most = 24,
        heard = 2,
    },

    --@ Seconds a story with a song stays on the screen, the player chooses one
    clips = { 10, 15, 30 },

    --@ Where the page gets a song and its cover, %s is the number of the clip
    player = "https://www.youtube.com/embed/%s",
    cover = "https://i.ytimg.com/vi/%s/mqdefault.jpg",
    --@ The same in large. Not every clip has it, the small one is shown then
    large = "https://i.ytimg.com/vi/%s/hq720.jpg",

    --@ ms until the site is given up
    timeout = 6000,
    --@ Days a title is kept until the site is asked for it again. Its rules allow 30 at most
    keep = 30,
}
