--@ The picture next to a name in the rooms

--@ How many given pictures there are to choose from. They are drawn in the page, 1 to 12
Config.Avatars = 12

--@ Pictures from a link. The server loads the link once and keeps a small copy, so no player's computer ever asks the site
Config.Pictures = {
    --@ Sites a link may point to, with everything below them: "imgur.com" is also i.imgur.com. Only https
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
    linkSize = 4096,
    --@ ms until a site that does not answer is given up
    timeout = 8000,
    --@ Links loaded at the same time for the whole server, and how many one player may load within an hour
    atOnce = 4,
    hourly = 10,

    --@ What is kept: a square with this side in pixels, and no larger than this in KB
    side = 192,
    size = 32,

    --@ The folder in this resource, see config/functions/config.storage.server.lua to keep them somewhere else
    folder = "pictures",

    --@ How players reach this resource. nil uses the address they joined with. Behind a proxy write its address without a slash
    --@ at the end: "https://radio.example.com/raven_radiolist"
    url = nil,
}
