--@ Lines in the server console. raven_core gives them their look and their switches, without it they are printed plain
local source <const> = LoadResourceFile("raven_core", "console.lua")
local chunk <const> = source and load(source, "@@raven_core/console.lua")

if chunk and pcall(chunk) and Console then
    return
end

local QUIET <const> = { start = true, info = true }

local function plain(text, ...)
    local ok, line = pcall(string.format, text, ...)
    print(ok and line or text)
end

Console = setmetatable({ reply = plain, loaded = function() end }, {
    __index = function(_, category)
        return function(part, text, ...)
            if not QUIET[category] then
                plain(("%s, %s: %s"):format(category, part, text), ...)
            end
        end
    end,
})
