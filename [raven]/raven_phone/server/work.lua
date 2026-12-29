PhoneWorkNotices = {}

--@ The work notifications a character chose. The server knows them because it also decides who a job script asks

local Notices, Work = PhoneWorkNotices, PhoneWork
local rule <const> = Work.rule(Config.Work)
local on <const> = Config.Features.workNotices == true
local plain <const> = Work.clean(nil)

for _, list in ipairs({ "off", "locked" }) do
    for name in pairs(rule[list]) do
        if not Work.isKey(name) then
            Console.warning("config", "config.requests.lua: %s in Config.Work.%s is no row", tostring(name), list)
        end
    end
end

--@ Waits for the database the first time
---@return table work
function Notices.of(person)
    if not on or not person.uid then
        return plain
    end
    while person.workLoading do
        Wait(10)
    end
    if not person.work then
        person.workLoading = true
        local ok, saved = pcall(function()
            return json.decode(Config.DatabaseWork(person.uid) or "")
        end)
        person.work = Work.clean(ok and saved or nil)
        person.workLoading = nil
        --@ A job script that asked before the player was known gets it now
        TriggerClientEvent("raven_phone:push", person.source, "work", person.work.rows, person.work.quiet, os.time())
        TriggerEvent("raven_phone:workChanged", person.source)
    end
    return person.work
end

--@ What is off for a row right now, once Notices.of was asked
---@return integer bits
function Notices.bits(person, key)
    return Work.bits(person.work or plain, rule, key, os.time())
end

--@ The same for another resource, which has to know when a break ends by itself
---@param keys string[]
---@return table<string, table> { [key] = { bits = without the break, quiet = os.time until when everything is off } }
function Notices.public(person, keys)
    local work, out = Notices.of(person), {}
    for _, key in ipairs(type(keys) == "table" and keys or {}) do
        if Work.isKey(key) then
            out[key] = { bits = Work.bits({ rows = work.rows, quiet = 0 }, rule, key, 0), quiet = rule.locked[key] and 0 or work.quiet }
        end
    end
    return out
end

function Notices.show(person)
    local work = Notices.of(person)
    return { work.rows, work.quiet, os.time() }
end

--@ Set by server/requests.lua: whether somebody has one of the jobs, on duty or not
function Notices.may()
    return false
end

local function save(person, change)
    if not Notices.may(person) then
        return false, "desk_not_yours"
    end
    local work = Notices.of(person)
    if change(work) == false then
        return false, "work_locked"
    end
    Config.DatabaseSaveWork(person.uid, json.encode(work))
    TriggerClientEvent("raven_phone:push", person.source, "work", work.rows, work.quiet, os.time())
    TriggerEvent("raven_phone:workChanged", person.source)
    return Notices.show(person)
end

Notices.ASK = {}

function Notices.ASK.work(person)
    return Notices.may(person) and Notices.show(person) or false
end

--@ keys: one or more with a space between them. All of them or none
function Notices.ASK.set(person, keys, bits)
    return save(person, function(work)
        local next_, any = Work.clean(work), false
        for key in (type(keys) == "string" and keys or ""):gmatch("%S+") do
            if not Work.set(next_, rule, key, bits) then
                return false
            end
            any = true
        end
        work.rows = next_.rows
        return any
    end)
end

function Notices.ASK.pause(person, value)
    return save(person, function(work)
        Work.pause(work, rule, value == true, os.time())
    end)
end

function Notices.enabled()
    return on
end

if not on then
    Notices.ASK = {}
end

return Notices
