PhoneCards = {}

--@ Messages that only hold the number of something kept elsewhere, like an envelope or a bill. Who may see one is decided by the chat

local Cards, Chat, Chats = PhoneCards, PhoneChat, PhoneChats
local KNOWN_MOST <const> = 3000
local AT_ONCE <const> = 20

---@param kind integer The kind of the message
---@param read fun(body: string): integer|nil
---@return table cards { remember, wanted, find, one }
function Cards.new(kind, read)
    --@ { [message] = { chat, id, sender } }. older are those before them
    local known, older, count = {}, {}, 0
    local cards = {}

    function cards.remember(message, chat, id, sender)
        if count >= KNOWN_MOST then
            known, older, count = {}, known, 0
        end
        if not known[message] then
            count = count + 1
        end
        known[message] = { chat = chat, id = id, sender = sender }
        return known[message]
    end

    --@ The numbers a page asks for
    function cards.wanted(messages)
        local out = {}
        for i = 1, type(messages) == "table" and AT_ONCE or 0 do
            local message = math.tointeger(tonumber(messages[i]))
            if Chat.isId(message) then
                out[#out + 1] = message
            end
        end
        return out
    end

    --@ The cards of these messages, as far as the player sees them
    ---@param messages integer[]
    ---@return table|nil found { [message] = { chat, id, sender } }
    function cards.find(person, chat, messages)
        local room, me = Chats.enter(person, chat)
        if not room then
            return nil
        end
        local out, missing = {}, {}
        for _, message in ipairs(messages) do
            if message > me.clear then
                local one = known[message] or older[message]
                if not one then
                    missing[#missing + 1] = message
                elseif one.chat == chat then
                    out[message] = one
                end
            end
        end
        for _, row in ipairs(#missing > 0 and Config.DatabaseMessagesOf(chat, missing, me.clear) or {}) do
            local message, id = math.tointeger(tonumber(row.id)), row.kind == kind and read(row.body)
            if message and id then
                out[message] = cards.remember(message, chat, id, row.sender)
            end
        end
        return out
    end

    function cards.one(person, chat, message)
        return Chat.isId(message) and (cards.find(person, chat, { message }) or {})[message] or nil
    end

    return cards
end

return Cards
