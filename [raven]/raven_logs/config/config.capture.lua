--@ Which resource takes the pictures
--@ 'auto' uses screencapture when it runs, otherwise screenshot-basic. 'custom' calls the functions below
--@ 'auto' | 'screencapture' | 'screenshot-basic' | 'custom'. Default | 'auto' @string
Config.Capture = {
    Provider = "auto",
    --@ Largest picture and clip that is kept, in megabytes
    MaxImageMb = 8,
    MaxVideoMb = 64,
    --@ Hosts a custom function may answer with a link to, for example { "cdn.example.com" }
    --@ The server downloads the file and keeps its own copy, so a link that expires later does not matter
    ImageHosts = {},
    Custom = {
        --@ Resource that must be running for your functions to work, "" for none
        Resource = "",
        --@ Resource that must be running on the player's game, checked by the guard, "" for none
        ClientResource = "",
        --@ Set to function(src, options, done) to take a picture
        --@ options: width, height, quality, encoding, timeout, probe
        --@ Answer done(result) with a data: URI or a link on ImageHosts, or done(nil, "reason")
        --@ probe is the guard's hidden test: its picture is thrown away, so do not upload it anywhere public
        Image = nil,
        --@ Set to function(src, options, done) to record a webm clip, options: seconds, width, height
        Video = nil,
    },
}
