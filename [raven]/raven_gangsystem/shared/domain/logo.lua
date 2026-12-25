GangLogo = {}

--@ What a logo may be. The name and the type a player gives a file count for nothing, only its bytes do.
--@ A gang has one of three: the name of a file in html/logos, a link, or "/" and the 12 letters of a picture it uploaded

local Logo = GangLogo

--@ The small one is for lists, a page full of gangs does not load every logo in full
Logo.SMALL = 160
Logo.SMALL_KB = 96

local MARK <const> = "\x89PNG\r\n\x1a\n"
local MOST_PARTS <const> = 2048
--@ Bits a pixel may have for each kind of colour
local DEPTHS <const> = {
    [0] = { [1] = true, [2] = true, [4] = true, [8] = true, [16] = true },
    [2] = { [8] = true, [16] = true },
    [3] = { [1] = true, [2] = true, [4] = true, [8] = true },
    [4] = { [8] = true, [16] = true },
    [6] = { [8] = true, [16] = true },
}
--@ Parts that are kept, with the longest they can be. Texts, places, other pictures and everything else a file can hold is left out
local SIDE_PARTS <const> = { PLTE = 768, tRNS = 256, gAMA = 4, sRGB = 1 }

--@ The picture with nothing but the picture in it
---@param data any
---@return string|nil png, integer|nil width, integer|nil height, boolean|nil clear nil for anything that is not one whole PNG. clear is
---   whether it can be transparent at all, whether it is only shows when the picture is unpacked
function Logo.clean(data)
    if type(data) ~= "string" or #data < 57 or data:sub(1, 8) ~= MARK then
        return nil
    end
    local out, at, count = { MARK }, 9, 0
    local width, height, colour
    local palette, clear, started, over = false, false, false, false
    while true do
        count = count + 1
        if count > MOST_PARTS or at + 11 > #data then
            return nil
        end
        local length, name = string.unpack(">I4c4", data, at)
        local stop = at + 11 + length
        if stop > #data or name:find("[^%a]") then
            return nil
        end
        if count == 1 then
            if name ~= "IHDR" or length ~= 13 then
                return nil
            end
            local depth, packing, filter, lace
            width, height, depth, colour, packing, filter, lace = string.unpack(">I4I4BBBBB", data, at + 8)
            if width < 1 or height < 1 or not (DEPTHS[colour] and DEPTHS[colour][depth]) or packing ~= 0 or filter ~= 0 or lace > 1 then
                return nil
            end
            out[2] = data:sub(at, stop)
            clear = colour == 4 or colour == 6
        elseif name == "IDAT" then
            if over or colour == 3 and not palette then
                return nil
            end
            if not started then
                local first, second = data:byte(at + 8, at + 9)
                if length < 2 or first & 15 ~= 8 or second & 32 ~= 0 or (first * 256 + second) % 31 ~= 0 then
                    return nil
                end
            end
            started = true
            out[#out + 1] = data:sub(at, stop)
        elseif name == "IEND" then
            --@ More behind the end would be another file
            if length ~= 0 or not started or stop ~= #data then
                return nil
            end
            out[#out + 1] = data:sub(at, stop)
            return table.concat(out), width, height, clear
        else
            over = started
            if SIDE_PARTS[name] then
                if started or length > SIDE_PARTS[name] then
                    return nil
                end
                palette, clear = palette or name == "PLTE", clear or name == "tRNS"
                out[#out + 1] = data:sub(at, stop)
            elseif name:find("^%u") then
                return nil
            end
        end
        at = stop + 1
    end
end

---@param least integer The smallest side in pixels
---@param most integer The largest one
---@param bytes integer
---@return string|nil png, string|nil why
function Logo.keep(data, least, most, bytes)
    if type(data) == "string" and #data > bytes then
        return nil, "logo_big"
    end
    local png, width, height, clear = Logo.clean(data)
    if not png then
        return nil, "logo_type"
    elseif width ~= height or width > most then
        return nil, "logo_shape"
    elseif width < least then
        return nil, "logo_small"
    elseif not clear then
        return nil, "logo_solid"
    end
    return png
end

---@return string|nil name Of a picture a gang uploaded
function Logo.name(logo)
    return type(logo) == "string" and #logo == 13 and logo:match("^/([%l%d]+)$") or nil
end

--@ The two files of a picture
function Logo.files(name)
    return name .. ".png", name .. "_s.png"
end

--@ The file a request asks for: "/logo/<name>.png", or "/logo/<name>_s.png" for the small one
---@return string|nil file
function Logo.file(path)
    local name, small = path:match("^/logo/([%l%d]+)(_?s?)%.png$")
    if name and #name == 12 and (small == "" or small == "_s") then
        return name .. small .. ".png"
    end
end

--@ What an <img> can use, also in the page of another resource
---@param base string|nil Where the uploaded ones are
---@return string|nil
function Logo.address(logo, resource, base)
    if type(logo) ~= "string" or logo == "" then
        return nil
    elseif logo:find("://", 1, true) then
        return logo
    elseif Logo.name(logo) then
        return base and base .. logo .. ".png" or nil
    end
    return ("https://cfx-nui-%s/html/logos/%s"):format(resource, logo)
end

--@ Where uploaded logos are read, nil when nobody knows. public goes before url in config.logo.lua
---@param own string|nil The address of this resource when the config has none
---@return string|nil base, string|nil here The address of this resource, uploads go there
function Logo.base(config, own)
    local function link(value)
        return type(value) == "string" and value:match("^(https?://[^%s\"'<>]-)/*$") or nil
    end
    local here = link(config.url) or own
    return link(config.public) or here and here .. "/logo", here
end

--@ Until when a gang can not change its logo again
---@return integer|nil till
function Logo.waits(changed, days, now)
    local till = changed and changed + math.floor(days * 86400)
    return till and till > now and till or nil
end

return Logo
