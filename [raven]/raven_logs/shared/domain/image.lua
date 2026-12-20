local Image = {}
LogImage = Image

function Image.kind(data)
    if type(data) ~= "string" then
        return nil
    end
    if data:sub(1, 3) == "\xFF\xD8\xFF" then
        return "jpg"
    end
    if data:sub(1, 8) == "\x89PNG\r\n\x1a\n" then
        return "png"
    end
    if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
        return "webp"
    end
    if data:sub(1, 4) == "\x1A\x45\xDF\xA3" then
        return "webm"
    end
    return nil
end

---https only, on a host the owner listed, with no user or port that could point elsewhere.
function Image.allowed(url, hosts)
    if type(url) ~= "string" or url:find("[%s\\]") then
        return false
    end
    local authority = url:match("^https://([^/?#]+)")
    if not authority then
        return false
    end
    authority = authority:lower()
    for _, host in ipairs(hosts or {}) do
        if authority == tostring(host):lower() then
            return true
        end
    end
    return false
end

return Image
