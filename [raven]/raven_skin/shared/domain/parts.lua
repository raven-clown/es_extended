SkinParts = {}

--@ What a character is made of. A part is what a shop sells and what the panel shows as one page

local Parts = SkinParts

--@ How a value is shown: piece is a number of the game, tint a place in a palette, the others are sliders
local PIECE <const>, COLOUR <const>, STYLE <const>, TINT <const> = "piece", "colour", "style", "tint"
local OPACITY <const>, SHAPE <const>, PERCENT <const>, PICK <const> = "opacity", "shape", "percent", "pick"

local LIMITS <const> = {
    [PIECE] = { -1, 65535 }, [COLOUR] = { 0, 255 }, [STYLE] = { -1, 255 }, [TINT] = { 0, 255 }, [OPACITY] = { 0, 10 }, [SHAPE] = { -10, 10 }, [PERCENT] = { 0, 100 }, [PICK] = { 0, 255 },
}

---@type table[] { name, group, focus, rows = { { key, how, palette }, ... }, slot, prop, overlay }. Only add new ones at the end, their places travel
local LIST <const> = {
    { name = "sex", group = "body", focus = "full", rows = { { "sex", PICK } } },
    { name = "parents", group = "body", focus = "head", rows = { { "mom", PICK }, { "dad", PICK }, { "face_md_weight", PERCENT }, { "skin_md_weight", PERCENT } } },

    { name = "eyes", group = "face", focus = "face", rows = { { "eye_color", PICK }, { "eye_squint", SHAPE }, { "eyebrows_5", SHAPE }, { "eyebrows_6", SHAPE } } },
    { name = "nose", group = "face", focus = "face", rows = { { "nose_1", SHAPE }, { "nose_2", SHAPE }, { "nose_3", SHAPE }, { "nose_4", SHAPE }, { "nose_5", SHAPE }, { "nose_6", SHAPE } } },
    { name = "cheeks", group = "face", focus = "face", rows = { { "cheeks_1", SHAPE }, { "cheeks_2", SHAPE }, { "cheeks_3", SHAPE } } },
    { name = "mouth", group = "face", focus = "face", rows = { { "lip_thickness", SHAPE }, { "jaw_1", SHAPE }, { "jaw_2", SHAPE } } },
    { name = "chin", group = "face", focus = "face", rows = { { "chin_1", SHAPE }, { "chin_2", SHAPE }, { "chin_3", SHAPE }, { "chin_4", SHAPE }, { "neck_thickness", SHAPE } } },
    {
        name = "skin", group = "face", focus = "face", rows = {
            { "age_1", STYLE, overlay = 3 }, { "age_2", OPACITY }, { "blemishes_1", STYLE, overlay = 0 }, { "blemishes_2", OPACITY }, { "complexion_1", STYLE, overlay = 6 }, { "complexion_2", OPACITY },
            { "sun_1", STYLE, overlay = 7 }, { "sun_2", OPACITY }, { "moles_1", STYLE, overlay = 9 }, { "moles_2", OPACITY }, { "bodyb_1", STYLE, overlay = 11 }, { "bodyb_2", OPACITY },
            { "bodyb_3", STYLE, overlay = 12 }, { "bodyb_4", OPACITY },
        },
    },

    { name = "hair", group = "hair", focus = "head", slot = 2, rows = { { "hair_1", PIECE }, { "hair_2", COLOUR }, { "hair_color_1", TINT, "hair" }, { "hair_color_2", TINT, "hair" } } },
    { name = "eyebrows", group = "hair", focus = "face", overlay = 2, rows = { { "eyebrows_1", STYLE }, { "eyebrows_2", OPACITY }, { "eyebrows_3", TINT, "hair" }, { "eyebrows_4", TINT, "hair" } } },
    { name = "beard", group = "hair", focus = "face", overlay = 1, rows = { { "beard_1", STYLE }, { "beard_2", OPACITY }, { "beard_3", TINT, "hair" }, { "beard_4", TINT, "hair" } } },
    { name = "chest", group = "hair", focus = "body", overlay = 10, rows = { { "chest_1", STYLE }, { "chest_2", OPACITY }, { "chest_3", TINT, "hair" } } },
    { name = "makeup", group = "face", focus = "face", overlay = 4, rows = { { "makeup_1", STYLE }, { "makeup_2", OPACITY }, { "makeup_3", TINT, "makeup" }, { "makeup_4", TINT, "makeup" } } },
    { name = "blush", group = "face", focus = "face", overlay = 5, rows = { { "blush_1", STYLE }, { "blush_2", OPACITY }, { "blush_3", TINT, "makeup" } } },
    { name = "lipstick", group = "face", focus = "face", overlay = 8, rows = { { "lipstick_1", STYLE }, { "lipstick_2", OPACITY }, { "lipstick_3", TINT, "hair" }, { "lipstick_4", TINT, "hair" } } },

    { name = "torso", group = "clothes", focus = "body", slot = 11, rows = { { "torso_1", PIECE }, { "torso_2", COLOUR } } },
    { name = "tshirt", group = "clothes", focus = "body", slot = 8, rows = { { "tshirt_1", PIECE }, { "tshirt_2", COLOUR } } },
    { name = "arms", group = "clothes", focus = "body", slot = 3, rows = { { "arms", PIECE }, { "arms_2", COLOUR } } },
    { name = "pants", group = "clothes", focus = "legs", slot = 4, rows = { { "pants_1", PIECE }, { "pants_2", COLOUR } } },
    { name = "shoes", group = "clothes", focus = "feet", slot = 6, rows = { { "shoes_1", PIECE }, { "shoes_2", COLOUR } } },
    { name = "chain", group = "clothes", focus = "body", slot = 7, rows = { { "chain_1", PIECE }, { "chain_2", COLOUR } } },
    { name = "bags", group = "clothes", focus = "body", slot = 5, rows = { { "bags_1", PIECE }, { "bags_2", COLOUR } } },
    { name = "vest", group = "clothes", focus = "body", slot = 9, rows = { { "bproof_1", PIECE }, { "bproof_2", COLOUR } } },
    { name = "decals", group = "clothes", focus = "body", slot = 10, rows = { { "decals_1", PIECE }, { "decals_2", COLOUR } } },

    { name = "hat", group = "extras", focus = "head", slot = 0, prop = true, rows = { { "helmet_1", PIECE }, { "helmet_2", COLOUR } } },
    { name = "mask", group = "extras", focus = "head", slot = 1, rows = { { "mask_1", PIECE }, { "mask_2", COLOUR } } },
    { name = "glasses", group = "extras", focus = "face", slot = 1, prop = true, rows = { { "glasses_1", PIECE }, { "glasses_2", COLOUR } } },
    { name = "ears", group = "extras", focus = "face", slot = 2, prop = true, rows = { { "ears_1", PIECE }, { "ears_2", COLOUR } } },
    { name = "watch", group = "extras", focus = "body", slot = 6, prop = true, rows = { { "watches_1", PIECE }, { "watches_2", COLOUR } } },
    { name = "bracelet", group = "extras", focus = "body", slot = 7, prop = true, rows = { { "bracelets_1", PIECE }, { "bracelets_2", COLOUR } } },
}

