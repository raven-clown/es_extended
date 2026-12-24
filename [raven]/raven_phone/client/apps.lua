PhoneClientApps = {}

--@ Apps other resources add on this computer, and the ones the server knows

local ClientApps, Apps = PhoneClientApps, PhoneApps

--@ { [id] = { app, page, action } } of client scripts, { [id] = app } of the server
local own, theirs = {}, {}
local order = {}

--@ main.lua fills this in
ClientApps.changed = function() end

local function taken()
    local out = {}
    for _, app in ipairs(Config.Apps) do
        out[app.id] = true
    end
    for id in pairs(own) do
        out[id] = true
    end
    for id in pairs(theirs) do
        out[id] = true
    end
    return out
end

local function forget(id)
    for i = #order, 1, -1 do
        if order[i] == id then
            table.remove(order, i)
        end
    end
end

--@ What the page draws, in the order the apps came
function ClientApps.list()
    local out = {}
    for _, id in ipairs(order) do
        local entry = own[id]
        if entry then
            local app = entry.app
            out[#out + 1] = {
                id = id, label = app.label, about = app.about, by = app.by, category = app.category, icon = app.icon, picture = app.picture,
                color = app.color, jobs = app.jobs, preinstalled = app.preinstalled,
                ui = app.ui and ("https://cfx-nui-%s/%s"):format(app.owner, app.ui) or nil,
            }
        elseif theirs[id] then
            out[#out + 1] = theirs[id]
        end
    end
    return out
end

function ClientApps.fromServer(list, gone)
    for _, app in ipairs(list or {}) do
        if not own[app.id] then
            if not theirs[app.id] then
                order[#order + 1] = app.id
            end
            theirs[app.id] = app
        end
    end
    if gone and theirs[gone] then
        theirs[gone] = nil
        forget(gone)
    end
    ClientApps.changed(gone)
end

function ClientApps.isOwn(id)
    return own[id] ~= nil
end

function ClientApps.has(id)
    return own[id] ~= nil or theirs[id] ~= nil
end

---@return table|nil page, string|nil why
function ClientApps.run(id, what, name, data, input)
    local entry = own[id]
    local run = entry and entry[what]
    if not run then
        return nil, "app_gone"
    end
    local ok, page
    if what == "page" then
        ok, page = pcall(run, name, data)
    else
        ok, page = pcall(run, name, data, input)
    end
    if not ok then
        print(("^1[raven_phone] %s of %s failed: %s^7"):format(what, id, tostring(page)))
        return nil, "app_failed"
    end
    return Apps.page(page, Config.Store.rows) or { rows = {}, empty = true }
end

local function add(def, owner)
    if not Config.Store.enable or #order >= Config.Store.most then
        return false, "no more apps"
    end
    if type(def) == "table" and own[def.id] and own[def.id].app.owner == owner then
        own[def.id] = nil
        forget(def.id)
    end
    local app, why = Apps.read(def, owner, taken(), Config.Categories)
    if not app then
        print(("^3[raven_phone] an app of %s was refused: %s^7"):format(tostring(owner), why))
        return false, why
    end
    own[app.id] = { app = app, page = def.page, action = def.action }
    order[#order + 1] = app.id
    ClientApps.changed()
    return true
end

local function remove(id, owner)
    if not own[id] or own[id].app.owner ~= owner then
        return false
    end
    own[id] = nil
    forget(id)
    ClientApps.changed(id)
    return true
end

exports("addApp", function(def)
    return add(def, GetInvokingResource() or GetCurrentResourceName())
end)

exports("removeApp", function(id)
    return remove(id, GetInvokingResource() or GetCurrentResourceName())
end)

AddEventHandler("onClientResourceStop", function(name)
    for i = #order, 1, -1 do
        local id = order[i]
        if own[id] and own[id].app.owner == name then
            remove(id, name)
        end
    end
end)

return ClientApps
