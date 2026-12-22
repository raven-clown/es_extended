RavenNote = {}

--@ What a script asks for becomes a message the screen can show: every field checked, the missing ones filled in

local POSITIONS <const> = {
    "top-left", "top-center", "top-right", "middle-left", "middle-right", "bottom-left", "bottom-center", "bottom-right",
}

local OTHER_NAMES <const> = {
    ["top"] = "top-center", ["top-middle"] = "top-center",
    ["bottom"] = "bottom-center", ["bottom-middle"] = "bottom-center",
    ["left"] = "middle-left", ["center-left"] = "middle-left",
    ["right"] = "middle-right", ["center-right"] = "middle-right",
}

local MAX_ITEMS <const> = 10
local FIELDS <const> = { "text", "title", "kind", "icon", "duration", "position", "id", "items", "item", "image", "sound" }

local known <const> = {}
for i = 1, #POSITIONS do
    known[POSITIONS[i]] = POSITIONS[i]
end
for name, position in pairs(OTHER_NAMES) do
    known[name] = position
end

local function number(value)
    value = tonumber(value)
    if value and value == value and value > -math.huge and value < math.huge then
        return value
    end
    return nil
end

--@ Counts letters, not bytes, so a Thai text is never cut in the middle of one
local function cut(value, letters)
    if type(value) == "number" or value == true then
        value = tostring(value)
    end
    if type(value) ~= "string" or value == "" then
        return nil, 0
    end
    local count = 0
    for i = 1, #value do
        if value:byte(i) & 0xC0 ~= 0x80 then
            count = count + 1
            if count > letters then
                return value:sub(1, i - 1), letters
            end
        end
    end
    return value, count
end

local function sorted(map)
    local names = {}
    for name in pairs(map or {}) do
        names[#names + 1] = name
    end
    table.sort(names, function(a, b)
        for i = 1, math.min(#a, #b) do
            local x, y = a:byte(i), b:byte(i)
            if x ~= y then
                return x < y
            end
        end
        return #a < #b
    end)
    return names
end

--@ A name, a file, an entry like the ones in Config.SoundList, or false for none. nil leaves it to the config
local function sound(value)
    if value == false or type(value) == "string" and value ~= "" or type(value) == "table" then
        return value
    end
    return nil
end

RavenNote.number, RavenNote.cut, RavenNote.sorted, RavenNote.sound = number, cut, sorted, sound

---@param config table
---@return table
function RavenNote.new(config)
    local kinds, durations, items = config.Kinds or {}, config.Duration or {}, config.Items or {}
    local letters = config.MaxLetters or {}
    local maxText, maxTitle = letters.text or 400, letters.title or 80
    local defaultPosition = known[config.Position] or "top-right"

    local self = {}

    function self.position(name, fallback)
        return known[name] or fallback or defaultPosition
    end

    function self.kind(name)
        if kinds[name] then
            return name
        end
        local other = config.KindNames and config.KindNames[name]
        return kinds[other] and other or config.DefaultKind or "info"
    end

    --@ false means the message stays until it is removed
    function self.duration(asked, count, fallback)
        if asked == false then
            return false
        end
        local value = number(asked)
        if not value or value <= 0 then
            value = number(fallback) or (durations.default or 5000) + (durations.perLetter or 0) * count
        end
        return math.floor(math.min(durations.max or 60000, math.max(durations.min or 0, value)))
    end

    function self.item(name, label, count)
        count = math.floor(number(count) or 1)
        label = cut(label, maxTitle) or cut(name, maxTitle)
        if not label or count == 0 then
            return nil
        end
        return { name = type(name) == "string" and name or nil, label = label, count = count }
    end

    local function readItems(list)
        if type(list) ~= "table" then
            return nil
        end
        local out = {}
        for i = 1, math.min(#list, MAX_ITEMS) do
            local entry = list[i]
            local item = type(entry) == "table" and self.item(entry.name, entry.label, entry.count)
            if item then
                out[#out + 1] = item
            end
        end
        return out[1] and out or nil
    end

    ---@param options string | table A text, or { text, title, kind, icon, duration, position, id, items, item, image, sound }
    ---@return table? note nil when there is nothing to show
    function self.read(options)
        if type(options) ~= "table" then
            options = { text = options }
        end
        if type(options.item) == "table" then
            return self.itemNote(options.item.name, options.item.label, options.item.count, options)
        end
        local kind = self.kind(options.kind)
        local look = kinds[kind] or {}
        local text, count = cut(options.text, maxText)
        local title = cut(options.title, maxTitle)
        local list = readItems(options.items)
        local image = cut(options.image, 300)
        if not text and not title and not list and not image then
            return nil
        end
        return {
            id = cut(options.id, 64),
            text = text,
            title = title or look.title,
            kind = kind,
            icon = type(options.icon) == "string" and options.icon ~= "" and options.icon or look.icon,
            duration = self.duration(options.duration, count, look.duration),
            position = self.position(options.position),
            items = list,
            image = image,
            sound = sound(options.sound),
        }
    end

    --@ count above 0 is an item the player got, below 0 one they lost
    function self.itemNote(name, label, count, options)
        local item = self.item(name, label, count)
        if not item then
            return nil
        end
        options = options or {}
        return {
            id = cut(options.id, 64),
            kind = item.count > 0 and "success" or "error",
            duration = self.duration(options.duration, 0, items.duration),
            position = self.position(options.position, known[items.position] or "bottom-right"),
            item = item,
            sound = sound(options.sound),
        }
    end

    --@ The changes on top of a message that is showing. A field that is not in options stays as it is
    function self.merge(note, options)
        if type(options) ~= "table" then
            options = { text = options }
        end
        local out = {}
        for key, value in pairs(note) do
            out[key] = value
        end
        if options.kind ~= nil then
            --@ What came from the old kind goes with it
            local look = kinds[note.kind] or {}
            out.icon = nil
            if out.title == look.title then
                out.title = nil
            end
            if look.duration and out.duration == self.duration(look.duration, 0) then
                out.duration = nil
            end
        end
        if options.item ~= nil then
            out.item = options.item
        elseif options.text or options.title or options.items or options.image then
            out.item = nil
        end
        for i = 1, #FIELDS do
            local key = FIELDS[i]
            if options[key] ~= nil then
                out[key] = options[key]
            end
        end
        out.id = note.id
        return self.read(out)
    end

    --@ How a message travels from the server: without field names, and the kind, position and sound as numbers
    self.row = RavenRow.new(FIELDS, { kind = sorted(kinds), position = POSITIONS, sound = sorted(config.SoundList) })

    return self
end

--@ The texts of Config.Templates by name, for RavenNotice
function RavenNote.texts(templates)
    local out = {}
    for name, template in pairs(templates or {}) do
        out[name] = type(template) == "table" and template.text or nil
    end
    return out
end

return RavenNote
