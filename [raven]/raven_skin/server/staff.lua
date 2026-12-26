SkinStaff = {}

--@ What staff can do: locking pieces while they look at them, and copying the outfit of a player

local Staff, Parts, Locks, Who, Stock, Closet, Wardrobe, Wire = SkinStaff, SkinParts, SkinLocks, SkinWho, SkinStock, SkinCloset, SkinWardrobe, SkinWire
local locks <const> = Stock.locks

local LABEL_MOST <const>, FOUND_MOST <const>, UNDO_MOST <const> = 60, 30, 10

--@ desk.lua fills this in: tells every open panel that a lock changed
Staff.changed = function() end

---@return boolean may
function Staff.can(playerId, right, target)
    return Stock.book.features.staff ~= false and Config.FrameworkCan(playerId, right, target) == true
end

---@return boolean[] rights in the order of Wire.RIGHTS
function Staff.rights(playerId)
    local out = {}
    for i, right in ipairs(Wire.RIGHTS) do
        out[i] = Staff.can(playerId, right)
    end
    return out
end

local function nameOf(playerId)
    return playerId and playerId > 0 and GetPlayerName(playerId) or "console"
end

local function whoText(who)
    local out = {}
    for i, entry in ipairs(who) do
        out[i] = entry.kind == "nobody" and "nobody" or ("%s %s %d"):format(entry.kind, tostring(entry.label or entry.name), entry.level or 0)
    end
    return table.concat(out, ", ")
end

local function copy(lock)
    return { id = lock.id, sex = lock.sex, part = lock.part, piece = lock.piece, colour = lock.colour, who = Who.pack(lock.who) }
end

--@ Texts of the picks, so the list still reads well when a job is gone
local function labelled(who, labels)
    for i, entry in ipairs(who) do
        local label = type(labels) == "table" and labels[i]
        if type(label) == "string" and #label > 0 and #label <= LABEL_MOST then
            entry.label = label:gsub("%c", "")
        end
    end
    return who
end

--@ Locks a piece, or gives a locked one another rule. Also for scripts
---@param by integer|nil Who did it, nil for a script
---@param sex integer 0 or 1
---@param colour integer Locks.WHOLE for all of them
---@param who table of SkinWho
---@return boolean done, string|integer why_or_id
function Staff.lock(by, sex, partName, piece, colour, who)
    local part = Parts.byName[partName]
    if not Stock.book.features.locks then
        return false, "not_here"
    elseif not part or not part.piece or sex ~= 0 and sex ~= 1 or math.type(piece) ~= "integer" or piece < 0 or piece > 65535 or math.type(colour) ~= "integer"
        or colour < Locks.WHOLE or colour > 255 or colour ~= Locks.WHOLE and not part.colour or type(who) ~= "table" or #who == 0 then
        return false, "bad_lock"
    end
    local row = { sex = sex, part = part.name, piece = piece, colour = colour, who = who, by = nameOf(by):sub(1, 100), at = os.time() }
    local allowed, why = RavenHooks.allow("WillLock", by or 0, copy(row))
    if not allowed then
        return false, why or "refused"
    end
    row.id = Config.DatabaseLockPut({ sex = sex, part = row.part, piece = piece, colour = colour, who = Who.pack(who), by = row.by, at = row.at })
    locks:set(row)
    Staff.changed(row, true)
    local told = copy(row)
    Config.FrameworkLog("Locked", ("%s locked %s %d"):format(row.by, row.part, piece), by, {
        { name = "Body", value = sex == 1 and "female" or "male" },
        { name = "Colour", value = colour == Locks.WHOLE and "all" or tostring(colour) },
        { name = "Who may wear it", value = whoText(who) },
    }, { part = row.part, piece = piece, colour = colour, sex = sex, lock = row.id })
    TriggerEvent("raven_skin:locked", by or 0, told)
    RavenHooks.run("Locked", by or 0, told)
    return true, row.id
end

---@return boolean done, string|nil why
function Staff.unlock(by, id)
    local row = locks.rows[id]
    if not row then
        return false, "no_lock"
    end
    local allowed, why = RavenHooks.allow("WillUnlock", by or 0, copy(row))
    if not allowed then
        return false, why or "refused"
    end
    Config.DatabaseLockDrop(id)
    locks:drop(id)
    Staff.changed(row, false)
    Config.FrameworkLog("Unlocked", ("%s unlocked %s %d"):format(nameOf(by), row.part, row.piece), by, {
        { name = "Body", value = row.sex == 1 and "female" or "male" },
        { name = "Colour", value = row.colour == Locks.WHOLE and "all" or tostring(row.colour) },
    }, { part = row.part, piece = row.piece, colour = row.colour, sex = row.sex, lock = id })
    TriggerEvent("raven_skin:unlocked", by or 0, copy(row))
    RavenHooks.run("Unlocked", by or 0, copy(row))
    return true
end

--@ Every lock of the staff menu with who made it
function Staff.list()
    local out = {}
    for i, row in ipairs(locks:all()) do
        out[i] = Wire.packLock(row, true)
    end
    return out
end

--@ What the buttons of the menu do. session is theirs, see desk.lua

local does = {}
Staff.does = does

function does.lock(playerId, _, sex, part, piece, colour, raw, labels)
    if not Staff.can(playerId, "lock") then
        return false, "no_right"
    end
    local who = Who.read(raw)
    part = math.type(part) == "integer" and Parts.list[part]
    if not who or not part then
        return false, "bad_lock"
    end
    local done, id = Staff.lock(playerId, sex, part.name, piece, colour, labelled(who, labels))
    if not done then
        return false, id
    end
    return true
end

