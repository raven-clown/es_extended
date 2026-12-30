GardenGrid = {}

--@ Plants by the square of the ground they stand in, so nobody has to look at all of them. A plant has id, x, y and z

local Grid = GardenGrid
local HALF <const>, ROW <const> = 32768, 65536

---@param size number Metres of a square
---@return table
function Grid.new(size)
    local self = { size = size, cells = {} }
    local cells = self.cells

    ---@return integer cx, integer cy
    function self.cell(x, y)
        return math.floor(x / size), math.floor(y / size)
    end

    ---@return integer
    function self.key(cx, cy)
        return (cx + HALF) * ROW + cy + HALF
    end

    ---@return integer cx, integer cy
    function self.place(key)
        return key // ROW - HALF, key % ROW - HALF
    end

    ---@return integer
    function self.keyAt(x, y)
        return self.key(self.cell(x, y))
    end

    function self.add(plant)
        local key = self.keyAt(plant.x, plant.y)
        local cell = cells[key]
        if not cell then
            cell = {}
            cells[key] = cell
        end
        cell[plant.id] = plant
        return key
    end

    function self.remove(plant)
        local key = self.keyAt(plant.x, plant.y)
        local cell = cells[key]
        if cell then
            cell[plant.id] = nil
            if next(cell) == nil then
                cells[key] = nil
            end
        end
        return key
    end

    --@ Runs with every plant within radius, nearest or not. Stops when run answers true. Height counts too when z is given
    ---@param run fun(plant: table, gap: number): boolean|nil
    function self.near(x, y, z, radius, run)
        local fromX, fromY = self.cell(x - radius, y - radius)
        local tillX, tillY = self.cell(x + radius, y + radius)
        for cx = fromX, tillX do
            for cy = fromY, tillY do
                local cell = cells[self.key(cx, cy)]
                for _, plant in pairs(cell or {}) do
                    local dx, dy, dz = plant.x - x, plant.y - y, z and plant.z - z or 0.0
                    local gap = math.sqrt(dx * dx + dy * dy + dz * dz)
                    if gap <= radius and run(plant, gap) then
                        return
                    end
                end
            end
        end
    end

    ---@return integer
    function self.count(x, y, radius)
        local found = 0
        self.near(x, y, nil, radius, function()
            found = found + 1
        end)
        return found
    end

    ---@return table|nil plant, number|nil gap
    function self.nearest(x, y, z, radius, fits)
        local best, bestGap
        self.near(x, y, z, radius, function(plant, gap)
            if (not bestGap or gap < bestGap) and (not fits or fits(plant)) then
                best, bestGap = plant, gap
            end
        end)
        return best, bestGap
    end

    --@ The nine squares around one, as keys
    ---@return integer[]
    function self.around(cx, cy)
        local out = {}
        for x = cx - 1, cx + 1 do
            for y = cy - 1, cy + 1 do
                out[#out + 1] = self.key(x, y)
            end
        end
        return out
    end

    --@ Metres from a point to the nearest edge of a square, 0 inside of it
    ---@return number
    function self.gap(x, y, cx, cy)
        local dx = math.max(cx * size - x, 0, x - (cx + 1) * size)
        local dy = math.max(cy * size - y, 0, y - (cy + 1) * size)
        return math.sqrt(dx * dx + dy * dy)
    end

    return self
end

return Grid
