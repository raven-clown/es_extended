local warned

local function start(row)
    warned = {}
    Config, Core = { Database = {} }, {}
    Console = setmetatable({ warning = function(_, text, ...) warned[#warned + 1] = text:format(...) end }, { __index = function() return function() end end })
    GetCurrentResourceName = function() return "raven_core" end
    GetResourcePath = function() return "." end
    GetGameTimer = function() return 0 end
    io.readdir = function() return nil end
    MySQL = {
        query = { await = function() return {} end }, scalar = { await = function() return "12.1-MariaDB" end },
        single = { await = function() return row end },
    }
    load_module("raven_core/server/modules/migrations.lua")
    Core.RunMigrations()
    io.readdir = nil
end

test("a_missing_index_on_the_names_is_told", function()
    start({ owner_index = 1, strict_ssn = 0, name_index = 0 })
    eq(#warned, 1)
    eq(warned[1]:find("users", 1, true) ~= nil and warned[1]:find("firstname", 1, true) ~= nil, true)
    start({ owner_index = 1, strict_ssn = 0, name_index = 1 })
    eq(#warned, 0)
end)
