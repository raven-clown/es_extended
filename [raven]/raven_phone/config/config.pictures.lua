--@ Pictures from outside the game: a link, one from the clipboard or a file. The server loads a link once and keeps its own copy,
--@ so nobody who looks at a picture is seen by the site it came from, and it stays when the site removes it
Config.Pictures = {
    enable = true,
    --@ The three ways to add one
    ways = { link = true, paste = true, file = true },

    --@ Sites a link may point to, with everything below them: "imgur.com" is also i.imgur.com. Only https
    --@ Links of Discord run out after a day, the copy does not
    hosts = {
        "imgur.com",
        "discordapp.com",
        "discordapp.net",
        "ibb.co",
        "postimg.cc",
        "unsplash.com",
        "pexels.com",
        "pinimg.com",
        "twimg.com",
        "giphy.com",
        "tenor.com",
        "githubusercontent.com",
    },

    --@ The largest file a link may bring, in KB. It is made smaller before it is kept
    linkSize = 8192,
    --@ ms until a site that does not answer is given up
    timeout = 8000,
    --@ Links loaded at the same time for the whole server
    atOnce = 8,

    --@ What is kept: the longest side in pixels, the size of the file in KB and the quality in percent. 2048 is more than the phone
    --@ shows on a 4K screen. The quality only goes down when a file would be larger than size. A place where the picture was taken
    --@ is never kept
    side = 2048,
    size = 2048,
    quality = 92,
    --@ The small one for lists and profiles, so a page full of pictures loads at once
    smallSide = 512,
    smallSize = 96,

    --@ Pictures of one character, and new ones within an hour
    most = 60,
    hourly = 20,
    --@ Links one character may load within an hour, with those that were looked at and not kept
    links = 40,
    --@ Pictures one character may move into the trash and back within an hour, each time the server copies the files
    moves = 200,

    --@ Albums of one character and the letters of a name
    albums = 20,
    albumName = 40,
    --@ Days a deleted picture can come back, see trash in config.features.lua. Nobody but its owner sees it meanwhile
    trashDays = 7,

    --@ The folder in this resource, see config.storage.server.lua to keep them somewhere else
    folder = "pictures",

    --@ How players reach this resource. nil uses the address they joined with. Behind a proxy write its address without a slash
    --@ at the end: "https://phone.example.com/raven_phone"
    url = nil,
    --@ Where players read the files when config.storage.server.lua keeps them somewhere else. nil: from this resource
    public = nil,
}
