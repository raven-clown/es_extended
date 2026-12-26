--@ Who is the council and what each grade may do: { [job] = { [grade] = rights } }. A grade also has everything of the grades below it:
--@   menu      the menu itself
--@   see       who has community service and how much is left
--@   give      giving it
--@   change    adding tasks and taking some off, in the menu together with see
--@   cancel    ending it early, in the menu together with see
--@   log       who ordered what
--@ Nobody does any of this to themselves, whatever their grade is
Config.Council = {
    council = {
        [0] = { "menu", "see", "give", "change", "cancel", "log" },
        --@ With less for the lowest grade:
        -- [0] = { "menu", "see", "give" },
        -- [2] = { "change", "cancel", "log" },
    },
}

--@ Jobs that may use community service as well once Features.police is on. They open it with the command of Config.Menu.service, or raven_police
--@ and other scripts call giveService with by, see README. Without the right menu they do not get the menu of the council
Config.Police = {
    police = {
        [2] = { "see", "give" },
        [4] = { "change", "cancel", "log" },
    },
}

--@ Only on duty. Jobs that have no duty in raven_core always are
Config.Duty = true
