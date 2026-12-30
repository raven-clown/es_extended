PhoneWorkClient = {}

--@ The work notifications the own character chose, for the page and for the cards of job scripts. The server keeps them

local Mine, Work = PhoneWorkClient, PhoneWork
local rule <const> = Work.rule(Config.Work)
local on <const> = Config.Features.workNotices == true

--@ nil as long as the server did not say it. at: the clock of this computer when it did, now: the one of the server then
local work, now, at = nil, 0, 0

---@param rows table<string, integer> bits of what is off
---@param quiet integer os.time until when everything is off
---@param time integer os.time of the server
function Mine.set(rows, quiet, time)
    if not on then
        return
    end
    work, now, at = Work.clean({ rows = rows, quiet = quiet }), tonumber(time) or 0, GetGameTimer()
    TriggerEvent("raven_phone:work")
end

function Mine.forget()
    work = nil
end

---@return boolean
function Mine.known()
    return work ~= nil or not on
end

---@return integer|nil now, integer|nil chosen without the break. nil when nobody knows
function Mine.bits(key)
    if not work or not Work.isKey(key) then
        return nil
    end
    return Work.bits(work, rule, key, now + (GetGameTimer() - at) // 1000), Work.bits({ rows = work.rows, quiet = 0 }, rule, key, 0)
end

--@ Shown at once. The way back when the server says no comes from it
---@param keys string[]
---@return boolean changed false when one of them is locked or not known
function Mine.change(keys, bits)
    if not work or type(keys) ~= "table" or #keys == 0 then
        return false
    end
    local next_ = Work.clean({ rows = work.rows, quiet = work.quiet })
    for _, key in ipairs(keys) do
        if not Work.set(next_, rule, key, bits) then
            return false
        end
    end
    work = next_
    TriggerEvent("raven_phone:work")
    return true
end

---@param prefix string
---@return boolean chose whether something was saved for a row that starts like this
function Mine.chose(prefix)
    for key in pairs(work and work.rows or {}) do
        if key:sub(1, #prefix) == prefix then
            return true
        end
    end
    return false
end

--@ What the page gets
---@return table|nil
function Mine.page()
    return work and { rows = work.rows, quiet = work.quiet, now = now + (GetGameTimer() - at) // 1000 } or nil
end

return Mine
