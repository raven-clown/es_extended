GardenGround = {}

--@ What only the game of the player can see: the ground in front of them, what it is made of, and water

local Ground = GardenGround
local MAP <const>, AHEAD <const>, STEEP <const> = 1, 1.0, 0.75
--@ How deep below the feet, or above them, the water may be to fill a can in it
local DEEP <const> = 2.5

local function truthy(value)
    return value and value ~= 0
end

local function probe(x, y, z)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(x, y, z + 1.0, x, y, z - 3.0, MAP, PlayerPedId(), 4)
    local _, hit, at, normal, material = GetShapeTestResultIncludingMaterial(ray)
    if truthy(hit) then
        return at, normal, material
    end
end

local function ahead(far)
    local ped = PlayerPedId()
    local coords, forward = GetEntityCoords(ped), GetEntityForwardVector(ped)
    return coords.x + forward.x * far, coords.y + forward.y * far, coords.z
end

---@return table|nil spot { x, y, z, ground } in whole centimetres
---@return string|nil why
function Ground.spot()
    local at, normal, material = probe(ahead(AHEAD))
    if not at or normal.z < STEEP then
        return nil, "slope"
    end
    return { x = GardenWire.centimetres(at.x), y = GardenWire.centimetres(at.y), z = GardenWire.centimetres(at.z), ground = math.tointeger(material) or 0 }
end

---@return integer|nil the material under the feet
function Ground.material()
    local coords = GetEntityCoords(PlayerPedId())
    local _, _, material = probe(coords.x, coords.y, coords.z)
    return material
end

---@return boolean the sea, a lake or a river is within reach
function Ground.water()
    local coords = GetEntityCoords(PlayerPedId())
    for _, far in ipairs({ 0.0, 1.5, 3.0 }) do
        local x, y, z = ahead(far)
        local found, height = GetWaterHeight(x, y, z + 1.0)
        if truthy(found) and math.abs(coords.z - 1.0 - height) <= DEEP then
            return true
        end
    end
    return false
end

return Ground
