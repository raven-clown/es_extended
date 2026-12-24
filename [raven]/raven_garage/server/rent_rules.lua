local Rent = {}
RentRules = Rent

local function u32(n)
    return math.tointeger(n) and (n & 0xFFFFFFFF) or n
end

function Rent.quote(price, cfg)
    local fee = math.max(0, math.floor((cfg.fee or 0) + price * (cfg.feePercent or 0) / 100))
    return { price = price, fee = fee, ownerGets = price }
end

function Rent.untilOf(hours, now)
    return now + hours * 3600
end

local function blacklisted(model, list)
    for _, name in ipairs(list or {}) do
        local hash = type(name) == "string" and joaat(name) or name
        if u32(hash) == u32(model) then
            return true
        end
    end
    return false
end

function Rent.validate(row, owner, garage, hours, price, cfg, now)
    if not cfg.enabled then
        return false, "rent_disabled"
    end
    if not row or row.owner ~= owner then
        return false, "not_owner"
    end
    if row.renter or (row.rentUntil and row.rentUntil > now) then
        return false, "rented_out"
    end
    if row.group then
        return false, "in_group"
    end
    if row.expires then
        return false, "expiring_cannot"
    end
    if not row.stored or row.pound or (garage ~= nil and row.parking ~= garage) then
        return false, "not_here"
    end
    if (row.locks or 0) & 2 ~= 0 then
        return false, "rent_blocked"
    end
    if blacklisted(row.props and row.props.model, cfg.blacklist) then
        return false, "rent_blacklisted"
    end
    if math.type(hours) ~= "integer" or hours < 1 or hours > (cfg.maxHours or 168) then
        return false, "rent_bad_hours"
    end
    if math.type(price) ~= "integer" or price < 1 or price > (cfg.maxPrice or 10000000) then
        return false, "rent_bad_price"
    end
    return true
end

function Rent.canGive(row, identifier, cfg, now)
    if not cfg.enabled then
        return false, "give_disabled"
    end
    if not row then
        return false, "not_owner"
    end
    local renting = row.renter ~= nil and row.rentUntil ~= nil and row.rentUntil > now
    local role
    if row.renter == identifier and renting then
        if cfg.passRental ~= true then
            return false, "renter_cannot"
        end
        role = "renter"
    else
        if row.owner ~= identifier then
            return false, "not_owner"
        end
        if row.renter then
            return false, "rented_out"
        end
        if row.group then
            return false, "in_group"
        end
        if row.expires then
            return false, "expiring_cannot"
        end
        role = "owner"
    end
    if (row.locks or 0) & 1 ~= 0 or blacklisted(row.props and row.props.model, cfg.blacklist) then
        return false, "give_blocked"
    end
    if not row.stored or row.pound then
        return false, "not_stored"
    end
    return true, role
end

function Rent.passTarget(row, identifier)
    return identifier ~= nil and identifier ~= row.owner and identifier ~= row.renter
end

return Rent
