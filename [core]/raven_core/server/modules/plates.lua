local LETTERS <const> = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local issued = {}

---Upper-case letters for the start of a plate when the text is 3 or 4 letters A-Z, otherwise nil.
---@param text any
---@return string|nil
function Core.PlateLetters(text)
    if type(text) ~= "string" then
        return nil
    end
    local upper = text:upper()
    return upper:match("^%u%u%u%u?$") and upper or nil
end

---Draws a plate like `ABC 123`, `ABC 1234` or `ABCD 123` until `taken(plate)` returns false.
---@param letters? string 3 or 4 letters to start with, random letters when nil or invalid
---@param taken fun(plate: string): boolean
---@param rand? fun(m: integer, n: integer): integer
---@param tries? integer
---@return string|nil
function Core.MakePlate(letters, taken, rand, tries)
    rand = rand or math.random
    local fixed = Core.PlateLetters(letters)
    for _ = 1, tries or 50 do
        local head = fixed
        if not head then
            local out = {}
            for i = 1, rand(3, 4) do
                local n = rand(1, 26)
                out[i] = LETTERS:sub(n, n)
            end
            head = table.concat(out)
        end
        local digits = {}
        for i = 1, #head == 3 and rand(3, 4) or 3 do
            digits[i] = tostring(rand(0, 9))
        end
        local plate = head .. " " .. table.concat(digits)
        if not taken(plate) then
            return plate
        end
    end
    return nil
end

local function inWorld(plate)
    local vehicles = GetAllVehicles()
    for i = 1, #vehicles do
        local text = GetVehicleNumberPlateText(vehicles[i])
        if type(text) == "string" and text:upper():match("^%s*(.-)%s*$") == plate then
            return true
        end
    end
    return false
end

local function taken(plate)
    if issued[plate] then
        return true
    end
    issued[plate] = true
    if inWorld(plate) then
        return true
    end
    local ok, hit = pcall(MySQL.scalar.await, "SELECT 1 FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
    return not ok or hit ~= nil
end

---A plate no owned vehicle, no vehicle in the world and no earlier call uses. Waits on the database, so call it from a thread.
---@param letters? string 3 or 4 letters to start with
---@return string|nil plate nil when 50 draws found nothing free or the database is down
function Core.GeneratePlate(letters)
    return Core.MakePlate(letters, taken)
end

exports("generatePlate", function(letters)
    return Core.GeneratePlate(letters)
end)
