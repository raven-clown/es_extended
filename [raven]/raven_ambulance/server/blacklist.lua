MedicBlacklist = {}

--@ Patients the medics are warned of. All of them are in memory, there are never many

local Blacklist, Medics = MedicBlacklist, MedicMedics

local on <const>, edit <const> = Medics.book.features.blacklist, Medics.book.settings.edit
local RETRY <const> = 5000
--@ Letters of a reason, the field in Blacklist.svelte takes the same
Blacklist.REASON = 60

--@ { [identifier] = { patient, name, reason, by, byName, at } }
local marked = {}
local listeners = {}

---@param run fun()
function Blacklist.on(run)
    listeners[#listeners + 1] = run
end

---@return boolean
function Blacklist.has(identifier)
    return identifier ~= nil and marked[identifier] ~= nil
end

---@return table<string, table>
function Blacklist.all()
    return marked
end

---@param player table see Config.FrameworkPlayer
---@return boolean
function Blacklist.may(player)
    return on ~= false and Medics.is(player.source) and player.grade >= edit
end

local function changed()
    for _, run in ipairs(listeners) do
        run()
    end
end

---@param player table|nil who does it, nil for a script
---@return boolean ok, string|nil why
function Blacklist.add(player, patient, name, reason)
    if not on then
        return false, "not_now"
    elseif player and not Blacklist.may(player) then
        return false, "no_right"
    elseif player and player.identifier == patient then
        return false, "not_self"
    end
    reason = tostring(reason or ""):gsub("%c", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if reason == "" then
        return false, "no_reason"
    end
    local entry = { patient = patient, name = name, reason = MedicBook.cut(reason, Blacklist.REASON), by = player and player.identifier or "", byName = player and player.name() or "", at = os.time() }
    if not utf8.len(reason) or not pcall(Config.DatabaseMark, entry) then
        return false, "not_now"
    end
    marked[patient] = entry
    Config.FrameworkLog("Blacklist", ("%s is on the blacklist: %s"):format(name, entry.reason), player and player.source, nil, { patient = patient })
    changed()
    return true
end

---@return boolean ok, string|nil why
function Blacklist.remove(player, patient)
    local entry = marked[patient]
    if not on or not entry then
        return false, "not_now"
    elseif player and not Blacklist.may(player) then
        return false, "no_right"
    elseif player and player.identifier == patient then
        return false, "not_self"
    end
    if not pcall(Config.DatabaseUnmark, patient) then
        return false, "not_now"
    end
    marked[patient] = nil
    Config.FrameworkLog("Blacklist", ("%s is not on the blacklist any more"):format(entry.name), player and player.source, nil, { patient = patient })
    changed()
    return true
end

function Blacklist.start()
    while on do
        local ok, rows = pcall(Config.DatabaseMarked)
        if ok then
            for _, row in ipairs(rows) do
                marked[row.patient] = marked[row.patient] or row
            end
            changed()
            return
        end
        Console.error("blacklist", "the blacklist could not be read, it is tried again: %s", tostring(rows))
        Wait(RETRY)
    end
end

return Blacklist
