local Embed = {}
LogEmbed = Embed

local MAX_TOTAL <const> = 6000
local MAX_FIELDS <const> = 25

local function len(s)
    return utf8.len(s) or #s
end

local function clip(s, n)
    s = tostring(s or "")
    local count = utf8.len(s)
    if not count then
        if #s <= n then
            return s
        end
        return s:sub(1, n - 3) .. "..."
    end
    if count <= n then
        return s
    end
    return s:sub(1, utf8.offset(s, n - 2) - 1) .. "..."
end

local function code(s)
    s = tostring(s):gsub("`", "'")
    return "`" .. s .. "`"
end

---Player-chosen text shown as plain text in a field: one line, no links, no formatting.
local function plain(s)
    s = tostring(s):gsub("[\r\n]+", " ")
    return (s:gsub("([\\%*_~`|>#%[%]%(%)<:])", "\\%1"))
end

Embed.plain = plain

local function strip(id, prefix)
    if type(id) ~= "string" then
        return nil
    end
    return id:match("^" .. prefix .. ":(.+)$") or id
end

function Embed.who(p)
    if not p then
        return nil
    end
    local name = p.char or p.name or p.license or p.identifier or "?"
    if p.src then
        return ("%s [%s]"):format(name, p.src)
    end
    return name
end

function Embed.block(p, L)
    local lines = {}
    local function add(label, value)
        if value and value ~= "" then
            lines[#lines + 1] = ("**%s:** %s"):format(label, value)
        end
    end
    local who = Embed.who(p)
    add(L.character, who and plain(who))
    if p.steam or p.name then
        local steam = p.steam and code(p.steam) or ""
        add(L.steam, p.name and (plain(p.name) .. (steam ~= "" and " " .. steam or "")) or steam)
    end
    local discord = strip(p.discord, "discord")
    if discord then
        add(L.discord, ("<@%s> %s"):format(discord, code(discord)))
    end
    if p.license then
        add(L.license, code(p.license))
    end
    if p.identifier and p.identifier ~= p.license then
        add(L.identifier, code(p.identifier))
    end
    if p.fivem then
        add(L.fivem, code(p.fivem))
    end
    local c = p.coords
    if c and c.x then
        add(L.coords, code(("vector4(%.2f, %.2f, %.2f, %.2f)"):format(c.x, c.y, c.z, c.w or 0.0)))
    end
    if p.bucket then
        add(L.dimension, code(p.bucket))
    end
    if #lines == 0 then
        return "-"
    end
    return clip(table.concat(lines, "\n"), 1024)
end

local function size(e)
    local n = len(e.title or "") + len(e.description or "") + len(e.footer and e.footer.text or "") + len(e.author and e.author.name or "")
    if e.fields then
        for i = 1, #e.fields do
            n = n + len(e.fields[i].name) + len(e.fields[i].value)
        end
    end
    return n
end

Embed.size = size
Embed.clip = clip

local function color(value, named)
    if named[value] then
        return named[value]
    end
    local hex = type(value) == "string" and value:match("^#?(%x%x%x%x%x%x)$")
    return hex and tonumber(hex, 16) or named.default
end

function Embed.build(entry, opts)
    local L = opts.labels
    local time = entry.time or LogId.time(entry.id)
    local e = {
        title = clip(entry.title or entry.event or "-", 256),
        color = color(entry.color, opts.colors),
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ", time),
        footer = {
            text = clip(("%s | #%s | %s | %s UTC"):format(opts.server, entry.id, entry.event, os.date("!%Y-%m-%d %H:%M:%S", time)), 2048),
        },
    }

    local actor, target = entry.actor, entry.target
    if entry.public then
        actor, target = nil, nil
    end
    local who = Embed.who(actor)
    if who then
        e.author = { name = clip(who, 256) }
    end

    if entry.message and entry.message ~= "" then
        local body = tostring(entry.message):gsub("```", "'''")
        e.description = "```\n" .. clip(body, 4000) .. "\n```"
    end

    local fields = {}
    local beside = actor and target and true or nil
    if actor then
        fields[#fields + 1] = { name = L.player, value = Embed.block(actor, L), inline = beside }
    end
    if target then
        fields[#fields + 1] = { name = L.target, value = Embed.block(target, L), inline = beside }
    end
    if entry.clip and opts.shotUrl then
        fields[#fields + 1] = { name = L.video or "Video", value = opts.shotUrl(entry.clip) }
    end
    local extra = entry.fields
    if extra then
        for i = 1, #extra do
            if #fields >= MAX_FIELDS then
                break
            end
            local f = extra[i]
            local value = f.value
            if value == nil or value == "" then
                value = "-"
            end
            fields[#fields + 1] = { name = clip(f.name or "-", 256), value = clip(value, 1024), inline = f.inline == true }
        end
    end
    if #fields > 0 then
        e.fields = fields
    end

    local picture = entry.shot and opts.shotUrl and opts.shotUrl(entry.shot) or entry.image
    if picture then
        e.image = { url = picture }
    end

    local total = size(e)
    if total > MAX_TOTAL and e.description and len(e.description) > 1000 then
        local keep = math.max(1000, len(e.description) - (total - MAX_TOTAL) - 8)
        e.description = "```\n" .. clip(e.description:sub(5, -5), keep) .. "\n```"
        total = size(e)
    end
    while total > MAX_TOTAL and e.fields and #e.fields > 0 do
        local last = e.fields[#e.fields]
        e.fields[#e.fields] = nil
        total = total - len(last.name) - len(last.value)
    end
    if e.fields and #e.fields == 0 then
        e.fields = nil
    end
    if total > MAX_TOTAL and e.description then
        local keep = math.max(16, len(e.description) - (total - MAX_TOTAL) - 8)
        e.description = "```\n" .. clip(e.description:sub(5, -5), keep) .. "\n```"
        total = size(e)
    end

    return e, total
end

function Embed.take(queue, head, tail, maxEmbeds, maxChars)
    local count, chars = 0, 0
    for i = head, tail do
        local s = queue[i].size or 0
        if count >= maxEmbeds or (count > 0 and chars + s > maxChars) then
            break
        end
        count = count + 1
        chars = chars + s
    end
    return count, chars
end

function Embed.payload(embeds, username, avatar)
    local head = { username = username, embeds = embeds }
    if avatar and avatar ~= "" then
        head.avatar_url = avatar
    end
    return '{"allowed_mentions":{"parse":[]},' .. json.encode(head):sub(2)
end

return Embed
