PhonePicture = {}

--@ What a link may be and what a file really is. The name and the type a site or a player gives count for nothing

local Picture = PhonePicture

--@ The host of an https link, or nil and why not
---@param url any
---@return string|nil host, string|nil why
function Picture.host(url)
    if type(url) ~= "string" or #url > 1000 or url:find("[%s%c\"'<>\\^`{|}]") or url:find("[\128-\255]") then
        return nil, "link_bad"
    end
    local rest = url:match("^[Hh][Tt][Tt][Pp][Ss]://(.+)$")
    if not rest then
        return nil, "link_https"
    end
    local host = rest:match("^([^/%?#]+)")
    --@ A name before @, a port, or an address made of numbers is never a picture site
    if not host or host:find("[^%w%.%-]") or host:find("%.%.") or host:find("^[%.%-]") or not host:find("%.%a[%w%-]*$") then
        return nil, "link_bad"
    end
    return host:lower()
end

--@ Whether a link points to one of the sites or to something below them
---@param hosts string[]
---@return boolean allowed, string|nil why
function Picture.allowed(url, hosts)
    local host, why = Picture.host(url)
    if not host then
        return false, why
    end
    for i = 1, #hosts do
        local name = hosts[i]:lower()
        if host == name or host:sub(-#name - 1) == "." .. name then
            return true
        end
    end
    return false, "link_host"
end

local function be(data, at, size)
    return (string.unpack(">I" .. size, data, at))
end

local function jpeg(data)
    local at, last = 3, #data
    while at + 9 <= last do
        if data:byte(at) ~= 0xFF then
            return nil
        end
        local mark = data:byte(at + 1)
        if mark == 0xFF then
            at = at + 1
        elseif mark >= 0xC0 and mark <= 0xCF and mark ~= 0xC4 and mark ~= 0xC8 and mark ~= 0xCC then
            return be(data, at + 7, 2), be(data, at + 5, 2)
        elseif mark == 0xD9 or mark == 0xDA then
            return nil
        else
            at = at + 2 + be(data, at + 2, 2)
        end
    end
end

local function webp(data)
    local kind = data:sub(13, 16)
    if kind == "VP8 " and data:sub(24, 26) == "\x9d\x01\x2a" then
        local w, h = string.unpack("<I2I2", data, 27)
        return w & 0x3FFF, h & 0x3FFF
    elseif kind == "VP8L" and data:byte(21) == 0x2F then
        local bits = string.unpack("<I4", data, 22)
        return (bits & 0x3FFF) + 1, (bits >> 14 & 0x3FFF) + 1
    elseif kind == "VP8X" then
        return (string.unpack("<I3", data, 25)) + 1, (string.unpack("<I3", data, 28)) + 1
    end
end

--@ Reads the first bytes of a file
---@return string|nil kind "webp", "jpg", "png" or "gif", nil for anything else
---@return integer|nil width, integer|nil height
function Picture.read(data)
    if type(data) ~= "string" or #data < 32 then
        return nil
    end
    local kind, w, h
    if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
        kind, w, h = "webp", webp(data)
    elseif data:sub(1, 3) == "\xFF\xD8\xFF" then
        kind, w, h = "jpg", jpeg(data)
    elseif data:sub(1, 8) == "\x89PNG\r\n\x1a\n" then
        kind, w, h = "png", be(data, 17, 4), be(data, 21, 4)
    elseif data:sub(1, 4) == "GIF8" then
        kind = "gif"
        w, h = string.unpack("<I2I2", data, 7)
    end
    if not w or not h or w < 1 or h < 1 then
        return nil
    end
    return kind, w, h
end

--@ Whether a file may be kept: a webp or jpg of the right size
---@param side integer
---@param bytes integer
---@return string|nil kind, integer|nil width, integer|nil height
function Picture.keep(data, side, bytes)
    if type(data) ~= "string" or #data > bytes then
        return nil
    end
    local kind, w, h = Picture.read(data)
    if kind ~= "webp" and kind ~= "jpg" or w > side or h > side then
        return nil
    end
    --@ A webp says how long it is. More behind it would be another file
    if kind == "webp" and #data > string.unpack("<I4", data, 5) + 9 then
        return nil
    end
    return kind, w, h
end

--@ The name of a saved picture and nothing else, so no path can be asked for. It is all that is saved and sent of a picture, the
--@ long link it came from is forgotten
function Picture.isName(value)
    return type(value) == "string" and #value == 12 and value:find("^[%l%d]+$") ~= nil
end

--@ The file a request asks for: "/p/<name>.webp", or "/p/<name>_s.webp" for the small one
---@return string|nil file
function Picture.file(path)
    local name, small = path:match("^/p/([%l%d]+)(_?s?)%.webp$")
    if name and Picture.isName(name) and (small == "" or small == "_s") then
        return name .. small .. ".webp"
    end
end

return Picture
