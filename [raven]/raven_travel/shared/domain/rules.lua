TravelRules = {}

--@ Whether somebody can go to a destination. Everything about the player comes from the server

local Rules, Things = TravelRules, RavenThings

--@ Why not, in the order it is looked at. The place in the list is what is sent, only add new ones at the end
Rules.WHY = { "not_your_job", "off_duty", "not_your_gang", "level", "no_item", "closed", "wait", "no_money", "get_out", "not_driver", "gone" }
Rules.CODES = {}
for i, name in ipairs(Rules.WHY) do
    Rules.CODES[name] = i
end

--@ These have to do with who somebody is. hidden = true hides the card for them
local OWN <const> = { not_your_job = true, off_duty = true, not_your_gang = true, level = true, no_item = true }

local function gangOk(place, gangs)
    if not place.gangs and not place.types then
        return true
    end
    for _, gang in ipairs(gangs()) do
        if place.gangs and (place.gangs[gang.id] or gang.tag ~= nil and place.gangs[gang.tag]) or place.types and place.types[gang.type] then
            return true
        end
    end
    return false
end

--@ Who may go there at all
---@param who table { job, grade, duty, gangs(), level(name), item(name) }
---@param rider boolean|nil They only sit in the vehicle, the driver has the item
---@return string|nil why
function Rules.admits(place, who, rider)
    if not Things.jobOk(place.jobs, who.job, who.grade) then
        return "not_your_job"
    elseif place.duty and not who.duty then
        return "off_duty"
    elseif not gangOk(place, who.gangs) then
        return "not_your_gang"
    end
    for _, need in ipairs(place.level or {}) do
        if (who.level(need.name) or 0) < need.level then
            return "level"
        end
    end
    if place.item and not rider and who.item(place.item.name) < place.item.count then
        return "no_item"
    end
    return nil
end

--@ Which account pays. Nothing to pay is false
---@param money fun(account: string): integer|nil
---@return string|false|nil account nil when none has enough
function Rules.payer(place, accounts, money)
    if place.price <= 0 then
        return false
    end
    for _, account in ipairs(place.account and { place.account } or accounts) do
        if (money(account) or 0) >= place.price then
            return account
        end
    end
    return nil
end

---@param who table { job, grade, duty, gangs(), level(name), item(name), money(account), car, driver, again = seconds until they can go there again }
---@param accounts string[] of Config.Pay
---@param now integer seconds since 1970
---@return string|nil why, integer|nil seconds until that is over
function Rules.refuses(place, who, accounts, now)
    local why = Rules.admits(place, who)
    if why then
        return why
    end
    local open, seconds = Things.open(place.open, now)
    if not open then
        return "closed", seconds
    elseif who.again > 0 then
        return "wait", who.again
    elseif Rules.payer(place, accounts, who.money) == nil then
        return "no_money"
    elseif who.car and not place.vehicle then
        return "get_out"
    elseif who.car and place.vehicle == "with" and not who.driver then
        return "not_driver"
    end
    return nil
end

local function apart(a, b)
    return ((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) ^ 0.5
end
Rules.apart = apart

--@ Whether somebody has landed. Whoever began close by has to come much nearer than they were
---@param from table where they were
---@param at table where they are
---@param to table where they should be
---@param meters number of Config.Arrive
---@return boolean
function Rules.arrived(from, at, to, meters)
    return apart(at, to) <= math.min(meters, math.max(3.0, apart(from, to) / 2))
end

--@ One number for each destination: 0 when they can go, the reason with the seconds until it is over, -1 when they do not see it
local STEP <const> = 100

---@return integer
function Rules.pack(place, why, seconds)
    if not why then
        return 0
    elseif place.hidden and OWN[why] then
        return -1
    end
    return Rules.CODES[why] + math.max(0, math.min(seconds or 0, 9999999)) * STEP
end

---@return string|nil why, integer seconds, boolean hidden
function Rules.unpack(code)
    if code == -1 then
        return nil, 0, true
    end
    return Rules.WHY[code % STEP], code // STEP, false
end

return Rules