function does.unlock(playerId, _, id)
    if not Staff.can(playerId, "unlock") then
        return false, "no_right"
    end
    return Staff.unlock(playerId, id)
end

--@ Looks for players by their id or a part of their name
function does.players(playerId, _, text)
    if not Staff.can(playerId, "copy") then
        return false, "no_right"
    elseif type(text) ~= "string" then
        return false, "refused"
    end
    local needle, id, out = text:lower(), tonumber(text), {}
    for _, other in ipairs(GetPlayers()) do
        other = tonumber(other)
        local name = GetPlayerName(other) or ""
        if needle == "" or other == id or name:lower():find(needle, 1, true) then
            out[#out + 1] = Wire.person.pack({ id = other, name = name })
            if #out >= FOUND_MOST then
                break
            end
        end
    end
    return true, out
end

---@return boolean done, string|table why_or_outfit
function does.copy(playerId, session, target)
    local player = math.type(target) == "integer" and Config.FrameworkPlayer(target)
    if not player then
        return false, "gone"
    elseif not Staff.can(playerId, "copy", target) then
        return false, "no_right"
    end
    local skin = Config.FrameworkSkin(target)
    if not skin then
        return false, "gone"
    end
    session.copied = { from = target, name = GetPlayerName(target) or tostring(target), sex = Parts.sex(skin), clothes = Parts.clothes(skin) }
    Config.FrameworkLog("Outfit copied", ("%s copied the outfit of %s"):format(nameOf(playerId), session.copied.name), playerId, nil, { target = player.identifier })
    return true, { target, session.copied.name, session.copied.sex, Parts.pack(session.copied.clothes) }
end

--@ Puts clothes on somebody for good and remembers what they had
local function dress(session, target, clothes, sex)
    local player = Config.FrameworkPlayer(target)
    if not player then
        return false, "gone"
    end
    return Closet.turn(player.identifier, function()
        player = Config.FrameworkPlayer(target)
        local skin = player and Config.FrameworkSkin(target)
        if not skin then
            return false, "gone"
        elseif Parts.sex(skin) ~= sex then
            return false, "wrong_sex"
        end
        local before = Parts.clothes(skin)
        local done, why = Closet.wear(player, clothes)
        if done and session then
            session.undo = session.undo or {}
            table.insert(session.undo, { identifier = player.identifier, clothes = before, sex = sex })
            if #session.undo > UNDO_MOST then
                table.remove(session.undo, 1)
            end
        end
        return done, why
    end)
end
Staff.dress = dress

function does.put(playerId, session)
    if not Staff.can(playerId, "put") then
        return false, "no_right"
    elseif not session.copied then
        return false, "no_copy"
    end
    local done, why = dress(session, playerId, session.copied.clothes, session.copied.sex)
    if done then
        Config.FrameworkLog("Outfit put on", ("%s put on the outfit of %s"):format(nameOf(playerId), session.copied.name), playerId)
    end
    return done, why
end

function does.give(playerId, session, target)
    if math.type(target) ~= "integer" then
        return false, "gone"
    elseif not Staff.can(playerId, "give", target) then
        return false, "no_right"
    elseif not session.copied then
        return false, "no_copy"
    end
    local done, why = dress(session, target, session.copied.clothes, session.copied.sex)
    if done then
        Config.FrameworkLog("Outfit given", ("%s gave %s the outfit of %s"):format(nameOf(playerId), nameOf(target), session.copied.name), playerId, nil,
            { target = Config.FrameworkIdentifier(target) })
        if target ~= playerId then
            Config.FrameworkNotify(target, "staff_gave", "info")
        end
    end
    return done, why
end

local function forget(session, entry)
    for i = #session.undo, 1, -1 do
        if session.undo[i] == entry then
            table.remove(session.undo, i)
        end
    end
end

--@ Takes back the last outfit that was put on or given. Whoever left or has another body now is said once and does not hold up the rest
function does.undo(playerId, session)
    local last = session.undo and session.undo[#session.undo]
    if not last then
        return false, "no_undo"
    end
    local player = Config.FrameworkPlayerOf(last.identifier)
    if not player then
        forget(session, last)
        return false, "gone"
    elseif not Staff.can(playerId, player.source == playerId and "put" or "give", player.source) then
        return false, "no_right"
    end
    local done, why = dress(nil, player.source, last.clothes, last.sex)
    if done or why == "gone" or why == "wrong_sex" then
        forget(session, last)
    end
    if done then
        Config.FrameworkLog("Outfit taken back", ("%s gave %s their clothes back"):format(nameOf(playerId), nameOf(player.source)), playerId, nil, { target = last.identifier })
    end
    return done, why
end

function does.store(playerId, session, raw)
    if not Staff.can(playerId, "store") then
        return false, "no_right"
    elseif not Stock.book.features.wardrobe then
        return false, "not_here"
    elseif not session.copied then
        return false, "no_copy"
    end
    local name = Wardrobe.name(raw)
    if not name then
        return false, "bad_name"
    end
    local clothes = {}
    for key, value in pairs(session.copied.clothes) do
        clothes[key] = value
    end
    local done, why = Wardrobe.keep(playerId, name, session.copied.sex, clothes)
    if not done then
        return false, why
    end
    Config.FrameworkLog("Outfit stored", ("%s kept the outfit of %s"):format(nameOf(playerId), session.copied.name), playerId)
    return true
end

--@ The client has the clothes already and writes the text itself
function does.text(playerId, session)
    if not Staff.can(playerId, "text") then
        return false, "no_right"
    elseif not session.copied then
        return false, "no_copy"
    end
    Config.FrameworkLog("Outfit as text", ("%s copied the outfit of %s as a text"):format(nameOf(playerId), session.copied.name), playerId)
    return true
end

return Staff
