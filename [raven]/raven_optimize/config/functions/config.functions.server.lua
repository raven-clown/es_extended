Config.Hooks = Config.Hooks or {}

--@ Before old rows of a table are deleted on schedule. name is the key in Config.Clean. Return false to skip it this time
---@param name string the key in Config.Clean
---@return boolean|nil false skips it this time
Config.Hooks.WillClean = function(name)
    -- return #GetPlayers() < 200
end

--@ After a table was cleaned. rows is how many were deleted, ms how long it took
---@param name string the key in Config.Clean
---@param rows integer how many rows were deleted
---@param ms integer the time in milliseconds
Config.Hooks.OnCleaned = function(name, rows, ms)
end
