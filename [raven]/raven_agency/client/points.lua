AgencyPoints = {}

--@ The places where the own agency comes on duty. Whoever is in none has no points, so nothing runs for them

local Points, Keys = AgencyPoints, AgencyKeys
local L <const> = Config.Locale

local book <const> = AgencyBook.new(Config)
local on <const> = book.features.duty and book.features.duty.points or false
local rule <const> = book.settings.duty

--@ { name, label, duty } of the framework, and the points that are up for it
local job, up = nil, {}
local shown = nil

RavenPoints.showText = function(text, point)
    Config.Hooks.ShowText(text, point)
end
RavenPoints.hideText = function(point)
    Config.Hooks.HideText(point)
end

--@ Jobs without a line in the duty config of the framework are always on duty, the server says which have one
local function hasDuty(name)
    local list = GlobalState.raven_agency
    return type(list) == "table" and list[name] == true
end

local function text(agency)
    return (job.duty and L.duty_stop or L.duty_start):format(Keys.label("duty"), agency.label or job.label)
end

local function build()
    local agency = job and hasDuty(job.name) and book.settings.agencies[job.name] or nil
    local name = agency and agency.name or nil
    if shown ~= name then
        shown = name
        RavenPoints.clear()
        up = {}
        for i, point in ipairs(agency and agency.points or {}) do
            up[i] = RavenPoints.add({ key = "duty", index = i, coords = vector3(point.x, point.y, point.z), radius = point.radius, marker = rule.marker, text = text(agency) })
        end
        return
    end
    for _, point in ipairs(up) do
        local new = text(agency)
        if point.text ~= new then
            RavenPoints.retext(point, new)
        end
    end
end

---@param now table|nil the job as Config.FrameworkJob gives it, nil without a character
function Points.job(now)
    job = now
    if on then
        build()
    end
end

if on then
    Keys.add("duty", L.key_duty, rule.key, function()
        local point = RavenPoints.active()
        if point and job and not AgencyInvite.open() then
            TriggerServerEvent("raven_agency:duty", not job.duty)
        end
    end)
    AddStateBagChangeHandler("raven_agency", "global", function()
        SetTimeout(0, build)
    end)
end

return Points
