--@ Starts everything, and what other scripts can ask

local Desk = HubDesk
local book <const> = Desk.book

for _, name in ipairs({ "onResourceStart", "onResourceStop" }) do
    AddEventHandler(name, Desk.forget)
end

--@ Opens the window of a player
---@param playerId integer the server id of the player
---@param page string|nil "home", "news", "report", "settings" or the name of a page of config.buttons.lua
---@return boolean sent false for somebody without a character
exports("open", function(playerId, page)
    playerId = tonumber(playerId)
    if not playerId or not Config.FrameworkPlayer(playerId) then
        return false
    end
    TriggerClientEvent("raven_hub:open", playerId, type(page) == "string" and page or nil)
    return true
end)

---@param playerId integer the server id of the player
---@return boolean sent
exports("close", function(playerId)
    playerId = tonumber(playerId)
    if not playerId or not Config.FrameworkPlayer(playerId) then
        return false
    end
    TriggerClientEvent("raven_hub:close", playerId)
    return true
end)

local count = 0
for _, page in ipairs(book.categories) do
    count = count + #page.buttons
end
Console.loaded(count, "buttons")
