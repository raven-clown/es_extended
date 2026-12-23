RavenPanels = {}

--@ What a script asks for becomes an announcement, a countdown, a prompt or a progress bar the page can show

local number, cut = RavenNote.number, RavenNote.cut
local ANSWERS <const> = { "sent", "denied", "slow", "empty" }
local MAX_KEYS <const> = 6
local HOLD_MOST <const> = 60000
--@ What makes a prompt more than its text and kind
local DRESS <const> = { "keys", "icon", "position", "coords", "entity", "hold", "fill", "style", "place", "offset", "distance" }

local function whole(value, low, high, fallback)
    value = number(value) or fallback
    return math.floor(math.min(high, math.max(low, value)))
end

--@ Without the spaces around it, in one walk however long the text is
local function trim(text)
    local first = text:find("%S")
    if not first then
        return ""
    end
    local last = #text
    while text:find("^%s", last) do
        last = last - 1
    end
    return text:sub(first, last)
end

---@param config table
---@param notes table what RavenNote.new returned
---@return table
function RavenPanels.new(config, notes)
    local announce, countdown = config.Announce or {}, config.Countdown or {}
    local prompt, progress = config.Prompt or {}, config.Progress or {}
    local letters = config.MaxLetters or {}
    local maxTitle = letters.title or 80
    local senders = announce.senders or {}

    local self = {}

    --@ What the config says about one countdown, on top of what holds for all of them
    local function known(id)
        local own = type(config.Countdowns) == "table" and config.Countdowns[id]
        if type(own) ~= "table" then
            return countdown
        end
        local all = {}
        for key, value in pairs(countdown) do
            all[key] = value
        end
        for key, value in pairs(own) do
            all[key] = value
        end
        if own.kind and not own.icon then
            all.icon = (config.Kinds[own.kind] or {}).icon or countdown.icon
        end
        return all
    end

    local function look(options, base)
        local kind = notes.kind(options.kind or base.kind)
        local icon = options.icon
        if type(icon) ~= "string" or icon == "" then
            icon = not options.kind and base.icon or (config.Kinds[kind] or {}).icon or base.icon
        end
        return kind, icon
    end

    --@ The sound a script asks for, else the one of the config
    local function soundOf(options, base)
        local asked = RavenNote.sound(options.sound)
        if asked == nil then
            return base
        end
        return asked
    end

    --@ The number of a sender by its name or number, nil when there is none
    function self.sender(name)
        if senders[name] then
            return name
        end
        for i = 1, #senders do
            if senders[i].name == name then
                return i
            end
        end
        return nil
    end

    --@ How an announcement travels: text, number of the sender, seconds, name of the player and what a script changed
    function self.packAnnounce(options)
        if type(options) ~= "table" then
            options = { text = options }
        end
        local text = cut(type(options.text) == "string" and trim(options.text) or options.text, announce.maxLetters or 300)
        if not text then
            return nil
        end
        local extra
        for _, key in ipairs({ "title", "kind", "icon", "style", "position", "sound" }) do
            if options[key] ~= nil then
                extra = extra or {}
                extra[key] = options[key]
            end
        end
        local seconds = options.seconds and whole(options.seconds, 1, 600, 10) or nil
        return text, self.sender(options.sender) or 1, seconds, cut(options.by, maxTitle), extra
    end

    function self.announce(text, sender, seconds, by, extra)
        text = cut(text, announce.maxLetters or 300)
        if not text then
            return nil
        end
        extra = type(extra) == "table" and extra or {}
        local from = senders[sender] or senders[1] or {}
        local kind, icon = look(extra, from)
        return {
            text = text,
            title = cut(extra.title, maxTitle) or from.label,
            by = cut(by, maxTitle),
            kind = kind,
            icon = icon,
            style = (extra.style or from.style or announce.style) == "line" and "line" or "card",
            position = notes.position(extra.position, notes.position(announce.position, "top-center")),
            duration = whole(seconds, 1, 600, announce.seconds or 10) * 1000,
            sound = soundOf(extra, soundOf(from, announce.sound)),
        }
    end

    --@ What the form sent, checked again on the server
    function self.form(sender, text, seconds, times)
        sender = math.tointeger(number(sender))
        if type(text) ~= "string" or not senders[sender or 0] then
            return nil
        end
        text = cut(trim(text), announce.maxLetters or 300)
        if not text then
            return nil
        end
        return {
            text = text,
            sender = sender,
            seconds = whole(seconds, 1, 600, announce.seconds or 10),
            times = whole(times, 1, math.max(1, announce.maxTimes or 1), 1),
        }
    end

    --@ The list of Config.Announce.auto without the entries that could never show
    function self.auto()
        local list = {}
        for _, set in ipairs(type(announce.auto) == "table" and announce.auto or {}) do
            local entry = self.form(self.sender(set.sender) or 1, set.text, set.seconds, 1)
            local every = number(set.every)
            local at
            for _, time in ipairs(type(set.at) == "table" and set.at or { set.at }) do
                local hour, minute = tostring(time):match("^(%d%d?):(%d%d)$")
                if hour then
                    at = at or {}
                    at[("%02d:%s"):format(hour, minute)] = true
                end
            end
            every = every and every > 0 and math.max(60, math.floor(every * 60)) or nil
            if entry and (every or at) then
                list[#list + 1] = { entry = entry, every = every, at = at }
            end
        end
        return list
    end

    function self.countdown(options)
        if type(options) ~= "table" then
            options = { seconds = options }
        end
        local seconds = number(options.seconds)
        if not seconds or seconds <= 0 then
            return nil
        end
        local id = cut(options.id, 64)
        local base = known(id)
        local kind, icon = look(options, base)
        return {
            id = id,
            title = cut(options.title or base.title, maxTitle),
            text = cut(options.text or base.text, letters.text or 400),
            --@ of is the whole time, for the bar of a player who joins in the middle
            seconds = math.min(seconds, 86400),
            of = math.max(seconds, number(options.of) or seconds),
            kind = kind,
            icon = icon,
            style = (options.style or base.style) == "ring" and "ring" or "bar",
            position = notes.position(options.position, notes.position(base.position, "top-center")),
            sound = soundOf(options, base.sound),
        }
    end

    --@ The moments of a countdown where something happens: { at = seconds left, sound }, and the sound of every last second
    function self.marks(id, seconds)
        local base, list = known(id), {}
        for _, mark in ipairs(type(base.marks) == "table" and base.marks or {}) do
            local at = number(type(mark) == "table" and mark.at or mark)
            if at and at > 0 and at <= seconds then
                list[#list + 1] = { at = at, sound = type(mark) == "table" and mark.sound or nil }
            end
        end
        return list, base.tick, math.min(base.lastSeconds or 0, math.floor(seconds))
    end

    --@ Whether a prompt has to be read in full to know if it changed
    function self.dressed(options)
        for i = 1, #DRESS do
            if options[DRESS[i]] ~= nil then
                return true
            end
        end
        return false
    end

    local function time(value)
        value = number(value)
        return value and value > 0 and math.floor(math.min(HOLD_MOST, value)) or nil
    end

    --@ A vector3 or { x, y, z } by name
    local function spot(value)
        local kind = type(value)
        if kind ~= "table" and kind ~= "vector3" and kind ~= "vector4" then
            return nil
        end
        local x, y, z = number(value.x), number(value.y), number(value.z)
        return x and y and z and { x = x, y = y, z = z } or nil
    end

    function self.prompt(options)
        if type(options) ~= "table" then
            options = { text = options }
        end
        local keys = {}
        for i = 1, math.min(type(options.keys) == "table" and #options.keys or 0, MAX_KEYS) do
            local entry = options.keys[i]
            local key = type(entry) == "table" and cut(entry.key, 12)
            if key then
                keys[#keys + 1] = { key = key, text = cut(entry.text, maxTitle) }
            end
        end
        local text = cut(options.text, letters.text or 400)
        if not text and not keys[1] then
            return nil
        end
        local icon = options.icon
        local at, entity = spot(options.coords), whole(options.entity, 0, 2147483647, 0)
        entity = entity > 0 and entity or nil
        local world = (at or entity) and (options.place or prompt.place) == "world" or nil
        return {
            hold = time(options.hold),
            fill = not options.hold and time(options.fill) or nil,
            style = (options.style or prompt.style) == "plain" and "plain" or nil,
            world = world,
            at = at,
            entity = world and entity,
            offset = world and (number(options.offset) or number(prompt.offset) or 0.0) or nil,
            distance = world and math.max(1.0, number(options.distance) or number(prompt.distance) or 8.0) or nil,
            text = text,
            keys = keys[1] and keys or nil,
            kind = notes.kind(options.kind or prompt.kind),
            icon = type(icon) == "string" and icon ~= "" and icon or nil,
            position = notes.position(options.position, notes.position(prompt.position, "bottom-center")),
            sound = soundOf(options, prompt.sound),
        }
    end

    function self.progress(options)
        if type(options) ~= "table" then
            return nil
        end
        local duration = number(options.duration)
        if not duration or duration <= 0 then
            return nil
        end
        local kind, icon = look(options, progress)
        local cancel = options.cancel
        if cancel == nil then
            cancel = progress.cancel ~= false
        end
        return {
            label = cut(options.label, maxTitle),
            duration = math.floor(duration),
            cancel = cancel and true or false,
            kind = kind,
            icon = icon,
            style = (options.style or progress.style) == "ring" and "ring" or "bar",
            position = notes.position(options.position, notes.position(progress.position, "bottom-center")),
            sound = soundOf(options, progress.sound),
        }
    end

    --@ The answers of the server travel as a number
    function self.answer(value)
        if type(value) == "number" then
            return ANSWERS[value]
        end
        for i = 1, #ANSWERS do
            if ANSWERS[i] == value then
                return i
            end
        end
        return nil
    end

    self.countdownRow = RavenRow.new({ "id", "seconds", "of", "title", "text", "kind", "icon", "position", "style", "sound" },
        { sound = RavenNote.sorted(config.SoundList) })

    return self
end

return RavenPanels
