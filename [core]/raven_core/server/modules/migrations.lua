local FOLDER <const> = "migrations"
local TABLE_QUERY <const> = "CREATE TABLE IF NOT EXISTS `esx_migrations` (`version` INT NOT NULL, `name` VARCHAR(100) NOT NULL, `applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`version`)) ENGINE=InnoDB"
local CHECK_QUERY <const> = [[
    SELECT
        (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'owned_vehicles' AND seq_in_index = 1 AND column_name = 'owner') AS owner_index,
        (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'users' AND seq_in_index = 1 AND column_name = 'firstname') AS name_index,
        (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'users' AND column_name = 'ssn' AND is_nullable = 'NO' AND column_default IS NULL) AS strict_ssn
]]
local tolerated <const> = { "Duplicate column name", "Duplicate key name" }

local function listMigrations()
    local resourceName <const> = GetCurrentResourceName()
    local directory = io.readdir(("%s/%s"):format(GetResourcePath(resourceName), FOLDER))
    local list = {}

    if not directory then
        return list
    end

    for fileName in directory:lines() do
        local version, name = fileName:match("^(%d+)_([%w_]+)%.sql$")

        if version then
            list[#list + 1] = { version = tonumber(version), name = name, file = ("%s/%s"):format(FOLDER, fileName) }
        end
    end

    directory:close()

    table.sort(list, function(a, b)
        return a.version < b.version
    end)

    return list
end

local function splitStatements(sql)
    local statements = {}
    local current = {}

    for line in (sql .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("%S") and not line:match("^%s*%-%-") then
            current[#current + 1] = line

            if line:match(";%s*$") then
                statements[#statements + 1] = (table.concat(current, "\n"):gsub(";%s*$", ""))
                current = {}
            end
        end
    end

    if #current > 0 then
        statements[#statements + 1] = table.concat(current, "\n")
    end

    return statements
end

local function isTolerated(err)
    err = tostring(err)

    for i = 1, #tolerated do
        if err:find(tolerated[i], 1, true) then
            return true
        end
    end

    return false
end

local function apply(migration, isMariaDB)
    local sql = LoadResourceFile(GetCurrentResourceName(), migration.file)

    if not sql then
        return false, "file could not be read"
    end

    local statements = splitStatements(sql)

    for i = 1, #statements do
        local statement = statements[i]

        if not isMariaDB and statement:match("^%s*ALTER TABLE") then
            statement = statement:gsub(" IF NOT EXISTS", "")
        end

        local ok, err = pcall(MySQL.query.await, statement)

        if not ok and not isTolerated(err) then
            return false, ("statement %d: %s"):format(i, err)
        end
    end

    return true
end

local function checkSchema()
    local result = MySQL.single.await(CHECK_QUERY)

    if not result then
        return
    end

    if tonumber(result.owner_index) == 0 then
        Console.warning("database", "table %s has no index that starts with %s, garage lookups read the whole table", "owned_vehicles", "owner")
    end

    if tonumber(result.name_index) == 0 then
        Console.warning("database", "table %s has no index that starts with %s, searches for a name read the whole table", "users", "firstname")
    end

    if tonumber(result.strict_ssn) ~= 0 then
        Console.warning("database", "column %s is NOT NULL without a default, new players cannot be created until it allows NULL", "users.ssn")
    end
end

---@return number updates applied now
function Core.RunMigrations()
    if (Config.Database or {}).AutoMigrate == false then
        return 0
    end

    local count = 0

    local ok, err = pcall(function()
        MySQL.query.await(TABLE_QUERY)

        local applied = {}
        local rows = MySQL.query.await("SELECT `version` FROM `esx_migrations`")

        for i = 1, #rows do
            applied[rows[i].version] = true
        end

        local isMariaDB <const> = tostring(MySQL.scalar.await("SELECT VERSION()")):find("MariaDB", 1, true) ~= nil
        local migrations = listMigrations()

        for i = 1, #migrations do
            local migration = migrations[i]

            if not applied[migration.version] then
                local startTime <const> = GetGameTimer()
                local done, reason = apply(migration, isMariaDB)

                if done then
                    MySQL.insert.await("INSERT IGNORE INTO `esx_migrations` (`version`, `name`) VALUES (?, ?)", { migration.version, migration.name })
                    count = count + 1
                    Console.start("database", "update %03d %s applied in %s", migration.version, migration.name, Console.time(GetGameTimer() - startTime, "start"))
                else
                    Console.error("database", "update %03d %s failed, it runs again on the next start: %s", migration.version, migration.name, tostring(reason))
                end
            end
        end

        checkSchema()
    end)

    if not ok then
        Console.error("database", "the updates of the database could not run: %s", tostring(err))
    end

    return count
end
