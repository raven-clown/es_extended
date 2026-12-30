PoliceMe = {}

--@ What the own player may do. Only for showing it, the server decides

local Me = PoliceMe

Me.book = PoliceBook.new(Config)

local job, rights = nil, {}
local listeners = {}

---@param run fun()
function Me.onChange(run)
    listeners[#listeners + 1] = run
end

---@param now table|nil { name, grade, onDuty }
function Me.set(now)
    job, rights = now, PoliceBook.rights(Me.book, now) or {}
    for _, run in ipairs(listeners) do
        run()
    end
end

---@return string|nil
function Me.job()
    return job and job.name
end

---@param right string of PoliceRights.NAMES
---@return boolean
function Me.may(right)
    return rights[right] == true
end

--@ The same as if they were on duty, for what somebody sets up before it
---@param right string of PoliceRights.NAMES
---@return boolean
function Me.would(right)
    local on = job and PoliceBook.rights(Me.book, { name = job.name, grade = job.grade, onDuty = true })
    return on and on[right] == true or false
end

---@param key string of config.locale.lua
function Me.tell(key, kind)
    Config.Hooks.Notify(Config.Locale[key], kind or "error", key)
end

return Me
