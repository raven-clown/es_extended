--@ The page of a player on the log page: gang, job, phone, police, money and vehicles, asked from the scripts that know. And who may see what
--@ Where each part comes from is in functions/config.city.server.lua. A part whose script does not run is not on the page
Config.City = {
    Enabled = true, --@ false leaves all of it out. Default | true @boolean
    --@ false takes a part away from everybody, whatever their role says
    Parts = {
        gang = true, --@ the gang now, and every one before with when, why and by whom
        job = true, --@ the job now, every change of it, who gave it, hours on duty
        phone = true, --@ the number now and before, and who they talk to most
        calls = true, --@ whom they called, when and for how long
        messages = true, --@ the chats. Nobody reads them without a key of their own, see Config.Staff
        police = true, --@ records, fines, time in jail, whether they are wanted
        money = true, --@ bank accounts and open bills
        vehicles = true, --@ the vehicles in their garages
    },
    Rows = 50, --@ most lines of a list in one part, 5 to 200. Default | 50 @number
    PageSize = 50, --@ messages and calls read at once, 10 to 100. Default | 50 @number
    --@ Seconds until opening the same chat again is written down again. The first time always is. Default | 600 @number
    ReadAgain = 600,
    ReadLog = { category = "admin", title = "Chat read", text = "%s read the chat %s of %s on the log page" }, --@ that line. The names are the reader, the chat and the player
    DutyDays = { 7, 30 }, --@ hours on duty are added up over so many days. Default | { 7, 30 } @number[]
    --@ Logs that say who gave or took a job, by the name of their event on the log page. "event" = what it did
    JobEvents = { ["agency:joined"] = "joined", ["agency:rank"] = "rank", ["agency:kicked"] = "kicked", ["agency:left"] = "left", ["admin:set_job"] = "set" },
}

--@ What a role sees of the parts above. A part that is not there is not seen. The logs themselves are open to every key, whatever its role:
--@ without money the bank accounts are not on the page, but the logs about money still are
--@ shared is everybody with raven_logs_token. That key has no name, so messages stay closed for it, whatever stands here
Config.Roles = {
    shared = { gang = true, job = true, phone = true, calls = true, police = true, money = true, vehicles = true },
    staff = { gang = true, job = true, phone = true, calls = true, police = true, money = true, vehicles = true },
    lead = { gang = true, job = true, phone = true, calls = true, messages = true, police = true, money = true, vehicles = true },
}

--@ People with a key of their own for the log page, each with one of the roles. The key is in server.cfg, 24 characters or more:
--@   set raven_logs_key_kit "another-long-random-string"
--@ Opening a chat is written to the log with the name from here. Take the line and the key away when somebody leaves the team
Config.Staff = {
    -- kit = "lead",
    -- nora = "staff",
}
