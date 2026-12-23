Config.Look = {
    --@ The list. "top", "bottom", "left", "right", "top-left", "top-right", "bottom-left" or "bottom-right"
    position = "right",

    --@ Room to the edges of the screen, in percent of its height
    offset = { top = 2.0, right = 2.0, bottom = 2.0, left = 2.0 },

    --@ Size of the list
    scale = 1.0,

    --@ Width of one column, in pixels of a 1080p screen
    width = 216,

    --@ Names in one column and how many columns there are. Who does not fit is counted under the list,
    --@ but someone who talks goes before those who are quiet
    rows = 12,
    columns = 1,

    --@ The bar on top, and the channel and the count of players in it
    header = true,
    channel = true,
    count = true,

    --@ The server id behind the name
    playerId = true,

    --@ 1.0 is solid, 0.0 leaves only the text with an outline
    opacity = 0.88,

    --@ The radio itself. position is "center" or one of the places above
    radio = { position = "center", scale = 1.0 },

    --@ How round the corners are, in pixels of a 1080p screen
    radius = 10,

    --@ 1.0 is the normal speed of the motion, 0.0 turns it off
    motion = 1.0,

    colors = {
        --@ Who talks, the channel and the button to join
        accent = "#0aaffb",
        panel = "#0d1017",
        text = "#eceef3",
        muted = "#858b9c",
    },
}
