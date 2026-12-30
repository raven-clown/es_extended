PhoneChat = {}

--@ Messages: what may be in one, and the numbers they are known by

local Chat = PhoneChat
local Text = PhoneText or load_module("raven_phone/shared/domain/text.lua")
local Number = PhoneNumber or load_module("raven_phone/shared/domain/number.lua")

--@ GONE is a message its writer took back, EVENT is what happened in a chat, DATE an appointment made there.
--@ ACCOUNT, BILL, PAID, ENVELOPE and DUE are about money, only server/bills.lua, server/envelopes.lua and server/billing.lua write them
Chat.GONE, Chat.TEXT, Chat.PICTURE, Chat.PLACE, Chat.CARD, Chat.EVENT, Chat.DATE = 0, 1, 2, 3, 4, 5, 6
Chat.ACCOUNT, Chat.BILL, Chat.PAID, Chat.ENVELOPE, Chat.DUE = 7, 8, 9, 10, 11
--@ Two people, a group, a script that only writes, or a service such as the police. Only the caller is a member of the last one
Chat.PAIR, Chat.GROUP, Chat.SERVICE, Chat.DESK = 1, 2, 3, 4
Chat.MUTED, Chat.PINNED = 1, 2
Chat.REACTIONS = 6
--@ Kept with the reactions: this message is hidden for the one who has it
Chat.HIDDEN = 255

--@ Seconds of 2026-01-01
Chat.START = 1767225600
local PLACES <const> = 256

--@ The first number a message of this second can have
---@param seconds integer os.time()
function Chat.idOf(seconds)
    return math.max(0, seconds - Chat.START) * 1000 * PLACES
end

function Chat.secondsOf(id)
    return id // PLACES // 1000 + Chat.START
end

--@ Makes numbers that only go up: the time in ms and a place within it. They stay below 2^53, the page can count with them
---@param seconds integer os.time() now
---@param timer integer GetGameTimer() now
---@return fun(timer: integer): integer
function Chat.maker(seconds, timer)
    local base, last = (seconds - Chat.START) * 1000 - timer, 0
    return function(now)
        last = math.max(last + 1, (base + now) * PLACES)
        return last
    end
end

function Chat.isId(value)
    return math.type(value) == "integer" and value > 0 and value < 1 << 53
end

--@ One name for two people, whoever writes first
function Chat.pair(a, b)
    return ("%d:%d"):format(math.min(a, b), math.max(a, b))
end

--@ Everything but a picture, which the server has to look up
---@param limits table { length, name }
---@return string|nil body
function Chat.read(kind, body, limits)
    if type(body) ~= "string" then
        return nil
    end
    if kind == Chat.TEXT then
        local text = Text.clean(body, limits.length, true)
        return text ~= "" and text or nil
    end
    if kind == Chat.PLACE then
        local x, y = body:match("^(%-?%d+%.?%d*) (%-?%d+%.?%d*)$")
        x, y = tonumber(x), tonumber(y)
        if not x or not y or math.abs(x) > 12000 or math.abs(y) > 12000 then
            return nil
        end
        return ("%.1f %.1f"):format(x, y)
    end
    if kind == Chat.CARD then
        local digits, name = body:match("^(%d+) (.+)$")
        digits, name = Number.clean(digits), Text.clean(name or "", limits.name)
        return digits and name and name ~= "" and digits .. " " .. name or nil
    end
end

--@ body is the name of the picture and the text below it: "name text"
---@return string|nil name, string text
function Chat.picture(body, limits)
    if type(body) ~= "string" then
        return nil, ""
    end
    local name, rest = body:sub(1, 12), body:sub(13)
    local text = Text.clean(rest, limits.length, true)
    return text and name or nil, text or ""
end

--@ A list of phone numbers from the page, each once
---@return string[]|nil
function Chat.numbers(value, most)
    if type(value) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, most do
        local number = value[i] ~= nil and Number.clean(value[i])
        if number and not seen[number] then
            seen[number] = true
            out[#out + 1] = number
        end
    end
    return out
end

return Chat
