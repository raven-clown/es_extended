PhonePost = {}

--@ Posts of the world chat: what a player did with one, and how pictures are written down

local Post = PhonePost

--@ FOLLOWED is about the writer, and only told to the page
Post.LIKE, Post.REPOST, Post.FOLLOWED = 1, 2, 4

--@ Who a post or a story is for
Post.ALL, Post.FOLLOWERS, Post.CLOSE = 0, 1, 2
--@ How near somebody is to the writer: nobody, a follower, a close friend who follows, the writer
Post.FAR, Post.NEAR, Post.INNER, Post.OWN = 0, 1, 2, 3

---@param features table Config.Features
---@return integer|nil audience nil when it is none, or one that is off
function Post.audience(value, features)
    if value == nil or value == false or value == Post.ALL then
        return Post.ALL
    end
    if not features.feedFollow or not features.feedAudience then
        return nil
    end
    return (value == Post.FOLLOWERS or value == Post.CLOSE and features.feedClose) and value or nil
end

--@ A post for all of a private account is one for its followers
---@param open boolean Whether everybody may see it
---@return integer audience
function Post.reach(audience, open)
    return open and Post.ALL or math.max(Post.FOLLOWERS, audience)
end

---@param level integer
function Post.sees(level, audience, open)
    return level >= Post.reach(audience, open)
end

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
