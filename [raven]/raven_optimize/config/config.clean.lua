Config = Config or {}

--@ Deletes old rows from the tables below, a few at a time, so nobody notices it in the game.
--@ A new entry only counts what it would delete. Look at the numbers in the console, then set try = false

--@ When it runs, by the clock of the server. {} never
Config.CleanAt = { "05:30" }

--@ Also this many minutes after the start of the resource, for servers that restart at the time above. false is off
Config.CleanAfterStart = 10

--@ How many rows are deleted at once, and the rest in between in ms. After a slow step it rests as long as the step took
Config.CleanBatch = 500
Config.CleanPause = 200

--@ The most rows of one table in one run. The others are for the next run
Config.CleanMost = 200000

--@ Typed in the server console: /optimize shows the tables, /optimize try [name] counts, /optimize run [name] deletes now.
--@ false turns it off
Config.CleanCommand = "optimize"

--@ Tables that are never touched, whatever the entries below say
Config.CleanNever = {
    "users", "user_characters", "owned_vehicles", "items", "jobs", "job_grades", "esx_migrations",
    "raven_vault", "raven_trunk", "raven_admin_bans", "raven_admin_ban_ids", "raven_admin_staff",
}

--@ The tables
--@   table    the name of the table
--@   column   the column that says when the row was made: a date, or a number of seconds or milliseconds since 1970
--@   days     how old a row has to be. hours works too, both together count together
--@   where    another condition a row has to meet, in SQL. Leave it out for every old row
--@   unit     "ms" when the column is a number of milliseconds. A number is in seconds without it
--@   try      false deletes. Everything else only counts
--@   enabled  false leaves the entry out
--@   batch, pause and most   differ from the settings above for this table
--@ An empty, zero or impossible time counts as unknown and the row stays. A date without a time zone (DATETIME) is compared
--@ with the clock of the database, so give it a day more when a script writes another time zone into it. The table needs a primary key of one column.
--@ Give the time column an index when the table is big, looking for old rows is much faster with one
Config.Clean = {
    phone_messages = {
        enabled = false,
        table = "phone_messages",
        column = "time",
        days = 7,
        try = true,
    },
    phone_calls = {
        enabled = false,
        table = "phone_calls",
        column = "time",
        days = 7,
        try = true,
    },
    -- billing = { table = "billing", column = "created_at", days = 90, where = "`paid` = 1", try = true },
}
