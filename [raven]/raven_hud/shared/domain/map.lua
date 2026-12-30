HudMap = {}

--@ Where the map of the game goes, so it stands right above the plate. The game counts from the lower left corner of its safe zone,
--@ across in widths of a 16:9 screen and down in heights

--@ What the game uses by itself, and how much of the screen the map then covers
local PARTS <const> = {
    { name = "minimap", x = -0.0045, y = 0.002, w = 0.150, h = 0.188888 },
    { name = "minimap_mask", x = 0.020, y = 0.032, w = 0.111, h = 0.159 },
    { name = "minimap_blur", x = -0.03, y = 0.022, w = 0.266, h = 0.237 },
}
local WIDTH <const>, HEIGHT <const> = 270 / 1080, 190.34 / 1080
local WIDE <const> = 16 / 9

---@param rect table { left, bottom, width, height } in pixels of the screen
---@param screen table { width, height }
---@param corner table { x, y } The lower left corner of the safe zone, 0 to 1
---@return table[] { name, x, y, w, h }
function HudMap.components(rect, screen, corner)
    local across, down = rect.width / screen.height / WIDTH, rect.height / screen.height / HEIGHT
    local x = (rect.left - corner.x * screen.width) / (screen.height * WIDE)
    local y = (screen.height - rect.bottom) / screen.height - corner.y
    local out = {}
    for i, part in ipairs(PARTS) do
        out[i] = { name = part.name, x = part.x * across + x, y = part.y * down + y, w = part.w * across, h = part.h * down }
    end
    return out
end

--@ The map of the game as it is without us
---@return table[]
function HudMap.usual()
    return PARTS
end

return HudMap
