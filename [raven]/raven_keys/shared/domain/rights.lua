local Rights = {}
KeyRights = Rights

function Rights.plate(p)
    if type(p) ~= "string" then
        return nil
    end
    p = p:match("^%s*(.-)%s*$"):upper()
    if p == "" or #p > 12 then
        return nil
    end
    return p
end

function Rights.sameModel(expected, actual)
    local a, b = math.tointeger(expected), math.tointeger(actual)
    if not a or not b then
        return false
    end
    return (a & 0xFFFFFFFF) == (b & 0xFFFFFFFF)
end

function Rights.role(key, now)
    if type(key) ~= "table" then
        return nil, "not_owner"
    end
    if key.expires and key.expires <= now then
        return nil, "expired"
    end
    local renting = key.renter ~= nil and key.rentUntil ~= nil and key.rentUntil > now
    if key.role == "owner" then
        if renting then
            return nil, "rented_out"
        end
        return "owner"
    end
    --@ A vehicle of a group, and this is who took it out last
    if key.role == "holder" then
        return "holder"
    end
    if key.role == "renter" then
        if renting then
            return "renter"
        end
        return nil, "rent_over"
    end
    return nil, "not_owner"
end

function Rights.grant(store, identifier, plate, until_)
    local mine = store[identifier]
    if not mine then
        mine = {}
        store[identifier] = mine
    end
    mine[plate] = until_ or true
end

function Rights.revoke(store, identifier, plate)
    local mine = store[identifier]
    if not mine then
        return
    end
    if plate then
        mine[plate] = nil
    end
    if not plate or next(mine) == nil then
        store[identifier] = nil
    end
end

function Rights.granted(store, identifier, plate, now)
    local mine = store[identifier]
    local until_ = mine and mine[plate]
    if not until_ then
        return false
    end
    if until_ ~= true and until_ <= now then
        Rights.revoke(store, identifier, plate)
        return false
    end
    return true
end

function Rights.sweep(store, now)
    for identifier, mine in pairs(store) do
        for plate, until_ in pairs(mine) do
            if until_ ~= true and until_ <= now then
                mine[plate] = nil
            end
        end
        if next(mine) == nil then
            store[identifier] = nil
        end
    end
end

function Rights.candidates(list, max)
    if type(list) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, math.min(#list, max) do
        local id = math.tointeger(list[i])
        if not id or id <= 0 then
            return nil
        end
        if not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    if #out == 0 then
        return nil
    end
    return out
end

function Rights.limited(store, key, now, ms)
    local last = store[key]
    if last and now - last < ms then
        return true
    end
    store[key] = now
    return false
end

return Rights
