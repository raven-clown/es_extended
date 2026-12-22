local notes = RavenNote.new(Config)
local texts = RavenNotice.new(RavenNote.texts(Config.Templates))

--@ Resources that sent a message that stays, their messages close with them
local stayers = {}

--@ target is a player id, a list of ids or -1 for everyone
local function each(target, event, ...)
    if type(target) == "table" then
        for i = 1, #target do
            each(target[i], event, ...)
        end
        return
    end
    target = math.tointeger(tonumber(target))
    if target and (target == -1 or target > 0) then
        TriggerClientEvent(event, target, ...)
    end
end

--@ A plain text goes out as it is, everything else without its field names
local function pack(options)
    if type(options) ~= "table" then
        return options
    end
    return notes.row.pack(options)
end

exports("push", function(target, options)
    if not notes.read(options) or not RavenHooks.allow("WillSend", target, options) then
        return false
    end
    local owner = type(options) == "table" and options.duration == false and GetInvokingResource() or nil
    if owner then
        stayers[owner] = true
    end
    each(target, "raven_notify:show", pack(options), owner)
    RavenHooks.run("OnSent", target, options)
    return true
end)

--@ Changes a message sent before with its own id. Players who no longer see it keep nothing
exports("update", function(target, id, options)
    if type(options) ~= "table" then
        options = { text = options }
    end
    each(target, "raven_notify:update", id, pack(options))
end)

exports("remove", function(target, id)
    each(target, "raven_notify:remove", id)
end)

exports("item", function(target, name, label, count)
    if notes.item(name, label, count) then
        each(target, "raven_notify:item", name, label, count)
    end
end)

exports("template", function(target, name, ...)
    local id = texts.id(name)
    if not id then
        print(("^3[raven_notify] there is no template named %s in config.templates.lua^7"):format(tostring(name)))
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

AddEventHandler("onResourceStop", function(resource)
    if stayers[resource] then
        stayers[resource] = nil
        TriggerClientEvent("raven_notify:stopped", -1, resource)
    end
end)
