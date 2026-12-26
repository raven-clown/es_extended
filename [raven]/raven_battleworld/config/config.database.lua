--@ Every database call of raven_battleworld goes through this file. Change a query here to use other tables or columns
local MATCHES <const>, PEOPLE <const>, KILLS <const>, ARMS <const> = "raven_battleworld_matches", "raven_battleworld_people", "raven_battleworld_kills", "raven_battleworld_arms"
local DAYS <const>, WEAPONS <const> = "raven_battleworld_days", "raven_battleworld_weapons"
local INSIDE <const>, SETS <const>, LOG <const> = "raven_battleworld_inside", "raven_battleworld_sets", "raven_battleworld_log"
local REPORTS <const>, GANGS <const>, EXTRA <const> = "raven_battleworld_reports", "raven_battleworld_gangs", "raven_battleworld_extra"
local SUMS <const>, FIXES <const>, PLANS <const> = "raven_battleworld_sums", "raven_battleworld_fixes", "raven_battleworld_schedule"
local PRIZES <const> = "raven_battleworld_prizes"

--@ Where the framework keeps its characters. Marks of prizes are in their metadata under this name, see config.framework.server.lua
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_battleworld"

--@ How long an answer is waited for, in ms. Without a connection there would never be one
local PATIENCE <const> = 20000
--@ The same for making the sums out of old days, which are many on a server that ran for long
local UPGRADE <const> = 15 * 60000

---@param method string of oxmysql
---@param patience integer|nil
local function ask(method, query, values, patience)
    local waiting, over = promise.new(), false
    local function finish(ok, result)
        if not over then
            over = true
            waiting:resolve({ ok = ok, result = result })
        end
    end
    Citizen.CreateThreadNow(function()
        finish(pcall(MySQL[method].await, query, values))
    end)
    if not over then
        SetTimeout(patience or PATIENCE, function()
            finish(false, "the database did not answer")
        end)
    end
    local answer = Citizen.Await(waiting)
    if not answer.ok then
        error(answer.result or "the database did not answer", 0)
    end
    return answer.result
end

local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