Parts.GROUPS = { "body", "face", "hair", "clothes", "extras" }

--@ part.piece and part.colour are the keys of its number and its colour. Only parts with a piece can be locked
Parts.list, Parts.byName, Parts.byKey = LIST, {}, {}
--@ Every key with its place, for the wire
Parts.keys, Parts.placeOf = {}, {}

for i, part in ipairs(LIST) do
    part.index = i
    Parts.byName[part.name] = part
    for _, row in ipairs(part.rows) do
        local key, how = row[1], row[2]
        row.key, row.how, row.palette = key, how, row[3]
        row.min, row.max = LIMITS[how][1], LIMITS[how][2]
        if how == PIECE and not part.prop then
            row.min = 0
        elseif key == "sex" then
            row.max = 1
        end
        if how == PIECE or how == STYLE and part.overlay then
            part.piece = key
        elseif how == COLOUR then
            part.colour = key
        end
        Parts.keys[#Parts.keys + 1] = key
        Parts.placeOf[key] = #Parts.keys
        Parts.byKey[key] = { part = part, row = row }
    end
end

--@ What a wardrobe keeps: everything that is put on, nothing of the body
Parts.outfit = {}
for _, part in ipairs(LIST) do
    if part.group == "clothes" or part.group == "extras" then
        Parts.outfit[#Parts.outfit + 1] = part
    end
end

--@ What a key is when a character has nothing there
---@return integer
function Parts.empty(key)
    local entry = Parts.byKey[key]
    if entry and entry.row.how == PERCENT then
        return 50
    end
    return entry and entry.part.prop and entry.part.piece == key and -1 or 0
end

---@return integer
function Parts.value(skin, key)
    local value = skin[key]
    if value == nil then
        return Parts.empty(key)
    end
    return math.tointeger(tonumber(value)) or Parts.empty(key)
end

--@ { place, value, place, value, ... } as { [key] = value }. nil when something in it can not come from the panel
---@param allowed table<string, boolean>|nil keys
---@return table<string, integer>|nil
function Parts.read(raw, allowed)
    if type(raw) ~= "table" or #raw % 2 ~= 0 or #raw > #Parts.keys * 2 then
        return nil
    end
    local out = {}
    for i = 1, #raw, 2 do
        local key, value = Parts.keys[raw[i]], raw[i + 1]
        if not key or math.type(value) ~= "integer" or out[key] ~= nil or allowed and not allowed[key] then
            return nil
        end
        local row = Parts.byKey[key].row
        if value < row.min or value > row.max then
            return nil
        end
        out[key] = value
    end
    return out
end

---@return integer[]
function Parts.pack(skin)
    local out = {}
    for i, key in ipairs(Parts.keys) do
        if skin[key] ~= nil then
            out[#out + 1], out[#out + 2] = i, skin[key]
        end
    end
    return out
end

---@param names string[]
---@return table<string, boolean> keys
function Parts.keysOf(names)
    local out = {}
    for _, name in ipairs(names) do
        for _, row in ipairs(Parts.byName[name].rows) do
            out[row.key] = true
        end
    end
    return out
end

--@ What is different from before, and the parts it belongs to in their order
---@return table<string, integer> changes, table[] parts
function Parts.changes(before, wanted)
    local out, parts = {}, {}
    for _, part in ipairs(LIST) do
        local touched = false
        for _, row in ipairs(part.rows) do
            local value = wanted[row.key]
            if value ~= nil and value ~= Parts.value(before, row.key) then
                out[row.key], touched = value, true
            end
        end
        if touched then
            parts[#parts + 1] = part
        end
    end
    return out, parts
end

--@ The clothes of a skin, every key of them, so wearing them also takes off what they do not have
---@return table<string, integer>
function Parts.clothes(skin)
    local out = {}
    for _, part in ipairs(Parts.outfit) do
        for _, row in ipairs(part.rows) do
            out[row.key] = Parts.value(skin, row.key)
        end
    end
    return out
end

---@return integer 0 or 1
function Parts.sex(skin)
    return tonumber(skin.sex) == 1 and 1 or 0
end

return Parts
