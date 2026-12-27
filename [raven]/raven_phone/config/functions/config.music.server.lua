--@ Where songs come from. Another site needs its own two functions here and its own player on the page
local M <const> = Config.Music
local KEY <const> = "raven_phone_youtube"

---@return table|nil body, integer status
local function get(url)
    local answer, open = promise.new(), true
    local function finish(value)
        if open then
            open = false
            answer:resolve(value)
        end
    end
    SetTimeout(M.timeout, function()
        finish({ 0 })
    end)
    PerformHttpRequest(url, function(status, body)
        finish({ status, body })
    end, "GET", "", { ["Accept"] = "application/json" })
    local got = Citizen.Await(answer)
    local ok, body = pcall(json.decode, type(got[2]) == "string" and got[2] or "")
    return got[1] == 200 and ok and type(body) == "table" and body or nil, got[1]
end

local function escape(text)
    return (text:gsub("[^%w%-_%.~]", function(c)
        return ("%%%02X"):format(c:byte())
    end))
end

--@ Whether songs can be searched by name
---@return boolean
function Config.MusicSearches()
    return GetConvar(KEY, "") ~= ""
end

---@param query string what the player typed
---@param most integer how many songs at most
---@return table|nil songs { { id, title, artist, seconds }, ... }, string|nil why "full" when the key has no search left today
function Config.MusicSearch(query, most)
    local body, status = get(("https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&videoEmbeddable=true&videoSyndicated=true&videoCategoryId=10&maxResults=%d&safeSearch=%s&q=%s&key=%s")
        :format(most, M.safe, escape(query), escape(GetConvar(KEY, ""))))
    if not body then
        return nil, status == 403 and "full" or nil
    end
    local out, ids = {}, {}
    for _, item in ipairs(type(body.items) == "table" and body.items or {}) do
        local about = item.snippet
        if item.id and about then
            out[#out + 1] = { id = item.id.videoId, title = about.title, artist = about.channelTitle, seconds = 0 }
            ids[#ids + 1] = tostring(item.id.videoId)
        end
    end
    --@ How long they are is a request of its own that costs next to nothing
    local more = #ids > 0 and get(("https://www.googleapis.com/youtube/v3/videos?part=contentDetails&id=%s&key=%s"):format(escape(table.concat(ids, ",")), escape(GetConvar(KEY, ""))))
    for _, item in ipairs(more and type(more.items) == "table" and more.items or {}) do
        for _, one in ipairs(out) do
            if one.id == item.id and item.contentDetails then
                one.seconds = PhoneSong.seconds(item.contentDetails.duration)
            end
        end
    end
    return out
end

--@ A clip that is gone, private or not to be shown on other sites has none
---@param id string the id of the clip
---@return table|nil song { title, artist }, boolean|nil away true when the site did not answer
function Config.MusicAbout(id)
    local body, status = get("https://www.youtube.com/oembed?format=json&url=" .. escape("https://www.youtube.com/watch?v=" .. id))
    return body and { title = body.title, artist = body.author_name } or nil, status == 0 or status == 429 or status >= 500
end
