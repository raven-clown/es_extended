--@ Searching other players
--@ command: searches the closest player, leave empty to only allow searching through the exports
--@ duty: true lets these jobs search only on duty. A job without duty in the core always is
--@ jobs: which jobs may search and what they may move, same list format as Config.ItemActions
--@ confiscate = true: what the job takes is removed from the target and handed to
--@ Config.Hooks.OnConfiscate instead of the searcher's pockets (evidence lockers)
--@ Admins search anyone from any distance with /inv <id>, adminGroup is the lowest group that can
Config.Search = {
    enabled = true,
    command = "search",
    distance = 3.0,
    adminCommand = "inv",
    adminGroup = "admin",
    duty = true,
    jobs = {
        police = {
            minGrade = 0,
            confiscate = false,
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
        council = {
            minGrade = 0,
            confiscate = false,
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
    },
}