--@ "(?, ?, ?), (?, ?, ?)" and the values in one list
local function many(rows, width)
    local mark = "(" .. ("?, "):rep(width - 1) .. "?)"
    local marks, values = {}, {}
    for i, row in ipairs(rows) do
        marks[i] = mark
        for k = 1, width do
            values[#values + 1] = row[k]
        end
    end
    return table.concat(marks, ", "), values
end

local function places(list)
    return ("?, "):rep(#list - 1) .. "?"
end

--@ For config.database.history.lua
Config.DatabaseTools = {
    ask = ask, int = int, many = many, places = places,
    tables = {
        matches = MATCHES, people = PEOPLE, kills = KILLS, arms = ARMS, days = DAYS, weapons = WEAPONS, gangs = GANGS, extra = EXTRA, sums = SUMS, fixes = FIXES,
    },
}

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ What tables of an older version do not have yet
local function upgrade()
    for _, column in ipairs({ { LOG, "whom", "VARCHAR(100) NOT NULL DEFAULT ''" }, { MATCHES, "worth", "VARCHAR(24) NOT NULL DEFAULT ''" } }) do
        if not ask("scalar", "SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `COLUMN_NAME` = ?", { column[1], column[2] }) then
            ask("query", ("ALTER TABLE `%s` ADD COLUMN `%s` %s"):format(column[1], column[2], column[3]))
        end
    end
end

local PERSON <const> = { "matches", "wins", "losses", "mvps", "rounds", "kills", "deaths", "assists", "revives", "revived", "damage", "first", "clutch", "heads", "points" }
local WEAPON <const> = { "matches", "rounds", "kills", "deaths", "damage", "heads" }

--@ "`kills`, `deaths`" with every name put into a pattern
local function each(names, pattern)
    local out = {}
    for i, name in ipairs(names) do
        out[i] = pattern:gsub("@", "`" .. name .. "`")
    end
    return table.concat(out, ", ")
end

--@ Seconds between the clock of the game server and UTC. Days are counted by it, whatever the database thinks what time it is
local function offset(now)
    local utc = os.date("!*t", now)
    utc.isdst = os.date("*t", now).isdst
    return now - os.time(utc)
end

--@ Sums for the month and for ever out of the days, once. Tables before 1.2.0 have only days
local function months()
    if ask("scalar", ("SELECT 1 FROM `%s` WHERE `day` = 0 LIMIT 1"):format(DAYS)) or not ask("scalar", ("SELECT 1 FROM `%s` LIMIT 1"):format(DAYS)) then
        return
    end
    local queries = {}
    for _, key in ipairs({ "`day` DIV 100 * 100", "0" }) do
        queries[#queries + 1] = {
            query = ([[
                INSERT INTO `%s` (`identifier`, `day`, `mode`, `arena`, `name`, `best`, %s)
                SELECT `identifier`, %s, `mode`, `arena`, MAX(`name`), MAX(`best`), %s FROM `%s` WHERE MOD(`day`, 100) > 0 GROUP BY 1, 2, 3, 4
            ]]):format(DAYS, each(PERSON, "@"), key, each(PERSON, "SUM(@)"), DAYS),
            values = {},
        }
        queries[#queries + 1] = {
            query = ([[
                INSERT INTO `%s` (`identifier`, `day`, `weapon`, `mode`, `arena`, %s)
                SELECT `identifier`, %s, `weapon`, `mode`, `arena`, %s FROM `%s` WHERE MOD(`day`, 100) > 0 GROUP BY 1, 2, 3, 4, 5
            ]]):format(WEAPONS, each(WEAPON, "@"), key, each(WEAPON, "SUM(@)"), WEAPONS),
            values = {},
        }
    end
    for _, side in ipairs({ "a", "b" }) do
        local mine, other = side == "a" and 1 or 2, side == "a" and 2 or 1
        for _, key in ipairs({ "%Y%m%d", "%Y%m00", "0" }) do
            queries[#queries + 1] = {
                query = ([[
                    INSERT INTO `%s` (`gang`, `day`, `mode`, `arena`, `name`, `matches`, `wins`, `losses`, `points`)
                    SELECT `%s`, DATE_FORMAT(DATE_ADD('1970-01-01', INTERVAL CAST(`started` AS SIGNED) + ? SECOND), ?), `mode`, `arena`, MAX(`name_%s`), COUNT(*), SUM(`winner` = %d), SUM(`winner` = %d), SUM(`points_%s`)
                    FROM `%s` WHERE `state` = 2 AND `%s` > 0 GROUP BY 1, 2, 3, 4
                    ON DUPLICATE KEY UPDATE `matches` = `matches` + VALUES(`matches`), `wins` = `wins` + VALUES(`wins`), `losses` = `losses` + VALUES(`losses`), `points` = `points` + VALUES(`points`)
                ]]):format(GANGS, side, side, mine, other, side, MATCHES, side),
                values = { offset(os.time()), key },
            }
        end
    end
    if ask("transaction", queries, nil, UPGRADE) ~= true then
        error("the sums of the months could not be made", 0)
    end
end

--@ Runs once when the resource starts. sql/raven_battleworld.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `code` CHAR(5) NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `mode` TINYINT UNSIGNED NOT NULL,
            `arena` VARCHAR(40) NOT NULL,
            `size` TINYINT UNSIGNED NOT NULL,
            `need` TINYINT UNSIGNED NOT NULL,
            `arms` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `a` INT UNSIGNED NOT NULL DEFAULT 0,
            `b` INT UNSIGNED NOT NULL DEFAULT 0,
            `name_a` VARCHAR(60) NOT NULL DEFAULT '',
            `name_b` VARCHAR(60) NOT NULL DEFAULT '',
            `score_a` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `score_b` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `winner` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `walkover` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `rounds` TEXT NULL,
            `points_a` INT NOT NULL DEFAULT 0,
            `points_b` INT NOT NULL DEFAULT 0,
            `ranked` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `story` INT UNSIGNED NOT NULL DEFAULT 0,
            `story_a` INT UNSIGNED NOT NULL DEFAULT 0,
            `story_b` INT UNSIGNED NOT NULL DEFAULT 0,
            `creator` VARCHAR(64) NOT NULL DEFAULT '',
            `creator_name` VARCHAR(100) NOT NULL DEFAULT '',
            `started` INT UNSIGNED NOT NULL,
            `ended` INT UNSIGNED NOT NULL DEFAULT 0,
            `worth` VARCHAR(24) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            UNIQUE KEY `code` (`code`),
            KEY `state` (`state`, `ended`, `id`),
            KEY `step` (`step`),
            KEY `a` (`a`, `ended`),
            KEY `b` (`b`, `ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MATCHES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `match` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `side` TINYINT UNSIGNED NOT NULL,
            `ended` INT UNSIGNED NOT NULL,
            `rounds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `kills` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `deaths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `assists` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `revives` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `revived` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `damage` INT UNSIGNED NOT NULL DEFAULT 0,
            `first` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `clutch` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `best` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `heads` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `mvp` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `award` VARCHAR(40) NOT NULL DEFAULT '',
            `points` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`match`, `identifier`),
            KEY `person` (`identifier`, `ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PEOPLE))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `match` INT UNSIGNED NOT NULL,
            `nr` SMALLINT UNSIGNED NOT NULL,
            `round` TINYINT UNSIGNED NOT NULL,
            `at` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `killer` VARCHAR(64) NOT NULL DEFAULT '',
            `victim` VARCHAR(64) NOT NULL,
            `weapon` VARCHAR(40) NOT NULL DEFAULT '',
            `head` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `far` FLOAT NOT NULL DEFAULT 0,
            PRIMARY KEY (`match`, `nr`),
            KEY `killer` (`killer`, `victim`),
            KEY `victim` (`victim`, `killer`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(KILLS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `match` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `weapon` VARCHAR(40) NOT NULL,
            `rounds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `kills` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `deaths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `damage` INT UNSIGNED NOT NULL DEFAULT 0,
            `heads` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`match`, `identifier`, `weapon`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ARMS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `day` INT UNSIGNED NOT NULL,
            `mode` TINYINT UNSIGNED NOT NULL,
            `arena` VARCHAR(40) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `matches` INT UNSIGNED NOT NULL DEFAULT 0,
            `wins` INT UNSIGNED NOT NULL DEFAULT 0,
            `losses` INT UNSIGNED NOT NULL DEFAULT 0,
            `mvps` INT UNSIGNED NOT NULL DEFAULT 0,
            `rounds` INT UNSIGNED NOT NULL DEFAULT 0,
            `kills` INT UNSIGNED NOT NULL DEFAULT 0,
            `deaths` INT UNSIGNED NOT NULL DEFAULT 0,
            `assists` INT UNSIGNED NOT NULL DEFAULT 0,
            `revives` INT UNSIGNED NOT NULL DEFAULT 0,
            `revived` INT UNSIGNED NOT NULL DEFAULT 0,
            `damage` INT UNSIGNED NOT NULL DEFAULT 0,
            `first` INT UNSIGNED NOT NULL DEFAULT 0,
            `clutch` INT UNSIGNED NOT NULL DEFAULT 0,
            `best` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `heads` INT UNSIGNED NOT NULL DEFAULT 0,
            `points` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `day`, `mode`, `arena`),
            KEY `day` (`day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(DAYS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `day` INT UNSIGNED NOT NULL,
            `weapon` VARCHAR(40) NOT NULL,
            `mode` TINYINT UNSIGNED NOT NULL,
            `arena` VARCHAR(40) NOT NULL,
            `matches` INT UNSIGNED NOT NULL DEFAULT 0,
            `rounds` INT UNSIGNED NOT NULL DEFAULT 0,
            `kills` INT UNSIGNED NOT NULL DEFAULT 0,
            `deaths` INT UNSIGNED NOT NULL DEFAULT 0,
            `damage` INT UNSIGNED NOT NULL DEFAULT 0,
            `heads` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `day`, `weapon`, `mode`, `arena`),
            KEY `weapon` (`weapon`, `day`),
            KEY `day` (`day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WEAPONS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `code` CHAR(5) NOT NULL,
            `x` FLOAT NOT NULL,
            `y` FLOAT NOT NULL,
            `z` FLOAT NOT NULL,
            `h` FLOAT NOT NULL DEFAULT 0,
            `health` TINYINT UNSIGNED NOT NULL DEFAULT 100,
            `armour` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(INSIDE))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `name` VARCHAR(40) NOT NULL,
            `limits` TEXT NOT NULL,
            `by` VARCHAR(100) NOT NULL DEFAULT '',
            `made` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SETS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `code` CHAR(5) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `round` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `kind` TINYINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL DEFAULT '',
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `what` VARCHAR(100) NOT NULL DEFAULT '',
            `count` INT NOT NULL DEFAULT 0,
            `whom` VARCHAR(100) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `code` (`code`, `id`),
            KEY `kind` (`kind`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LOG))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `code` CHAR(5) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `side` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `round` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `x` FLOAT NOT NULL DEFAULT 0,
            `y` FLOAT NOT NULL DEFAULT 0,
            `z` FLOAT NOT NULL DEFAULT 0,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `by` VARCHAR(100) NOT NULL DEFAULT '',
            `lines` TEXT NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `code` (`code`, `id`),
            KEY `state` (`state`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(REPORTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `gang` INT UNSIGNED NOT NULL,
            `day` INT UNSIGNED NOT NULL,
            `mode` TINYINT UNSIGNED NOT NULL,
            `arena` VARCHAR(40) NOT NULL,
            `name` VARCHAR(60) NOT NULL DEFAULT '',
            `matches` INT UNSIGNED NOT NULL DEFAULT 0,
            `wins` INT UNSIGNED NOT NULL DEFAULT 0,
            `losses` INT UNSIGNED NOT NULL DEFAULT 0,
            `points` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`gang`, `day`, `mode`, `arena`),
            KEY `day` (`day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(GANGS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `stat` VARCHAR(40) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `amount` INT NOT NULL,
            `reason` VARCHAR(100) NOT NULL DEFAULT '',
            `ref` VARCHAR(80) NULL,
            `by` VARCHAR(60) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`stat`, `identifier`, `ref`),
            KEY `person` (`identifier`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(EXTRA))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `stat` VARCHAR(40) NOT NULL,
            `day` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `amount` BIGINT NOT NULL DEFAULT 0,
            PRIMARY KEY (`stat`, `day`, `identifier`),
            KEY `person` (`identifier`, `day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SUMS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `match` INT UNSIGNED NOT NULL,
            `code` CHAR(5) NOT NULL,
            `turn` SMALLINT UNSIGNED NOT NULL,
            `step` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `identifier` VARCHAR(64) NOT NULL DEFAULT '',
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `reason` VARCHAR(100) NOT NULL DEFAULT '',
            `before_a` TINYINT UNSIGNED NOT NULL,
            `before_b` TINYINT UNSIGNED NOT NULL,
            `score_a` TINYINT UNSIGNED NOT NULL,
            `score_b` TINYINT UNSIGNED NOT NULL,
            `points_a` INT NOT NULL DEFAULT 0,
            `points_b` INT NOT NULL DEFAULT 0,
            `story_a` INT NOT NULL DEFAULT 0,
            `story_b` INT NOT NULL DEFAULT 0,
            `at` INT UNSIGNED NOT NULL,
            `over` TEXT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `match` (`match`, `turn`),
            KEY `step` (`step`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(FIXES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `at` INT UNSIGNED NOT NULL,
            `terms` TEXT NOT NULL,
            `names` TEXT NOT NULL,
            `note` VARCHAR(100) NOT NULL DEFAULT '',
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `made` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PLANS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `match` INT UNSIGNED NOT NULL,
            `code` CHAR(5) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `things` TEXT NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 2,
            `made` INT UNSIGNED NOT NULL,
            `given` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `match` (`match`, `identifier`),
            KEY `person` (`identifier`, `made`),
            KEY `state` (`state`, `made`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PRIZES))
    upgrade()
    months()
end

--@ state: 1 it runs, 2 over, 3 cancelled, 4 the server stopped in the middle of it. step 1: points still have to be given

--@ Matches that ran when the server stopped. They do not count
---@return integer how many
function Config.DatabaseLost(now)
    return int(ask("update", ("UPDATE `%s` SET `state` = 4, `ended` = ? WHERE `state` = 1"):format(MATCHES), { now }))
end

---@return boolean
function Config.DatabaseCode(code)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `code` = ?"):format(MATCHES), { code }) ~= nil
end

---@param match table { code, mode, arena, size, need, arms, a, b, nameA, nameB, creator, creatorName, started }
---@return integer id
function Config.DatabaseBegin(match)
    return int(ask("insert", ([[
        INSERT INTO `%s` (`code`, `mode`, `arena`, `size`, `need`, `arms`, `a`, `b`, `name_a`, `name_b`, `creator`, `creator_name`, `started`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(MATCHES), {
        match.code, match.mode, match.arena, match.size, match.need, match.arms, match.a, match.b, match.nameA, match.nameB, match.creator, match.creatorName, match.started,
    }))
end

function Config.DatabaseCancel(id, now)
    ask("update", ("UPDATE `%s` SET `state` = 3, `ended` = ? WHERE `id` = ? AND `state` = 1"):format(MATCHES), { now, id })
end

---@return integer state 0 when there is no such match
function Config.DatabaseState(id)
    return int(ask("scalar", ("SELECT `state` FROM `%s` WHERE `id` = ?"):format(MATCHES), { id }))
end

--@ Writes a match that is over: all of it or nothing
---@param match table { id, days = numbers the sums are kept under, mode, arena, a, b, nameA, nameB, ended, scoreA, scoreB, winner, walkover, rounds, pointsA, pointsB, ranked, story, storyA, storyB, worth, step,
---  prizes = nil or { rows = { { identifier, things }, ... }, most = matches with a prize one person can have since the second since, 0 is without a limit } }
---@param people table[] { identifier, name, side, rounds, kills, deaths, assists, revives, revived, damage, first, clutch, best, heads, mvp, award, points, won, lost }
---@param arms table[] { identifier, weapon, rounds, kills, deaths, damage, heads }
---@param kills table[] { round, at, killer, victim, weapon, head, far }
function Config.DatabaseFinish(match, people, arms, kills)
    --@ Counted before and not inside of the insert, which would lock the rows of everybody else. One match is written after the other
    local prizes, had = match.prizes and match.prizes.rows or {}, {}
    if #prizes > 0 and match.prizes.most > 0 then
        local values = { match.prizes.since }
        for i, prize in ipairs(prizes) do
            values[i + 1] = prize.identifier
        end
        local query = ("SELECT `identifier`, COUNT(*) AS `count` FROM `%s` WHERE `made` >= ? AND `identifier` IN (%s) GROUP BY `identifier`"):format(PRIZES, places(prizes))
        for _, row in ipairs(ask("query", query, values) or {}) do
            had[row.identifier] = int(row.count)
        end
    end
    local queries = {
        {
            query = ([[
                UPDATE `%s` SET `state` = 2, `step` = ?, `ended` = ?, `score_a` = ?, `score_b` = ?, `winner` = ?, `walkover` = ?, `rounds` = ?, `points_a` = ?, `points_b` = ?,
                `ranked` = ?, `story` = ?, `story_a` = ?, `story_b` = ?, `worth` = ? WHERE `id` = ?
            ]]):format(MATCHES),
            values = {
                match.step, match.ended, match.scoreA, match.scoreB, match.winner, match.walkover and 1 or 0, match.rounds, match.pointsA, match.pointsB, match.ranked and 1 or 0,
                match.story, match.storyA, match.storyB, match.worth, match.id,
            },
        },
    }
    local function add(query, rows, width)
        if #rows > 0 then
            local marks, values = many(rows, width)
            queries[#queries + 1] = { query = query:format(marks), values = values }
        end
    end
    local rows = {}
    for i, p in ipairs(people) do
        rows[i] = {
            match.id, p.identifier, p.name, p.side, match.ended, p.rounds, p.kills, p.deaths, p.assists, p.revives, p.revived, p.damage, p.first, p.clutch, p.best, p.heads,
            p.mvp and 1 or 0, p.award or "", p.points,
        }
    end
    add(("INSERT INTO `%s` (`match`, `identifier`, `name`, `side`, `ended`, `rounds`, `kills`, `deaths`, `assists`, `revives`, `revived`, `damage`, `first`, `clutch`, `best`, `heads`, `mvp`, `award`, `points`) VALUES %%s"):format(PEOPLE), rows, 19)
    local days = {}
    for _, day in ipairs(match.days) do
        for i, p in ipairs(people) do
            days[i] = {
                p.identifier, day, match.mode, match.arena, p.name, 1, p.won and 1 or 0, p.lost and 1 or 0, p.mvp and 1 or 0, p.rounds, p.kills, p.deaths, p.assists, p.revives,
                p.revived, p.damage, p.first, p.clutch, p.best, p.heads, p.points,
            }
        end
        add(([[
        INSERT INTO `%s` (`identifier`, `day`, `mode`, `arena`, `name`, `matches`, `wins`, `losses`, `mvps`, `rounds`, `kills`, `deaths`, `assists`, `revives`, `revived`, `damage`, `first`, `clutch`, `best`, `heads`, `points`)
        VALUES %%s ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `matches` = `matches` + VALUES(`matches`), `wins` = `wins` + VALUES(`wins`), `losses` = `losses` + VALUES(`losses`),
        `mvps` = `mvps` + VALUES(`mvps`), `rounds` = `rounds` + VALUES(`rounds`), `kills` = `kills` + VALUES(`kills`), `deaths` = `deaths` + VALUES(`deaths`),
        `assists` = `assists` + VALUES(`assists`), `revives` = `revives` + VALUES(`revives`), `revived` = `revived` + VALUES(`revived`), `damage` = `damage` + VALUES(`damage`),
        `first` = `first` + VALUES(`first`), `clutch` = `clutch` + VALUES(`clutch`), `best` = GREATEST(`best`, VALUES(`best`)), `heads` = `heads` + VALUES(`heads`), `points` = `points` + VALUES(`points`)
    ]]):format(DAYS), days, 21)
    end
    local used = {}
    for i, w in ipairs(arms) do
        used[i] = { match.id, w.identifier, w.weapon, w.rounds, w.kills, w.deaths, w.damage, w.heads }
    end
    add(("INSERT INTO `%s` (`match`, `identifier`, `weapon`, `rounds`, `kills`, `deaths`, `damage`, `heads`) VALUES %%s"):format(ARMS), used, 8)
    local sums = {}
    for _, day in ipairs(match.days) do
        for i, w in ipairs(arms) do
            sums[i] = { w.identifier, day, w.weapon, match.mode, match.arena, 1, w.rounds, w.kills, w.deaths, w.damage, w.heads }
        end
        add(([[
        INSERT INTO `%s` (`identifier`, `day`, `weapon`, `mode`, `arena`, `matches`, `rounds`, `kills`, `deaths`, `damage`, `heads`) VALUES %%s
        ON DUPLICATE KEY UPDATE `matches` = `matches` + VALUES(`matches`), `rounds` = `rounds` + VALUES(`rounds`), `kills` = `kills` + VALUES(`kills`),
        `deaths` = `deaths` + VALUES(`deaths`), `damage` = `damage` + VALUES(`damage`), `heads` = `heads` + VALUES(`heads`)
    ]]):format(WEAPONS), sums, 11)
    end
    local gangs = {}
    for side, id in ipairs({ match.a, match.b }) do
        for _, day in ipairs(id > 0 and match.days or {}) do
            gangs[#gangs + 1] = {
                id, day, match.mode, match.arena, side == 1 and match.nameA or match.nameB, 1, match.winner == side and 1 or 0, match.winner == 3 - side and 1 or 0,
                side == 1 and match.pointsA or match.pointsB,
            }
        end
    end
    add(([[
        INSERT INTO `%s` (`gang`, `day`, `mode`, `arena`, `name`, `matches`, `wins`, `losses`, `points`) VALUES %%s
        ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `matches` = `matches` + VALUES(`matches`), `wins` = `wins` + VALUES(`wins`), `losses` = `losses` + VALUES(`losses`),
        `points` = `points` + VALUES(`points`)
    ]]):format(GANGS), gangs, 9)
    local lines = {}
    for i, k in ipairs(kills) do
        lines[i] = { match.id, i, k.round, k.at, k.killer or "", k.victim, k.weapon or "", k.head and 1 or 0, k.far }
    end
    add(("INSERT INTO `%s` (`match`, `nr`, `round`, `at`, `killer`, `victim`, `weapon`, `head`, `far`) VALUES %%s"):format(KILLS), lines, 9)
    local won = {}
    for _, prize in ipairs(prizes) do
        if match.prizes.most == 0 or (had[prize.identifier] or 0) < match.prizes.most then
            won[#won + 1] = { match.id, match.code, prize.identifier, json.encode(prize.things), RavenMarks.OWED, match.ended }
        end
    end
    add(("INSERT INTO `%s` (`match`, `code`, `identifier`, `things`, `state`, `made`) VALUES %%s"):format(PRIZES), won, 6)
    if ask("transaction", queries) ~= true then
        error("the match could not be written", 0)
    end
end

--@ Prizes somebody still gets
---@return table[] { id, code, things, made }
function Config.DatabasePrizes(identifier)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `id`, `code`, `things`, `made` FROM `%s` WHERE `identifier` = ? AND `state` = ? ORDER BY `id`"):format(PRIZES), { identifier, RavenMarks.OWED }) or {}) do
        local ok, things = pcall(json.decode, row.things)
        out[i] = { id = int(row.id), code = row.code, things = BattlePrizes.things(ok and things or nil), made = int(row.made) }
    end
    return out
end

---@return boolean whether anybody still gets one
function Config.DatabasePrizesLeft()
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `state` = ? LIMIT 1"):format(PRIZES), { RavenMarks.OWED }) ~= nil
end

function Config.DatabasePrizeGiven(id, now)
    ask("update", ("UPDATE `%s` SET `state` = ?, `given` = ? WHERE `id` = ? AND `state` = ?"):format(PRIZES), { RavenMarks.DONE, now, id, RavenMarks.OWED })
end

--@ The marks in the saved row of a player, nil without a row. The only proof that a prize was saved
---@return integer[]|nil
function Config.DatabaseMarks(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier), 0)
    end
    return RavenMarks.read(type(data) == "table" and data[MARKS] or nil)
end

--@ Matches with points nobody got yet
---@return table[] { id, code, mode, a, b, pointsA, pointsB, story, storyA, storyB, nameA, nameB }
function Config.DatabaseOwed()
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT * FROM `%s` WHERE `step` = 1 ORDER BY `id` LIMIT 1000"):format(MATCHES)) or {}) do
        out[i] = {
            id = int(row.id), code = row.code, mode = int(row.mode), a = int(row.a), b = int(row.b), pointsA = int(row.points_a), pointsB = int(row.points_b), ranked = int(row.ranked) == 1,
            story = int(row.story), storyA = int(row.story_a), storyB = int(row.story_b), nameA = row.name_a, nameB = row.name_b,
        }
    end
    return out
end

--@ Who gets points of a match without a gang
---@return table[] { identifier, points, side }
function Config.DatabaseOwedPeople(id)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `identifier`, `points`, `side` FROM `%s` WHERE `match` = ? AND `points` > 0"):format(PEOPLE), { id }) or {}) do
        out[i] = { identifier = row.identifier, points = int(row.points), side = int(row.side) }
    end
    return out
end

function Config.DatabasePaid(id)
    ask("update", ("UPDATE `%s` SET `step` = 0 WHERE `id` = ?"):format(MATCHES), { id })
end

--@ How many matches of two gangs gave rank points since then, whichever side they were on
---@return integer
function Config.DatabasePair(a, b, since)
    local query = ("SELECT COUNT(*) FROM `%s` WHERE `a` = ? AND `b` = ? AND `ended` >= ? AND `ranked` = 1"):format(MATCHES)
    return int(ask("scalar", query, { a, b, since })) + int(ask("scalar", query, { b, a, since }))
end

--@ The last results of two gangs, newest first. a is always the first of the two that are asked for
---@return table[] { a, b, winner }
function Config.DatabaseMeetings(a, b, most)
    local rows = ask("query", ([[
        (SELECT `id`, `ended`, `a`, `score_a`, `score_b`, `winner` FROM `%s` WHERE `a` = ? AND `b` = ? AND `state` = 2 ORDER BY `ended` DESC LIMIT ?)
        UNION ALL
        (SELECT `id`, `ended`, `a`, `score_a`, `score_b`, `winner` FROM `%s` WHERE `a` = ? AND `b` = ? AND `state` = 2 ORDER BY `ended` DESC LIMIT ?)
        ORDER BY `ended` DESC, `id` DESC LIMIT ?
    ]]):format(MATCHES, MATCHES), { a, b, most, b, a, most, most }) or {}
    local out = {}
    for i, row in ipairs(rows) do
        local same, winner = int(row.a) == a, int(row.winner)
        out[i] = {
            a = int(same and row.score_a or row.score_b), b = int(same and row.score_b or row.score_a),
            winner = winner == 0 and 0 or same and winner or 3 - winner,
        }
    end
    return out
end

---@param identifiers string[]
---@return table<string, integer> percent of the matches they won, nobody without a match is in it
function Config.DatabaseRates(identifiers)
    local out = {}
    if #identifiers == 0 then
        return out
    end
    local rows = ask("query", ("SELECT `identifier`, SUM(`matches`) AS `matches`, SUM(`wins`) AS `wins` FROM `%s` WHERE `identifier` IN (%s) AND `day` = 0 GROUP BY `identifier`"):format(DAYS, places(identifiers)), identifiers)
    for _, row in ipairs(rows or {}) do
        local matches = tonumber(row.matches) or 0
        if matches > 0 then
            out[row.identifier] = math.floor((tonumber(row.wins) or 0) / matches * 100 + 0.5)
        end
    end
    return out
end

--@ Where people were before a match took them away
---@param rows table[] { identifier, code, x, y, z, h, health, armour }
function Config.DatabaseInside(rows)
    if #rows == 0 then
        return
    end
    local list = {}
    for i, row in ipairs(rows) do
        list[i] = { row.identifier, row.code, row.x, row.y, row.z, row.h, row.health, row.armour }
    end
    local marks, values = many(list, 8)
    ask("query", ([[
        INSERT INTO `%s` (`identifier`, `code`, `x`, `y`, `z`, `h`, `health`, `armour`) VALUES %s
        ON DUPLICATE KEY UPDATE `code` = VALUES(`code`), `x` = VALUES(`x`), `y` = VALUES(`y`), `z` = VALUES(`z`), `h` = VALUES(`h`), `health` = VALUES(`health`), `armour` = VALUES(`armour`)
    ]]):format(INSIDE, marks), values)
end

---@return table|nil { code, x, y, z, h, health, armour }
function Config.DatabaseInsideOf(identifier)
    local row = ask("single", ("SELECT * FROM `%s` WHERE `identifier` = ?"):format(INSIDE), { identifier })
    if not row then
        return nil
    end
    return {
        code = row.code, x = tonumber(row.x) or 0.0, y = tonumber(row.y) or 0.0, z = tonumber(row.z) or 0.0, h = tonumber(row.h) or 0.0,
        health = int(row.health), armour = int(row.armour),
    }
end

--@ Only the place of this match, they can be in the next one already
function Config.DatabaseOutside(identifier, code)
    ask("update", ("DELETE FROM `%s` WHERE `identifier` = ? AND `code` = ?"):format(INSIDE), { identifier, code })
end

---@return table[] { id, name, limits, by }
function Config.DatabaseSets()
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `id`, `name`, `limits`, `by` FROM `%s` ORDER BY `id`"):format(SETS)) or {}) do
        local ok, limits = pcall(json.decode, row.limits)
        out[i] = { id = int(row.id), name = row.name, limits = ok and type(limits) == "table" and limits or {}, by = row.by }
    end
    return out
end

---@param limits table<string, integer> by the name of the weapon, so another order in the config changes nothing
---@return integer id
function Config.DatabaseSetSave(name, limits, by, now)
    return int(ask("insert", ("INSERT INTO `%s` (`name`, `limits`, `by`, `made`) VALUES (?, ?, ?, ?)"):format(SETS), { name, json.encode(limits), by, now }))
end

function Config.DatabaseSetDrop(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(SETS), { id })
end

--@ Matches for later
---@return table[] { id, at, terms, names, note, by, name }
function Config.DatabasePlans()
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `id`, `at`, `terms`, `names`, `note`, `by`, `name` FROM `%s` ORDER BY `at`, `id`"):format(PLANS), {}) or {}) do
        local terms, names = json.decode(row.terms), json.decode(row.names)
        if type(terms) == "table" and type(names) == "table" then
            out[#out + 1] = { id = int(row.id), at = int(row.at), terms = terms, names = names, note = row.note, by = row.by, name = row.name }
        end
    end
    return out
end

---@param row table { at, terms, names, note, by, name, made }
---@return integer id
function Config.DatabasePlanSave(row)
    return int(ask("insert", ("INSERT INTO `%s` (`at`, `terms`, `names`, `note`, `by`, `name`, `made`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(PLANS), {
        row.at, json.encode(row.terms), json.encode(row.names), row.note, row.by, row.name, row.made,
    }))
end

function Config.DatabasePlanDrop(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(PLANS), { id })
end

---@param rows table[] { code, at, round, kind, identifier, name, what, count, whom }
function Config.DatabaseLog(rows)
    local list = {}
    for i, row in ipairs(rows) do
        list[i] = { row.code, row.at, row.round, row.kind, row.identifier, row.name, row.what, row.count, row.whom }
    end
    if #list > 0 then
        local marks, values = many(list, 9)
        ask("query", ("INSERT INTO `%s` (`code`, `at`, `round`, `kind`, `identifier`, `name`, `what`, `count`, `whom`) VALUES %s"):format(LOG, marks), values)
    end
end

--@ What somebody asked the council, with everything that was written after it. state 1 is open, 2 done
---@param row table { id = nil for a new one, code, identifier, name, side, round, x, y, z, state, by, lines = { { from, name, text }, ... }, at }
---@return integer id
function Config.DatabaseReport(row)
    local lines = json.encode(row.lines)
    if row.id then
        ask("update", ("UPDATE `%s` SET `round` = ?, `state` = ?, `by` = ?, `lines` = ? WHERE `id` = ?"):format(REPORTS), { row.round, row.state, row.by, lines, row.id })
        return row.id
    end
    return int(ask("insert", ("INSERT INTO `%s` (`code`, `identifier`, `name`, `side`, `round`, `x`, `y`, `z`, `state`, `by`, `lines`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(REPORTS), {
        row.code, row.identifier, row.name, row.side, row.round, row.x, row.y, row.z, row.state, row.by, lines, row.at,
    }))
end

--@ The last lines of one kind, newest first
function Config.DatabaseLogs(kind, most)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT * FROM `%s` WHERE `kind` = ? ORDER BY `id` DESC LIMIT ?"):format(LOG), { kind, most }) or {}) do
        out[i] = { code = row.code, at = int(row.at), round = int(row.round), kind = int(row.kind), identifier = row.identifier, name = row.name, what = row.what, count = int(row.count) }
    end
    return out
end

--@ Matches older than that go, a few at a time. What people did in all of them stays in their days. One with a correction that is not paid
--@ yet waits
---@return boolean more
function Config.DatabaseClean(before)
    ask("update", ("DELETE FROM `%s` WHERE `state` = ? AND `made` < ? LIMIT 1000"):format(PRIZES), { RavenMarks.DONE, before })
    local settled = ("NOT EXISTS (SELECT 1 FROM `%s` f WHERE f.`match` = `%s`.`id` AND f.`step` = 1)"):format(FIXES, MATCHES)
    local rows = ask("query", ("SELECT `id`, `code` FROM `%s` WHERE `state` <> 1 AND `step` = 0 AND `ended` < ? AND %s ORDER BY `id` LIMIT 50"):format(MATCHES, settled), { before }) or {}
    if #rows == 0 then
        return false
    end
    local ids, codes = {}, {}
    for i, row in ipairs(rows) do
        ids[i], codes[i] = int(row.id), row.code
    end
    --@ The match first: somebody could correct one of them right now, then it stays with everything it has
    local queries = { { query = ("DELETE FROM `%s` WHERE `id` IN (%s) AND %s"):format(MATCHES, places(ids), settled), values = ids } }
    for _, name in ipairs({ PEOPLE, KILLS, ARMS, FIXES }) do
        queries[#queries + 1] = { query = ("DELETE FROM `%s` WHERE `match` IN (%s) AND NOT EXISTS (SELECT 1 FROM `%s` m WHERE m.`id` = `%s`.`match`)"):format(name, places(ids), MATCHES, name), values = ids }
    end
    for _, name in ipairs({ LOG, REPORTS }) do
        queries[#queries + 1] = { query = ("DELETE FROM `%s` WHERE `code` IN (%s) AND NOT EXISTS (SELECT 1 FROM `%s` m WHERE m.`code` = `%s`.`code`)"):format(name, places(codes), MATCHES, name), values = codes }
    end
    if ask("transaction", queries) ~= true then
        error("the old matches could not be deleted", 0)
    end
    return #rows == 50
end
