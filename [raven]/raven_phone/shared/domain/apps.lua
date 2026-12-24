PhoneApps = {}

--@ Apps of other resources: what they may say about themselves and what a page of rows may hold

local Apps = PhoneApps
local Text = PhoneText or load_module("raven_phone/shared/domain/text.lua")
local Settings = PhoneSettings or load_module("raven_phone/shared/domain/settings.lua")

local function color(value, fallback)
    return type(value) == "string" and value:match("^#%x%x%x%x%x%x$") and value or fallback
end

local function url(value)
    return type(value) == "string" and #value <= 300 and (value:find("^nui://[%w_%-]+/") or value:find("^https://cfx%-nui%-[%w_%-]+/")) and value or nil
end

--@ def = { id, label, about, by, category, icon, picture, color = { top, bottom }, jobs, preinstalled, ui, page, action }
---@param taken table<string, boolean> Ids that are in use
---@return table|nil app, string|nil why
function Apps.read(def, owner, taken, categories)
    if type(def) ~= "table" then
        return nil, "the app has to be a table"
    end
    if not Settings.appId(def.id) then
        return nil, "id has to be 1 to 32 of a-z, 0-9, _ and -"
    end
    if taken[def.id] then
        return nil, ("there is an app with the id %s already"):format(def.id)
    end
    local label = Text.clean(def.label, 24)
    if not label or label == "" then
        return nil, "label has to be a text of at most 24 characters"
    end
    if def.ui ~= nil and (type(def.ui) ~= "string" or not def.ui:find("^[%w_%-][%w_%-/%.]*%.html$") or def.ui:find("..", 1, true)) then
        return nil, "ui has to be the path of an html file in your resource, like html/phone.html"
    end
    if not def.ui and def.page == nil then
        return nil, "an app needs ui, or a page function"
    end
    local jobs
    if type(def.jobs) == "table" then
        jobs = {}
        for name, grade in pairs(def.jobs) do
            if type(name) == "number" then
                jobs[tostring(grade)] = 0
            else
                jobs[tostring(name)] = tonumber(grade) or 0
            end
        end
    end
    local category = categories[#categories]
    for i = 1, #categories do
        if categories[i] == def.category then
            category = def.category
        end
    end
    local pair = type(def.color) == "table" and def.color or { def.color, def.color }
    return {
        id = def.id,
        label = label,
        about = Text.clean(def.about or "", 400, true) or "",
        by = Text.clean(def.by or "", 40) or "",
        category = category,
        --@ One path in a 24 by 24 box, drawn as a line in white
        icon = type(def.icon) == "string" and #def.icon <= 600 and def.icon:match("^[%a%d%s%.,%-]+$") or nil,
        picture = url(def.picture),
        color = { color(pair[1], "#4a5160"), color(pair[2], "#2a2e38") },
        jobs = jobs,
        preinstalled = def.preinstalled == true,
        ui = def.ui,
        owner = owner,
    }
end

--@ Whether a job may have the app
function Apps.jobOk(jobs, name, grade)
    if type(jobs) ~= "table" or next(jobs) == nil then
        return true
    end
    local least = jobs[name]
    return least ~= nil and (grade or 0) >= least
end

local TONES <const> = { good = 1, bad = 2, warn = 3, quiet = 4 }

local function plain(value)
    local kind = type(value)
    return kind == "number" and value == value or kind == "boolean" or kind == "string" and #value <= 200
end

--@ A page a resource answers with, as the phone draws it. Everything that is not known is left out
--@ page = { title, text, rows = { { title, text, value, tone, picture, icon, action, page, data, ask, confirm }, ... }, say, tone }
---@return table|nil
function Apps.page(raw, most)
    if type(raw) ~= "table" then
        return nil
    end
    local out = {
        title = Text.clean(raw.title or "", 60), text = Text.clean(raw.text or "", 600, true),
        say = raw.say and Text.clean(tostring(raw.say), 120) or nil, tone = TONES[raw.tone], back = raw.back == true or nil, rows = {},
    }
    for i = 1, math.min(#(type(raw.rows) == "table" and raw.rows or {}), most) do
        local row = raw.rows[i]
        if type(row) == "table" then
            out.rows[#out.rows + 1] = {
                title = Text.clean(tostring(row.title or ""), 80) or "",
                text = row.text and Text.clean(tostring(row.text), 200) or nil,
                value = row.value ~= nil and Text.clean(tostring(row.value), 40) or nil,
                tone = TONES[row.tone],
                picture = url(row.picture),
                head = row.head == true or nil,
                action = type(row.action) == "string" and row.action:sub(1, 40) or nil,
                page = type(row.page) == "string" and row.page:sub(1, 40) or nil,
                data = plain(row.data) and row.data or nil,
                --@ Asks for a text or a number before the action runs
                ask = type(row.ask) == "table" and {
                    label = Text.clean(tostring(row.ask.label or ""), 60) or "", number = row.ask.number == true or nil,
                    most = math.min(math.max(math.floor(tonumber(row.ask.most) or 60), 1), 200),
                } or nil,
                confirm = row.confirm and Text.clean(tostring(row.confirm), 120) or nil,
            }
        end
    end
    return out
end

return Apps
