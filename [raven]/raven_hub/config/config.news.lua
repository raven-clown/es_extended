--@ Announcements, the newest first. They change with a restart of the resource
--@   title      one line
--@   date       shown as it is written
--@   tag        a word above the title, can be left out
--@   text       what players read, "\n" begins a new line
--@   image      a picture above the text, about 1000 x 360, see Config.Images. Can be left out
--@   jobs       only shown to these jobs: { police = 0 }
--@   button     words of a button below it, with what it does, the same as in config.buttons.lua
Config.News = {
    {
        title = "The city has a new front page",
        date = "30 December 2026",
        tag = "New",
        text = "Everything is in one place now: who is online, what comes next, and the way to your gang, the shops and your work.\n\nOpen it with its key at any time. The key can be changed in the settings of the game.",
    },
    {
        title = "Rules of the street race",
        date = "28 December 2026",
        tag = "Event",
        text = "Any car is allowed. Be at the start five minutes before a round.\n\nWho drives into somebody on purpose is out for the rest of the evening.",
    },
}
