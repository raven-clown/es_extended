GangText = {}

--@ What players type: names, tags, colours and links

local Text = GangText

---@return integer|nil letters nil when it is not a text
function Text.length(value)
    return type(value) == "string" and utf8.len(value) or nil
end

--@ One line without control characters, spaces at the ends or many in a row, and without the colour codes of the game
---@return string|nil text nil when it is too short, too long or no text
function Text.clean(value, least, most)
    if type(value) ~= "string" or #value > most * 4 + 64 or not utf8.len(value) then
        return nil
    end
    local text = value:gsub("%c", " "):gsub("[~<>^]", ""):gsub("\u{200B}", ""):gsub("\u{200E}", ""):gsub("\u{200F}", ""):gsub("\u{202A}", "")
        :gsub("\u{202B}", ""):gsub("\u{202C}", ""):gsub("\u{202D}", ""):gsub("\u{202E}", ""):gsub("\u{2060}", ""):gsub("\u{FEFF}", "")
        :gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local letters = utf8.len(text)
    if not letters or letters < least or letters > most then
        return nil
    end
    return text
end

---@return string|nil tag "HWK"
function Text.tag(value, least, most)
    if type(value) ~= "string" or #value < least or #value > most then
        return nil
    end
    local tag = value:upper()
    return not tag:find("[^A-Z0-9]") and tag or nil
end

--@ The same name in other letters counts as the same: "The Hawks" and "the  hawks"
function Text.same(name)
    return (name:lower():gsub("%s+", ""))
end

---@return string|nil color "ce702e"
function Text.color(value)
    if type(value) ~= "string" then
        return nil
    end
    local hex = value:match("^#?(%x%x%x%x%x%x)$")
    return hex and hex:lower() or nil
end

--@ A picture may only come from a host of the list, over https, without a port or a user name in the link
---@param hosts string[]
---@return string|nil link, string|nil why
function Text.link(value, hosts)
    if type(value) ~= "string" or #value > 250 or value:find("[%s%c\"'<>\\`]") then
        return nil, "bad_link"
    end
    local host = value:match("^https://([%w%.%-]+)/.+$")
    if not host then
        return nil, "bad_link"
    end
    host = host:lower()
    for i = 1, #hosts do
        if host == tostring(hosts[i]):lower() then
            return value
        end
    end
    return nil, "bad_host"
end

return Text
