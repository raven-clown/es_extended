local notes = RavenNote.new(Config)
local texts = RavenNotice.new(RavenNote.texts(Config.Templates))
local each <const> = NotifySend

local templateCount = 0
for _ in pairs(Config.Templates) do
    templateCount = templateCount + 1
end
Console.loaded(templateCount, "templates")

local _, problems = RavenLook.designs(Config.Look)
for i = 1, #problems do
    Console.warning("config", "%s", problems[i])
end

--@ A plain text goes out as it is, everything else without its field names
local function pack(options)
    if type(options) ~= "table" then
        return options
    end
    return notes.row.pack(options)
end

local function push(target, options)
    if not notes.read(options) or not RavenHooks.allow("WillSend", target, options) then
        return false
    end
    --@ A message that stays closes with the resource that sent it
    local owner = type(options) == "table" and options.duration == false and NotifyStays(GetInvokingResource()) or nil
    each(target, "raven_notify:show", pack(options), owner)
    RavenHooks.run("OnSent", target, options)
    return true
end

exports("push", push)

--@ A list of what push takes in one go, false when nothing of it can show. Messages that stay go out on their own
exports("pushMany", function(target, list)
    local rows, sent = {}, false
    for i = 1, #(type(list) == "table" and list or {}) do
        local options = type(list[i]) == "table" and list[i] or { text = list[i] }
        if options.duration == false then
            sent = push(target, options) or sent
        elseif notes.read(options) and RavenHooks.allow("WillSend", target, options) then
            rows[#rows + 1] = notes.row.pack(options)
            RavenHooks.run("OnSent", target, options)
        end
    end
    if rows[1] then
        each(target, "raven_notify:many", rows)
    end
    return sent or rows[1] ~= nil
end)

--@ The arguments of exports.esx_notify:Notify behind the target
exports("Notify", function(target, kind, duration, text, title, position)
    return push(target, { kind = kind, duration = duration, text = text, title = title, position = position })
end)

--@ Changes a message sent before with its own id. Players who no longer see it keep nothing
exports("update", function(target, id, options)
    if type(options) ~= "table" then
        options = { text = options }
    end
    each(target, "raven_notify:update", id, pack(options))
    return true
end)

exports("remove", function(target, id)
    each(target, "raven_notify:remove", id)
    return true
end)

exports("item", function(target, name, label, count, options)
    if not notes.item(name, label, count) then
        return false
    end
    each(target, "raven_notify:item", name, label, count, type(options) == "table" and options or nil)
    return true
end)

exports("template", function(target, name, ...)
    local id = texts.id(name)
    if not id then
        Console.warning("templates", "%s asked for the template %s, which is not in config.templates.lua", GetInvokingResource() or "a script", tostring(name))
        return false
    end
    local options = { template = name, values = { ... } }
    if not RavenHooks.allow("WillSend", target, options) then
        return false
    end
    each(target, "raven_notify:template", id, ...)
    RavenHooks.run("OnSent", target, options)
    return true
end)
