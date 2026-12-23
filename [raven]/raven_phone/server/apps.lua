PhoneServerApps = {}

--@ Apps of other resources. What an app looks like goes to the phones, its functions stay here

local ServerApps, Apps = PhoneServerApps, PhoneApps

--@ { [id] = { app, page, action } }
local added = {}
local order = {}

local function taken()
    local out = {}
    for _, app in ipairs(Config.Apps) do
        out[app.id] = true
    end
    for id in pairs(added) do
        out[id] = true
    end
    return out
end

--@ What the phones get: no functions and no name of the resource where it does not matter
local function shown(app)
    return {
        id = app.id, label = app.label, about = app.about, by = app.by, category = app.category, icon = app.icon, picture = app.picture,
        color = app.color, jobs = app.jobs, preinstalled = app.preinstalled or nil,
        ui = app.ui and ("https://cfx-nui-%s/%s"):format(app.owner, app.ui) or nil,
    }
end

---@return boolean added, string|nil why
function ServerApps.add(def, owner)
    if not Config.Store.enable then
        return false, "the app store is off in config.apps.lua"
    end
    --@ The same resource may add its app again after a change. The old one stays when the new one is refused
    local ids, id = taken(), type(def) == "table" and def.id
    local again = id and added[id] and added[id].app.owner == owner
    if again then
        ids[id] = nil
    elseif #order >= Config.Store.most then
        return false, "there are too many apps, see Config.Store.most"
    end
    local app, why = Apps.read(def, owner, ids, Config.Categories)
    if not app then
        Console.warning("apps", "an app of %s was refused: %s", tostring(owner), why)
        return false, why
    end
    if again then
        ServerApps.remove(id, owner, true)
    end
    added[app.id] = { app = app, page = def.page, action = def.action }
    order[#order + 1] = app.id
    TriggerClientEvent("raven_phone:apps", -1, { shown(app) })
    return true
end

function ServerApps.remove(id, owner, quiet)
    local entry = added[id]
    if not entry or owner and entry.app.owner ~= owner then
        return false
    end
    added[id] = nil
    for i = #order, 1, -1 do
        if order[i] == id then
            table.remove(order, i)
        end
    end
    if not quiet then
        TriggerClientEvent("raven_phone:apps", -1, nil, id)
    end
    return true
end

function ServerApps.list()
    local out = {}
    for i, id in ipairs(order) do
        out[i] = shown(added[id].app)
    end
    return out
end

function ServerApps.has(id)
    return added[id] ~= nil
end

AddEventHandler("onResourceStop", function(name)
    for i = #order, 1, -1 do
        local id = order[i]
        if added[id].app.owner == name then
            ServerApps.remove(id, name)
        end
    end
end)

--@ Waits for the function of the other resource, but not for ever
local function ask(run, ...)
    local answer = promise.new()
    local open = true
    local args = table.pack(...)
    CreateThread(function()
        local ok, value = pcall(run, table.unpack(args, 1, args.n))
        if open then
            open = false
            answer:resolve({ ok = ok, value = value })
        end
    end)
    SetTimeout(Config.Store.timeout, function()
        if open then
            open = false
            answer:resolve({ late = true })
        end
    end)
    return Citizen.Await(answer)
end

local function plain(value, most)
    local kind = type(value)
    if kind == "string" then
        return #value <= most and value or nil
    end
    return (kind == "boolean" or kind == "number" and value == value and math.abs(value) < 1e15) and value or nil
end

--@ what is "page" or "action". The app has checked nothing about the player but the job, the rest is up to the resource
---@return table|nil page, string|nil why
function ServerApps.run(playerId, id, what, name, data, input)
    local entry = type(id) == "string" and added[id]
    local run = entry and (what == "page" and entry.page or what == "action" and entry.action)
    if not run or name ~= nil and (type(name) ~= "string" or #name > 40) then
        return nil, "app_gone"
    end
    if not Apps.jobOk(entry.app.jobs, Config.FrameworkJob(playerId)) then
        return nil, "app_job"
    end
    local got
    if what == "page" then
        got = ask(run, playerId, name, plain(data, 200))
    else
        got = ask(run, playerId, name, plain(data, 200), plain(input, 800))
    end
    if got.late then
        Console.warning("apps", "%s of %s took more than %d ms", what, id, Config.Store.timeout)
        return nil, "app_slow"
    end
    if not got.ok then
        Console.error("apps", "%s of %s failed: %s", what, id, tostring(got.value))
        return nil, "app_failed"
    end
    return Apps.page(got.value, Config.Store.rows) or { rows = {}, empty = true }
end

return ServerApps
