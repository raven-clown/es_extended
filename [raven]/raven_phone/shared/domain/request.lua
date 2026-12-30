PhoneRequest = {}

--@ A request of a player to a service: who may see how much of it, and what its messages say. server/requests.lua keeps them

local Request = PhoneRequest
local Chat = PhoneChat or load_module("raven_phone/shared/domain/chat.lua")

Request.WAITING, Request.TAKEN, Request.CLOSED = 1, 2, 3
--@ Letters of a message for the list. Longer ones come when the request is opened
Request.PREVIEW = 90
--@ What happened to a request, as the message in the chat says it. The caller hears of LOUD ones
Request.EVENTS = { called = true, nobody = true, taken = true, back = true, closed = true }
Request.LOUD = { taken = true, closed = true }

--@ One room for a character and a service, however often they write
function Request.pair(name, uid)
    return ("!%s:%d"):format(name, uid)
end

---@return string body of a Chat.EVENT
function Request.event(what, name)
    return name and ("desk%s %s"):format(what, name) or "desk" .. what
end

local function word(value)
    return type(value) == "string" and #value <= 24 and value:match("^[%l%d][%l%d_%-]*$") ~= nil
end

--@ The services the way everything else can use them. problem(text) hears of mistakes in the config
---@param list table Config.Services
---@param problem fun(text: string)|nil
---@return table[] services { name, number, jobs, duty, call, write }
function Request.services(list, problem)
    local out, names, numbers = {}, {}, {}
    problem = problem or function() end
    for i, one in ipairs(type(list) == "table" and list or {}) do
        local where = ("Config.Services %d"):format(i)
        local number = type(one) == "table" and tostring(one.number or "") or ""
        if type(one) ~= "table" or not word(one.name) then
            problem(where .. ": name has to be a word of small letters and numbers")
        elseif not number:match("^%d+$") or #number > 15 then
            problem(("%s (%s): number has to be digits"):format(where, one.name))
        elseif names[one.name] or numbers[number] then
            problem(("%s (%s): the name or the number is there twice"):format(where, one.name))
        elseif type(one.jobs) ~= "table" or next(one.jobs) == nil then
            problem(("%s (%s): jobs has to be like { police = 0 }"):format(where, one.name))
        else
            local jobs = {}
            for job, grade in pairs(one.jobs) do
                if type(job) == "string" and tonumber(grade) then
                    jobs[job] = tonumber(grade)
                else
                    problem(("%s (%s): jobs has to be like { police = 0 }"):format(where, one.name))
                end
            end
            names[one.name], numbers[number] = true, true
            out[#out + 1] = { name = one.name, number = number, jobs = jobs, duty = one.duty == true, call = one.call ~= false, write = one.write ~= false }
        end
    end
    return out
end

--@ A place for somebody who did not take the request
---@param blur number metres
---@return number x, number y
function Request.round(x, y, blur)
    blur = tonumber(blur) or 0
    if blur <= 0 then
        return x, y
    end
    return math.floor(x / blur + 0.5) * blur + 0.0, math.floor(y / blur + 0.5) * blur + 0.0
end

--@ The text of a message for somebody who did not take the request: a place without the way there
function Request.body(kind, body, holds, blur)
    if kind ~= Chat.PLACE or holds then
        return body
    end
    local x, y = body:match("^(%S+) (%S+)$")
    x, y = tonumber(x), tonumber(y)
    if not x or not y then
        return ""
    end
    return ("%.1f %.1f"):format(Request.round(x, y, blur))
end

local function cut(text, most)
    local count = utf8.len(text)
    if not count or count <= most then
        return text, false
    end
    return text:sub(1, utf8.offset(text, most + 1) - 1), true
end

--@ The same for the list
---@return string body, boolean cut
function Request.preview(kind, body, holds, blur)
    if kind == Chat.PICTURE then
        local head, text = body:match("^(%S+ %d+ %d+) ?(.*)$")
        local short, less = cut(text or "", Request.PREVIEW)
        return ("%s %s"):format(head or "", short), less
    end
    return cut(Request.body(kind, body, holds, blur), Request.PREVIEW)
end

return Request
