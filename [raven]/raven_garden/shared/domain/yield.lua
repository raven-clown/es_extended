GardenYield = {}

--@ What a harvest gives. Rolled on the server once for a plant, so a full bag and a second try never roll again

local Yield = GardenYield

--@ The luck of a plant: a number for whether each thing comes, how many of it, and what happens to the rest of a part
---@param harvest table[] { item, least, most, chance }
---@param random fun(): number from 0 up to 1
---@return number[]
function Yield.luck(harvest, random)
    local out = {}
    for i = 1, #harvest * 3 do
        out[i] = random()
    end
    return out
end

--@ things by how lucky the plant was, times: fertiliser, level and what a thief gets
---@param luck number[]
---@param times number
---@return table[] { { item, count }, ... } each item once, in the order of the config
function Yield.of(harvest, luck, times)
    local out, places = {}, {}
    for i, entry in ipairs(harvest) do
        local chance, amount, rest = luck[i * 3 - 2], luck[i * 3 - 1], luck[i * 3]
        if chance * 100 < entry.chance then
            local count = entry.least + math.floor(amount * (entry.most - entry.least + 1))
            if not entry.fixed then
                local exact = count * times
                count = math.floor(exact)
                if rest < exact - count then
                    count = count + 1
                end
            end
            if count > 0 then
                local place = places[entry.item]
                if place then
                    out[place].count = out[place].count + count
                else
                    places[entry.item] = #out + 1
                    out[#out + 1] = { item = entry.item, count = count }
                end
            end
        end
    end
    return out
end

return Yield
