--@ How a member looks on the map. This is what every squad starts with, blip and dead of a squad change single fields of it.
--@ Pictures and colors: https://docs.fivem.net/docs/game-references/blips/
Config.Blip = {
    --@ On foot (default) and by the kind of vehicle. A kind that is left out shows default.
    --@ Kinds: automobile, bike, boat, heli, plane, submarine, trailer, train
    sprites = {
        default = 1,
        automobile = 225,
        bike = 226,
        boat = 427,
        heli = 422,
        plane = 423,
        submarine = 427,
    },
    scale = 0.85,
    color = 0,
    --@ 0 to 255
    alpha = 255,
    --@ Where the member looks: "arrow" next to the blip, "cone" in front of it, "rotate" turns only the picture, false for none
    heading = "arrow",
    --@ "both", "map" (only the big map) or "radar" (only the small one)
    show = "both",
    --@ true leaves the blip out of the small map when it is too far away, false keeps it on the edge
    shortRange = false,
}

--@ A member who is down. show = false takes the blip away until they are back up, a field that is left out is the one of Config.Blip
Config.Dead = {
    show = true,
    sprite = 84,
    scale = 0.95,
    color = 1,
    heading = false,
    --@ Blinks
    flash = false,
}

--@ The text in the list of the big map. {label} is the one of the squad, {name} the player, {id} their number on the server
Config.Text = "{label} {name}"

--@ The text of squads with name = false
Config.TextWithoutName = "{label}"

--@ The fonts of the game have no Thai and other letters that are not Latin.
--@ With a font file your server streams: Config.Font = { file = "my_font", name = "My Font" }
Config.Font = false

--@ Group in the list of the big map. 7 is the one of players and shows the distance, false for none
Config.Category = 7
