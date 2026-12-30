--@ The rows job scripts add to the page for work notifications: raven_police and raven_ambulance. Change this file for another one.
--@ A service without an entry here, or one whose script does not run, only has the rows of the phone

---@return any value nil when the resource does not run or has no such export
local function ask(resource, name)
    if GetResourceState(resource) ~= "started" then
        return nil
    end
    local ok, value = pcall(function()
        return exports[resource][name]()
    end)
    return ok and value or nil
end

--@ { [name of the service in config.calls.lua] = function }, asked when the page opens, only for a service the player works for.
--@ A row is { key, label, text, parts }:
--@   key    what the server and the script know the row by: small letters, or "case:<id>"
--@   label  the text of the row, text is a line below it
--@   parts  what can be turned off alone: { "sound", "vibration", "banner" }. Without it all three
Config.WorkRows = {
    ---@return table[] rows
    police = function()
        local rows = {}
        for i, kind in ipairs(ask("raven_police", "getKinds") or {}) do
            rows[i] = { key = "case:" .. kind.id, label = kind.label }
        end
        return rows
    end,

    ---@return table[] rows
    ambulance = function()
        local L <const>, rows = Config.Locale, {}
        for i, key in ipairs(ask("raven_ambulance", "getNotices") or {}) do
            --@ The card of the question can not go away alone, somebody waits for an answer
            rows[i] = { key = key, label = L["work_" .. key] or key, text = L["work_" .. key .. "_text"], parts = key == "queue" and { "sound", "vibration" } or nil }
        end
        return rows
    end,
}
