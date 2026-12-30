HudVehicles = {}

--@ Which face a vehicle gets and whether it has belts

--@ Classes of the game that are no car
local KINDS <const> = { [8] = "bike", [13] = "slow", [14] = "boat", [15] = "plane", [16] = "plane", [21] = "slow" }

---@param vehicle table { class, model, quad }
---@param own table<integer, table> By model: { kind, belt, top }
---@return table { kind, belt, top }
function HudVehicles.of(vehicle, own)
    local mine = own[vehicle.model] or {}
    local kind = mine.kind or KINDS[vehicle.class] or "car"
    local belt = mine.belt
    if belt == nil then
        belt = kind == "car" and not vehicle.quad
    end
    return { kind = kind, belt = belt, top = mine.top }
end

return HudVehicles
