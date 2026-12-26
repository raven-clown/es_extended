BattleCode = {}

--@ The code of a room and of its match: five characters nobody mixes up when they read them out

local Code = BattleCode

local SIGNS <const> = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
Code.LENGTH = 5

---@param random fun(least: integer, most: integer): integer
---@param taken fun(code: string): boolean
---@return string|nil code nil when nothing free was found
function Code.new(random, taken)
    for _ = 1, 50 do
        local out = {}
        for i = 1, Code.LENGTH do
            local place = random(1, #SIGNS)
            out[i] = SIGNS:sub(place, place)
        end
        local code = table.concat(out)
        if not taken(code) then
            return code
        end
    end
    return nil
end

--@ What somebody typed as a code, nil when it can be none
---@return string|nil
function Code.read(text)
    if type(text) ~= "string" or #text > 40 then
        return nil
    end
    local code = text:upper():gsub("[^%w]", "")
    if #code ~= Code.LENGTH or code:find("[01OI]") then
        return nil
    end
    return code
end

return Code
