GangText = {}

--@ What players type: names, tags, colours and links

local Text = GangText

---@return integer|nil letters nil when it is not a text
function Text.length(value)
    return type(value) == "string" and utf8.len(value) or nil
end

---@return string|nil text With at most this many letters
function Text.cut(value, most)
    local stop = type(value) == "string" and utf8.len(value) and utf8.offset(value, most + 1)
    return stop and value:sub(1, stop - 1) or value
end

--@ Letters nobody sees. With them a name could look like another one, or like none at all
local HIDDEN <const> = {
    { 0xAD, 0xAD }, { 0x34F, 0x34F }, { 0x61C, 0x61C }, { 0x115F, 0x1160 }, { 0x17B4, 0x17B5 }, { 0x180B, 0x180F }, { 0x200B, 0x200B }, { 0x200E, 0x200F },
    { 0x2028, 0x202E }, { 0x2060, 0x206F }, { 0x2800, 0x2800 }, { 0x3164, 0x3164 }, { 0xFE00, 0xFE0F }, { 0xFEFF, 0xFEFF }, { 0xFFA0, 0xFFA0 }, { 0xFFF0, 0xFFFB },
    { 0xE0000, 0xE0FFF },
}
local SPACES <const> = { [0xA0] = true, [0x1680] = true, [0x202F] = true, [0x205F] = true, [0x3000] = true }

local function hidden(code)
    for i = 1, #HIDDEN do
        if code >= HIDDEN[i][1] and code <= HIDDEN[i][2] then
            return true
        end
    end
    return false
end

local function visible(text)
    local out = {}
    for _, code in utf8.codes(text) do
        if SPACES[code] or code >= 0x2000 and code <= 0x200A then
            out[#out + 1] = " "
        elseif not hidden(code) then
            out[#out + 1] = utf8.char(code)
        end
    end
    return table.concat(out)
end

--@ One line without control characters, spaces at the ends or many in a row, and without the colour codes of the game
---@return string|nil text nil when it is too short, too long or no text
function Text.clean(value, least, most)
    if type(value) ~= "string" or #value > most * 4 + 64 or not utf8.len(value) then
        return nil
    end
    local text = visible(value:gsub("%c", " "):gsub("[~<>^]", "")):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local letters = utf8.len(text)
    if not letters or letters > most or letters < least or utf8.len(Text.same(text)) < math.min(least, 1) then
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

--@ Small letters of the alphabets that have them, which string.lower only knows for A to Z
local function small(code)
    if code >= 0xC0 and code <= 0xDE and code ~= 0xD7 or code >= 0x391 and code <= 0x3AB or code >= 0x410 and code <= 0x42F then
        return code + 32
    elseif code >= 0x400 and code <= 0x40F then
        return code + 80
    elseif (code >= 0x100 and code <= 0x137 or code >= 0x14A and code <= 0x177 or code >= 0x1E00 and code <= 0x1EFF) and code % 2 == 0 then
        return code + 1
    end
    return code
end

--@ The same name in other letters counts as the same: "The Hawks" and "the  hawks"
function Text.same(name)
    if not utf8.len(name) then
        return name
    end
    local out = {}
    for _, code in utf8.codes(name) do
        --@ Joiners belong to the writing of some languages, so they stay in a name but make no other one
        if code ~= 0x200C and code ~= 0x200D then
            out[#out + 1] = utf8.char(small(code))
        end
    end
    return (table.concat(out):lower():gsub("%s+", ""))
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
