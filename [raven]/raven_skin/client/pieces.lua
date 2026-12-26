SkinPieces = {}

--@ What the game has: how many pieces and colours there are, what they are called, and how a lock reads

local Pieces, Parts, Who = SkinPieces, SkinParts, SkinWho
local L <const> = Config.Locale

local PARENTS <const>, EYES <const> = 45, 31

--@ The last number a key can have on this ped
---@param skin table<string, integer>
---@return integer
local function last(ped, part, row, skin)
    local how = row.how
    if how == "piece" then
        return (part.prop and GetNumberOfPedPropDrawableVariations(ped, part.slot) or GetNumberOfPedDrawableVariations(ped, part.slot)) - 1
    elseif how == "colour" then
        local piece = Parts.value(skin, part.piece)
        if piece < 0 then
            return 0
        end
        return math.max(0, (part.prop and GetNumberOfPedPropTextureVariations(ped, part.slot, piece) or GetNumberOfPedTextureVariations(ped, part.slot, piece)) - 1)
    elseif how == "style" then
        return GetPedHeadOverlayNum(row.overlay or part.overlay) - 1
    elseif how == "tint" then
        return (row.palette == "makeup" and GetNumMakeupColors() or GetNumHairColors()) - 1
    elseif row.key == "sex" then
        return 1
    elseif row.key == "eye_color" then
        return EYES
    elseif how == "pick" then
        return PARENTS
    end
    return row.max
end

---@param names string[]
---@return table<string, integer>
function Pieces.limits(names, skin)
    local ped, out = PlayerPedId(), {}
    for _, name in ipairs(names) do
        local part = Parts.byName[name]
        for _, row in ipairs(part.rows) do
            out[row.key] = math.min(row.max, last(ped, part, row, skin))
        end
    end
    return out
end

local function palette(count, read)
    local out = {}
    for i = 0, count - 1 do
        local r, g, b = read(i)
        out[i + 1] = { r, g, b }
    end
    return out
end

local palettes = nil

---@return table { hair, makeup } of { r, g, b }
function Pieces.palettes()
    palettes = palettes or { hair = palette(GetNumHairColors(), GetPedHairRgbColor), makeup = palette(GetNumMakeupColors(), GetPedMakeupRgbColor) }
    return palettes
end

--@ Names of config.pieces.lua as { { part, number, name }, ... }
function Pieces.names(sex)
    local out = {}
    local all = type(Config.Pieces) == "table" and Config.Pieces[sex == 1 and "female" or "male"]
    for part, list in pairs(type(all) == "table" and all or {}) do
        for number, name in pairs(type(list) == "table" and Parts.byName[part] and list or {}) do
            if math.type(number) == "integer" and type(name) == "string" then
                out[#out + 1] = { part, number, name }
            end
        end
    end
    return out
end

local function entryText(entry)
    local U = L.ui
    if entry.kind == "nobody" then
        return U.nobody
    end
    local label = entry.label or Who.pretty(entry.name)
    if entry.grades then
        return U.job_grades:format(label, table.concat(entry.grades, ", "))
    elseif entry.kind == "job" then
        return entry.level > 0 and U.job_from:format(label, entry.level) or label
    elseif entry.kind == "gang" then
        return U.gang:format(label)
    elseif entry.kind == "rank" then
        return entry.level > 1 and U.level_from:format(label, entry.level) or label
    end
    label = Config.FrameworkItemLabel(entry.name)
    return entry.level > 1 and U.item_count:format(label, entry.level) or label
end

--@ "Police from grade 2, VIP"
function Pieces.who(who)
    local out = {}
    for i, entry in ipairs(who) do
        out[i] = entryText(entry)
    end
    local text = table.concat(out, ", ")
    return who.all and #who > 1 and L.ui.all_of:format(text) or text
end

return Pieces
