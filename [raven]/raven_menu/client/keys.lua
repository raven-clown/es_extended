local settings = Menus.settings
local hold = settings.features.hold
local REPEATS <const> = { up = true, down = true, left = true, right = true }

--@ The key that is held. Another key takes over, letting go ends it
local down = nil

local function truthy(value)
    return value and value ~= 0
end

--@ Somebody types in another window, or the map is open
local function away()
    return truthy(IsPauseMenuActive()) or truthy(IsNuiFocused()) and not truthy(IsNuiFocusKeepingInput())
end

local function keepOn(mine, menu)
    CreateThread(function()
        local began = GetGameTimer()
        Wait(hold.delay)
        while down == mine and Menus.listening() == menu and not away() and Menus.press(mine.name, true) do
            Wait(GetGameTimer() - began > hold.fastAfter and hold.fast or hold.every)
        end
        if down == mine then
            down = nil
        end
    end)
end

local function pressed(name)
    local menu = Menus.listening()
    if not menu or away() then
        return
    end
    --@ Before the script hears of it, which may take its time while the key is let go
    local mine = { name = name }
    down = mine
    if hold and REPEATS[name] then
        keepOn(mine, menu)
    end
    if not Menus.press(name) and down == mine then
        down = nil
    end
end

for i = 1, #RavenMenuSettings.KEYS do
    local name = RavenMenuSettings.KEYS[i]
    local command = "raven_menu_" .. name
    RegisterCommand("+" .. command, function()
        pressed(name)
    end, false)
    RegisterCommand("-" .. command, function()
        if down and down.name == name then
            down = nil
        end
    end, false)
    RegisterKeyMapping("+" .. command, Config.Locale["key_" .. name] or name, "keyboard", settings.keys[name] or "")
end
