PhoneSong = {}

--@ Songs of a story: the number of a clip from what a player pasted, and what the site says about it

local Song = PhoneSong

---@return boolean
function Song.isId(value)
    return type(value) == "string" and #value == 11 and value:find("^[%w_%-]+$") ~= nil
end

local HOSTS <const> = { ["youtube.com"] = true, ["www.youtube.com"] = true, ["m.youtube.com"] = true, ["music.youtube.com"] = true }

--@ The number of the clip a link points to. Only the number goes on from here, never the link
---@return string|nil id
function Song.ofLink(text)
    if type(text) ~= "string" or #text > 300 then
        return nil
    end
    local host, path = text:match("^%s*https?://([%w%.%-]+)/(%S+)%s*$")
    if not host then
        return nil
    end
    host = host:lower()
    local id
    if host == "youtu.be" then
        id = path:match("^([%w_%-]+)")
    elseif HOSTS[host] then
        id = path:match("^watch%?v=([%w_%-]+)") or path:match("^watch%?.-&v=([%w_%-]+)") or path:match("^shorts/([%w_%-]+)") or path:match("^embed/([%w_%-]+)") or path:match("^live/([%w_%-]+)")
    end
    return Song.isId(id) and id or nil
end

---@return boolean
function Song.isLink(text)
    return type(text) == "string" and text:find("^%s*https?://") ~= nil
end

local MARKS <const> = { amp = "&", quot = '"', apos = "'", lt = "<", gt = ">" }

--@ Titles come from a search written for a web page
function Song.plain(text)
    text = tostring(text or ""):gsub("&#(%d+);", function(code)
        code = tonumber(code)
        return code >= 32 and code < 0x110000 and not (code >= 0xD800 and code < 0xE000) and utf8.char(code) or ""
    end)
    return (text:gsub("&(%a+);", MARKS))
end

--@ The first letters of a text, "" when it is none
---@param most integer Characters, not bytes
function Song.short(text, most)
    if not utf8.len(text) then
        return ""
    end
    local at = utf8.offset(text, most + 1)
    return at and text:sub(1, at - 1) or text
end

--@ "PT1H2M3S" is how long a clip is
---@return integer seconds
function Song.seconds(text)
    local days, clock = tostring(text or ""):match("^P(%d*)D?T?(.*)$")
    if not days then
        return 0
    end
    local function part(letter)
        return math.tointeger(tonumber(clock:match("(%d+)" .. letter))) or 0
    end
    return (math.tointeger(tonumber(days)) or 0) * 86400 + part("H") * 3600 + part("M") * 60 + part("S")
end

return Song
