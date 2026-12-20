--@ Used when Config.Extensions.garage is "owned_vehicles". plate is trimmed and upper case
---@return { owner: string, vehicle: string }|nil
function Config.DatabaseVehicle(plate)
    return MySQL.single.await("SELECT `owner`, `vehicle` FROM `owned_vehicles` WHERE `plate` = ?", { plate })
end
