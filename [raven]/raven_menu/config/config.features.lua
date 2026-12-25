--@ Every part on its own: true, false, or a table with its options

--@ default, dialog, list     the three kinds of menus. One that is off is left to another resource that knows it
--@ hold       keeps going while a key is held
--@            delay       ms until it starts
--@            every       ms between two steps
--@            fast        ms between two steps after a while
--@            fastAfter   ms until then
--@ wrap       from the last row on to the first one, and back
--@ colors     colours, bold and new lines in the texts of scripts, written as <span style="color:...">, <b> and <br>.
--@            Off shows plain text. Every other tag is dropped either way
--@ counter    "4 of 38" next to the title
--@ hints      the line that names the keys, under a table, under a menu with values to change and in a big field
--@ numbers    a number typed into a dialog is rounded and has to be more than 0
--@            round       12.6 becomes 13
--@            positive    refuses 0 and less
--@ sounds     every sound of config.general.lua

Config.Features = {
    default = true,
    dialog = true,
    list = true,
    hold = { delay = 320, every = 90, fast = 40, fastAfter = 1400 },
    wrap = true,
    colors = true,
    counter = true,
    hints = true,
    numbers = { round = true, positive = true },
    sounds = true,
}
