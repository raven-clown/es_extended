local Plate = {}
AdminPlate = Plate

local CHARS <const> = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
local LENGTH <const> = 8
local RANDOM <const> = 3

function Plate.prefix(text)
    local clean = (tostring(text or ""):upper():gsub("[^%w]", ""))
    return clean:sub(1, LENGTH - RANDOM)
end

function Plate.make(prefix, taken, rand, tries)
    local head = Plate.prefix(prefix)
    rand = rand or math.random
    for _ = 1, tries or 20 do
        local tail = {}
        for i = 1, LENGTH - #head do
            local n = rand(#CHARS)
            tail[i] = CHARS:sub(n, n)
        end
        local plate = head .. table.concat(tail)
        if not taken(plate) then
            return plate
        end
    end
    return nil
end

return Plate
