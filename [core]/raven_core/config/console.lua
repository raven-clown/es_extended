--@ What raven resources print in the server console. Every resource reads this one file.
--@ A line has a category, the resource it is from and the part of that resource, for example: error, raven_logs, discord
return {
    --@ The categories, most important first. false switches one off
    --@
    --@   cheat     a player was caught by the protection, and what was done
    --@   error     something failed: what, for whom and why
    --@   warning   something is not right but it goes on: a wrong setting, a slow database, a retry
    --@   start     what each resource loaded when the server started and how long it took
    --@   join      players who came in or left, with the time their character took to load or save
    --@   save      players saved together, with the time it took
    --@   staff     what staff did with a command or the admin panel
    --@   info      small things that are only useful while you look for a problem
    --@
    --@ The same list takes one resource, one part of it, or one category of it:
    --@
    --@   ["raven_logs"] = false                nothing of raven_logs
    --@   ["raven_logs:discord"] = false        everything of raven_logs but its Discord part
    --@   ["raven_garage:info"] = true          the small things, only of raven_garage
    --@
    --@ The more exact line wins, so a resource can be off with one part of it on.
    --@ Cheats are never hidden by switching off a resource or a part, only by cheat = false or ["raven_core:cheat"] = false
    Show = {
        cheat = true,
        error = true,
        warning = true,
        start = true,
        join = true,
        save = true,
        staff = true,
        info = false,
    },

    --@ With something in here only this is printed, and cheats. Takes the same names: { "raven_garage", "raven_logs:discord", "save" }
    Only = {},

    --@ The clock in front of a line, false for none. "%d/%m %H:%M:%S" adds the date
    Clock = "%H:%M:%S",

    --@ The word and the color of each category: ^1 red, ^2 green, ^3 yellow, ^4 blue, ^5 light blue, ^6 purple, ^7 white
    Look = {
        cheat = { label = "CHEAT", color = "^6" },
        error = { label = "ERROR", color = "^1" },
        warning = { label = "WARN", color = "^3" },
        start = { label = "START", color = "^2" },
        join = { label = "JOIN", color = "^2" },
        save = { label = "SAVE", color = "^4" },
        staff = { label = "STAFF", color = "^5" },
        info = { label = "INFO", color = "^7" },
    },

    --@ The color of names and numbers inside a line
    Accent = "^5",

    --@ Times are green, yellow from the first number of ms and red from the second.
    --@ One player whose save takes longer than the second one gives a warning too
    Slow = { join = { 1000, 3000 }, save = { 500, 2000 }, saveall = { 5000, 15000 }, start = { 3000, 10000 } },

    --@ The same kind of line at most this often, the rest is counted and told in one line. Lines = 0 for no limit.
    --@ Only in these categories, so a full server that comes back still shows each player who joins.
    --@ Players whose save was lost and wrong settings always have a line each
    Repeat = { Lines = 20, Seconds = 10, Categories = { "cheat", "error", "warning", "info" } },

    --@ Staff commands whose line shows only the name and not what was typed after it: { "setpassword" }
    Secret = {},

    Start = {
        --@ The table comes when nothing was loaded for this many seconds
        Quiet = 3,
        --@ And after this many seconds in any case. What is ready later gets a line of its own
        Longest = 60,
        --@ The raven with the release, how many scripts run and whether there is an update, above the table.
        --@ false puts one plain line there
        Mark = true,
        --@ The name next to the raven, for example the name of your server
        Name = "raven core",
    },

    --@ Whether there is a newer version of a script. One request when the server starts, for all of them together.
    --@ It asks for a list of version numbers and sends nothing about your server. Nothing is downloaded or changed
    Updates = {
        Check = true,
        Url = "https://github.com/raven-clown/es_extended/releases/latest/download/versions.json",
        --@ The start table waits at most this many seconds longer for the answer
        Wait = 5,
        --@ Where the new version is, shown when there is one
        Page = "github.com/raven-clown/es_extended/releases",
    },

    --@ The command in the server console that switches lines until the next restart, false for none
    --@   console                        what is on and off
    --@   console versions               every script with its version, asks for the newest ones again
    --@   console save off               the same names as in Show
    --@   console raven_logs:discord on
    --@   console only raven_garage      only this, more names with a space between them
    --@   console reset                  back to this file
    Command = "console",
}
