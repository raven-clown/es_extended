Config.Look = {
    --@ "game"   drawn by the game itself: bars in a black frame and the text of the game with its outline
    --@ These four are drawn by a page in the look of the other raven resources:
    --@ "plain"  text with a thin dark outline, nothing behind it
    --@ "card"   on a dark card with a clear edge, like the inventory and the garage
    --@ "line"   a colored line on the left, the text on a dark strip
    --@ "chip"   the number on a colored chip, the name next to it
    style = "game",

    --@ Health and armor "above" or "below" the text
    bars = "above",

    --@ "bar" draws one smooth bar, "blocks" cuts it into five pieces. In the style "game" blocks cost more to draw,
    --@ with them keep Config.Max at 24 or lower
    barStyle = "bar",

    --@ Between the parts of a line
    separator = "|",

    --@ Size of the whole label
    scale = 1.0,

    --@ Size at the end of Config.Distance, 1.0 keeps it the same from near to far
    scaleFar = 0.7,

    --@ A name fades out over the last part of the distance, 0.25 is the last quarter. 0 turns it off
    fade = 0.25,

    --@ Room between the head and the label, in meters
    height = 0.38,
}

--@ Only for the style "game". Sizes are pixels of a 1080p screen
Config.Game = {
    --@ A font number of the game (0, 1, 2, 4 or 7), or a font file your server streams: { file = "my_font", name = "My Font" }.
    --@ The fonts of the game have no Thai and other letters that are not Latin. A name with such letters is written by the
    --@ page in the style "plain" instead, the bars stay the ones of the game. With a font file of your own that never happens
    font = 4,
    textScale = 0.38,
    --@ The bars: width, height of health and armor, black frame around them and room to the text
    width = 64,
    health = 6,
    armor = 4,
    frame = 2,
    gap = 8,
    --@ How strong the color of a bar stays where it is empty, 0 leaves that part black
    empty = 0.2,
}

--@ Names to use in the other config files, or write your own as "#rrggbb"
Config.Colors = {
    text = "#eceef3",
    muted = "#b4b9c6",
    accent = "#0aaffb",
    success = "#3ecf8e",
    warning = "#f5b545",
    danger = "#ff5d5d",
    white = "#ffffff",
    lime = "#a4f362",
    yellow = "#e3b723",
    grey = "#c8c8c8",
}

--@ The color of a name and of someone who talks
Config.NameColor = "white"
Config.TalkingColor = "accent"

--@ Other colors for some players. The first line that fits counts: { of = Config.Staff, color = "danger" }
Config.NameColors = {}

--@ The color of the bar from this much health up, in percent
Config.HealthColors = {
    { from = 60, color = "lime" },
    { from = 25, color = "yellow" },
    { from = 0, color = "danger" },
}
Config.ArmorColor = "grey"

--@ The color of the ping from this many ms up
Config.PingColors = {
    { from = 200, color = "danger" },
    { from = 100, color = "warning" },
    { from = 0, color = "white" },
}
