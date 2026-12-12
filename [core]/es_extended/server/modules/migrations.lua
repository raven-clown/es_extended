local FOLDER <const> = "migrations"
local TABLE_QUERY <const> = "CREATE TABLE IF NOT EXISTS `esx_migrations` (`version` INT NOT NULL, `name` VARCHAR(100) NOT NULL, `applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`version`)) ENGINE=InnoDB"
local CHECK_QUERY <const> = [[
    SELECT
        (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'owned_vehicles' AND seq_in_index = 1 AND column_name = 'owner') AS owner_index,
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
        ESX.Trace('warning', "Table ^5owned_vehicles^7 has no index that starts with ^5owner^7, garage lookups read the whole table", true)
    end

    if tonumber(result.strict_ssn) ~= 0 then
        ESX.Trace('warning', "Column ^5users.ssn^7 is NOT NULL without a default, new players cannot be created until it allows NULL", true)
    end
end

function Core.RunMigrations()
    if (Config.Database or {}).AutoMigrate == false then
        return
    end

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
                local done, reason = apply(migration, isMariaDB)

                if done then
                    MySQL.insert.await("INSERT IGNORE INTO `esx_migrations` (`version`, `name`) VALUES (?, ?)", { migration.version, migration.name })
                    print(("[^2es_extended^7] database migration ^5%03d_%s^7 applied"):format(migration.version, migration.name))
                else
                    ESX.Trace('error', ("Database migration ^5%03d_%s^7 failed, it runs again on the next start: %s"):format(migration.version, migration.name, reason), true)
                end
            end
        end

        checkSchema()
    end)

    if not ok then
        ESX.Trace('error', ("Database migrations could not run: %s"):format(err), true)
    end
end
