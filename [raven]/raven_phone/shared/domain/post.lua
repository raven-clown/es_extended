PhonePost = {}

--@ Posts of the world chat: what a player did with one, and how pictures are written down

local Post = PhonePost

Post.LIKE, Post.REPOST = 1, 2

--@ The names of the pictures from the page, each once
---@return string[]|nil names nil when it is no list, or too long
function Post.names(value, most, isName)
    if value == nil or value == false then
        return {}
    end
    if type(value) ~= "table" or #value > most then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, #value do
        if not isName(value[i]) then
            return nil
        end
        if not seen[value[i]] then
            seen[value[i]] = true
            out[#out + 1] = value[i]
        end
    end
    return out
end

---@param list table { { name, width, height }, ... }
---@return string pictures "name width height,name width height"
function Post.pictures(list)
    local out = {}
    for i, p in ipairs(list) do
        out[i] = ("%s %d %d"):format(p.name, p.width, p.height)
    end
    return table.concat(out, ",")
end

return Post
