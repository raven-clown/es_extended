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
Config.Jobs = {
    police = {
        [0] = { "board", "take", "cuff", "escort", "vehicle", "search", "card", "owner", "impound" },
        [4] = { "history" },
    },
    council = {
        [0] = { "card", "search", "escort" },
    },
}

--@ true: all of it only on duty. A job without duty in the core always is
Config.Duty = true
