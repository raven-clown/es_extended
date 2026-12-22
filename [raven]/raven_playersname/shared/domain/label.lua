NameLabel = {}

--@ Turns what is known about a player into what is drawn: lines of text with their colors, and two bars

local BARS <const> = { health = true, armor = true }

local function percent(value)
    value = tonumber(value)
    if not value or value ~= value then
        return nil
    end
    return math.floor(math.max(0, math.min(100, value)) + 0.5)
end

--@ The entry with the highest from that value reaches. The list may be in any order
local function reached(list, value)
    local best
    for i = 1, #(list or {}) do
        local from = tonumber(list[i].from) or 0
        if value >= from and (not best or from > best.from) then
            best = { from = from, color = list[i].color }
        end
    end
    return best and best.color
end

---@return integer r, integer g, integer b
function NameLabel.rgb(hex)
    local value = type(hex) == "string" and tonumber(hex:match("^#(%x%x%x%x%x%x)$") or "", 16)
    if not value then
        return 255, 255, 255
    end
    return value >> 16, value >> 8 & 255, value & 255
end

--@ The fonts of the game have the letters up to the end of extended Latin
local function known(text)
    if not utf8.len(text) then
        return false
    end
    for _, letter in utf8.codes(text) do
        if letter > 0x17F then
            return false
        end
    end
    return true
end

--@ Can the fonts of the game write this label
---@return boolean
function NameLabel.latin(label, separator)
    for i = 1, #label.lines do
        local line = label.lines[i]
        if #line > 1 and separator and not known(separator) then
            return false
        end
        for j = 1, #line do
            if not known(line[j].text) then
                return false
            end
        end
    end
    return true
end

--@ A line in pieces of one color for the text of the game. The number and what stands between two parts take the color
--@ of the name, so most lines are a single piece
---@return table { { text, color } }
function NameLabel.pieces(line, separator)
    local main = line[1].color
    for i = 1, #line do
        if line[i].part == "name" then
            main = line[i].color
        end
    end
    local out = {}
    local function add(text, shade)
        local last = out[#out]
        if last and last.color == shade then
            last.text = last.text .. text
        else
            out[#out + 1] = { text = text, color = shade }
        end
    end
    for i = 1, #line do
        if i > 1 then
            add((" %s "):format(separator), main)
        end
        --@ ~ and < start codes of the game for color, size and pictures
        add((line[i].text:gsub("[~<>]", "")), line[i].part == "id" and main or line[i].color)
    end
    return out
end

function NameLabel.new(config)
    local self = {}
    local look = config.Look or {}

    --@ A name of Config.Colors or a color itself
    local function color(name, fallback)
        local value = (config.Colors or {})[name] or name
        if type(value) == "string" and value:match("^#%x%x%x%x%x%x$") then
            return value:lower()
        end
        return fallback and color(fallback) or "#eceef3"
    end
    self.color = color

    local function text(part, about)
        local value = about[part]
        if part == "tag" then
            local tag = (config.Tags or {})[value]
            if tag then
                return tag.text, color(tag.color, "text")
            end
            return value, color(about.tagColor or "accent")
        elseif part == "job" then
            local label = (config.Jobs or {})[value]
            return label or value, color("muted")
        elseif part == "ping" then
            value = tonumber(value)
            return value and (config.Locale.ping):format(value // 1 | 0), value and color(reached(config.PingColors, value), "muted")
        elseif part == "name" then
            return value, color(about.talking and config.TalkingColor or about.color or config.NameColor, "text")
        end
        return value and tostring(value), color("muted")
    end

    --@ about = { id, name, job, ping, health, armor, talking, tag, color }. shows(part) is false for a part to leave out
    ---@return table? label { lines = { { { part, text, color } } }, health, healthColor, armor, talking }
    function self.build(about, shows)
        local talking = about.talking and shows("talking") or false
        local from = setmetatable({ talking = talking }, { __index = about })
        local out = { lines = {}, talking = talking or nil }
        for i = 1, math.min(2, #config.Lines) do
            local line = {}
            for _, part in ipairs(config.Lines[i]) do
                if not BARS[part] and shows(part) then
                    local value, shade = text(part, from)
                    if type(value) == "string" and value ~= "" then
                        line[#line + 1] = { part = part, text = value, color = shade }
                    end
                end
            end
            if #line > 0 then
                out.lines[#out.lines + 1] = line
            end
        end

        local health = shows("health") and percent(about.health)
        local below = config.Parts.health and tonumber(config.Parts.health.below)
        if health and not (below and health >= below) then
            out.health, out.healthColor = health, color(reached(config.HealthColors, health), "success")
        end
        local armor = shows("armor") and percent(about.armor)
        if armor and not (armor == 0 and config.Parts.armor.hideEmpty) then
            out.armor = armor
        end
        if #out.lines == 0 and not out.health and not out.armor then
            return nil
        end
        return out
    end

    --@ Different for every label that looks different
    ---@return string
    function self.key(label)
        local out = { label.health or "", label.healthColor or "", label.armor or "", label.talking and "t" or "" }
        for i = 1, #label.lines do
            for j = 1, #label.lines[i] do
                local entry = label.lines[i][j]
                out[#out + 1] = ("%d%s%s"):format(#entry.text, entry.text, entry.color)
            end
            out[#out + 1] = "\n"
        end
        return table.concat(out, "\0")
    end

    --@ Size and strength of a label this far away. most is the distance where it ends
    ---@return number scale, number alpha 0.0 to 1.0
    function self.far(distance, most)
        local part = math.max(0.0, math.min(1.0, distance / math.max(0.1, most)))
        local near, far = tonumber(look.scale) or 1.0, tonumber(look.scaleFar) or 1.0
        local fade = math.max(0.0, math.min(1.0, tonumber(look.fade) or 0.0))
        local alpha = fade > 0 and math.min(1.0, (1.0 - part) / fade) or 1.0
        return near * (1.0 + (far - 1.0) * part), alpha
    end

    return self
end

return NameLabel
