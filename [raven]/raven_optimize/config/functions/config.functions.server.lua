Config.Hooks = Config.Hooks or {}

--@ Before old rows of a table are deleted on schedule. name is the key in Config.Clean. Return false to skip it this time
Config.Hooks.WillClean = function(name)
    -- return #GetPlayers() < 200
end

--@ After a table was cleaned. rows is how many were deleted, ms how long it took
Config.Hooks.OnCleaned = function(name, rows, ms)
end
