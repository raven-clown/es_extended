PhonePlain = {}

--@ A message as fields with names, for somebody who reads it outside the phone

local Plain = PhonePlain
local Chat = PhoneChat or load_module("raven_phone/shared/domain/chat.lua")

local KINDS <const> = {
    [Chat.GONE] = "gone", [Chat.TEXT] = "text", [Chat.PICTURE] = "picture", [Chat.PLACE] = "place", [Chat.CARD] = "contact", [Chat.EVENT] = "event",
    [Chat.DATE] = "date", [Chat.ACCOUNT] = "account", [Chat.BILL] = "bill", [Chat.PAID] = "paid", [Chat.ENVELOPE] = "envelope", [Chat.DUE] = "due",
}
Plain.ROOMS = { [Chat.PAIR] = "pair", [Chat.GROUP] = "group", [Chat.SERVICE] = "service", [Chat.DESK] = "service" }
Plain.CALLS = { "out", "in", "missed", "missed" }

local function filled(text)
    return text and text ~= "" and text or nil
end

local READ <const> = {
    text = function(body)
        return { text = body }
    end,
    picture = function(body)
        local name, w, h, text = body:match("^([%l%d]+) (%d+) (%d+) ?(.*)$")
        return { picture = name, width = tonumber(w), height = tonumber(h), text = filled(text) }
    end,
    place = function(body)
        local x, y = body:match("^(%S+) (%S+)$")
        return { x = tonumber(x), y = tonumber(y) }
    end,
    contact = function(body)
        local number, name = body:match("^(%d+) (.+)$")
        return { number = number, name = name }
    end,
    event = function(body)
        local what, text = body:match("^(%l+) ?(.*)$")
        return { event = what, text = filled(text) }
    end,
    date = function(body)
        local at, title = body:match("^%d+ (%d+) (.*)$")
        return { starts = math.tointeger(tonumber(at)), text = filled(title) }
    end,
    account = function(body)
        return { account = body }
    end,
    bill = function(body)
        local amount, note = body:match("^%d+ (%d+) %d+ ?(.*)$")
        return { amount = math.tointeger(tonumber(amount)), text = filled(note) }
    end,
    paid = function(body)
        local amount, note = body:match("^%S+ %d+ (%d+) ?(.*)$")
        return { amount = math.tointeger(tonumber(amount)), text = filled(note) }
    end,
    due = function(body)
        local bill, amount, label = body:match("^(%d+) (%d+) ?(.*)$")
        return { bill = math.tointeger(tonumber(bill)), amount = math.tointeger(tonumber(amount)), text = filled(label) }
    end,
}

---@param kind integer
---@param body string
---@return table fields kind is a word
function Plain.read(kind, body)
    local word = KINDS[kind] or "gone"
    local out = READ[word] and READ[word](type(body) == "string" and body or "") or {}
    out.kind = word
    return out
end

return Plain
