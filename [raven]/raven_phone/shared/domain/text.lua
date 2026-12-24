PhoneText = {}

local Text = PhoneText

--@ Marks that turn the direction of what follows, or are not seen at all. Thai needs 200C and 200D
local function hidden(code)
    return code < 32 or code == 127 or code >= 0x80 and code < 0xA0 or code == 0x200B or code == 0x200E or code == 0x200F
        or code >= 0x202A and code <= 0x202E or code >= 0x2060 and code <= 0x2069 or code == 0xFEFF
end

--@ What a player wrote, without anything that is not text
---@param most integer Characters, not bytes
---@param lines? boolean Keeps line breaks
---@return string|nil text nil when it is no text or too long
function Text.clean(value, most, lines)
    if type(value) ~= "string" or #value > most * 4 + 64 or not utf8.len(value) then
        return nil
    end
    local out, breaks = {}, 0
    for _, code in utf8.codes(value) do
        if code == 10 and lines then
            breaks = breaks + 1
            if breaks <= 2 then
                out[#out + 1] = "\n"
            end
        elseif not hidden(code) then
            breaks = 0
            out[#out + 1] = utf8.char(code)
        end
    end
    local text = table.concat(out):match("^%s*(.-)%s*$")
    if utf8.len(text) > most then
        return nil
    end
    return text
end

return Text
