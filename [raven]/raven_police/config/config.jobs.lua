--@ Who may do what: the job, then the lowest grade, then the rights. A higher grade also has everything of the lower ones.
--@
--@   card       identity card
--@   cuff       handcuffs on and off
--@   escort     walking somebody in handcuffs along
--@   vehicle    putting them into a vehicle and taking them out
--@   search     searching somebody. raven_inventory has to know the job as well, see Config.Search.jobs there
--@   owner      whose vehicle this is
--@   impound    sending a vehicle to the pound
--@   board      seeing the cases
--@   take       going to a case and closing it. Whoever has it counts as police for countPolice
--@   history    old cases
--@   charge     charging somebody, with a fine and jail
--@   change     setting another fine and another time while charging, as far as Config.Charge.change goes
--@   records    looking people up
--@   wanted     warrants and who to look out for
--@   release    letting prisoners out earlier, or giving them less time
--@   curfew     opening a curfew, and ending any of them
--@   chase      the countdown for a vehicle that has to stop
Config.Jobs = {
    police = {
        [0] = { "board", "take", "cuff", "escort", "vehicle", "search", "card", "owner", "impound", "chase" },
        [2] = { "charge", "records", "curfew" },
        [4] = { "history", "wanted", "change" },
        [6] = { "release" },
    },
    council = {
        [0] = { "card", "search", "escort" },
        [2] = { "curfew" },
    },
}

--@ true: all of it only on duty. A job without duty in the core always is
Config.Duty = true
