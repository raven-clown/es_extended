HudRadar = {}

--@ The map of the game: when it shows, and that it stands right above the plate

local Radar, Page = HudRadar, HudPage
local feature <const>, look <const> = Page.features.map, Page.set.look
local yes <const> = Page.yes

--@ Pixels of a 1080p screen: the map, and the plate with the gap below it
local WIDTH <const>, HEIGHT <const>, PLATE <const> = 270, 160, 72
local LEFT <const>, BOTTOM <const> = 76, 66

local placed, movie = nil, nil

local function put(parts)
    for _, part in ipairs(parts) do
        SetMinimapComponentPosition(part.name, "L", "B", part.x, part.y, part.w, part.h)
    end
    --@ The game takes the new place only when the size of the map changes. In a thread, a script that calls hide must not wait for it
    CreateThread(function()
        SetBigmapActive(true, false)
        Wait(50)
        SetBigmapActive(false, false)
    end)
end

local function place()
    local width, height = GetActiveScreenResolution()
    SetScriptGfxAlign(LEFT, BOTTOM)
    local x, y = GetScriptGfxPosition(0.0, 0.0)
    ResetScriptGfxAlign()
    local key = ("%d %d %.4f %.4f"):format(width, height, x, y)
    if key == placed or height <= 0 then
        return
    end
    placed = key
    local pixel, status = height / 1080, look.status
    local size = look.scale * status.scale * pixel
    put(HudMap.components({
        left = status.left * pixel, bottom = status.bottom * pixel + PLATE * size, width = WIDTH * size, height = HEIGHT * size,
    }, { width = width, height = height }, { x = x, y = y }))
end

--@ The bars of the game below its map
local function hideBars()
    movie = movie or RequestScaleformMovie("minimap")
    if yes(HasScaleformMovieLoaded(movie)) then
        BeginScaleformMovieMethod(movie, "SETUP_HEALTH_ARMOUR")
        ScaleformMovieMethodAddParamInt(3)
        EndScaleformMovieMethod()
    end
end

---@param shown boolean The HUD is on the screen
---@param driving boolean
---@return boolean shows
function Radar.wanted(shown, driving)
    if not feature or feature.show == "never" then
        return false
    end
    return shown and (feature.show == "always" or driving)
end

--@ With each look. Another script may have changed it meanwhile
function Radar.look(on)
    if not feature then
        return
    end
    if on and feature.place then
        place()
    end
    if yes(IsRadarHidden()) == on then
        DisplayRadar(on)
    end
    if on and feature.bars then
        hideBars()
    end
end

--@ The rim around it only fits where we put it
---@return boolean
function Radar.framed(on)
    return on and feature ~= false and feature.place
end

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() or not feature then
        return
    end
    if placed then
        for _, part in ipairs(HudMap.usual()) do
            SetMinimapComponentPosition(part.name, "L", "B", part.x, part.y, part.w, part.h)
        end
        --@ A resource that stops can not wait in between
        SetBigmapActive(true, false)
        SetBigmapActive(false, false)
    end
    DisplayRadar(true)
end)
