--@ GTA takes at most 99 bytes in one piece, so longer text is cut between characters
local function feed(text)
    BeginTextCommandThefeedPost("CELL_EMAIL_BCON")
    local from = 1
    while from <= #text do
        local to = math.min(from + 98, #text)
        while to < #text and to > from and (text:byte(to + 1) & 0xC0) == 0x80 do
            to = to - 1
        end
        AddTextComponentSubstringPlayerName(text:sub(from, to))
        from = to + 1
    end
    EndTextCommandThefeedPostTicker(false, true)
end

--@ Shows a message to this player. Change it to use your own notification resource
--@ kind is "success", "error" or "info", code is the key of the text in config.locale.lua
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua
function Config.Notify(text, kind, code)
    if GetResourceState("es_extended") == "started" or GetResourceState("raven_core") == "started" then
        TriggerEvent("esx:showNotification", text, kind)
        return
    end
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:push({ text = text, kind = kind })
        return
    end
    feed(text)
end
