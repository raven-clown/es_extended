PoliceCharges = {}

--@ What a list of charges costs, and what an officer may make of it

local Charges = PoliceCharges

---@param charges table[] settings.charges, by their number
---@param picked any numbers of charges
---@return integer[]|nil numbers in the order of the config, each one once. nil when something in it is no charge
function Charges.pick(charges, picked)
    local seen, out = {}, {}
    for _, value in ipairs(type(picked) == "table" and picked or {}) do
        local index = math.tointeger(tonumber(value))
        if not index or not charges[index] or charges[index].off then
            return nil
        end
        seen[index] = true
    end
    for index in pairs(seen) do
        out[#out + 1] = index
    end
    table.sort(out)
    return #out > 0 and out or nil
end

---@param numbers integer[]
---@return integer fine, integer minutes
function Charges.sum(charges, numbers)
    local fine, minutes = 0, 0
    for _, index in ipairs(numbers) do
        fine, minutes = fine + charges[index].fine, minutes + charges[index].minutes
    end
    return fine, minutes
end

--@ From where to where a number can be set
---@param sum integer
---@param change table { least, most } in percent
---@param cap integer
---@return integer least, integer most
function Charges.range(sum, change, cap)
    return math.min(cap, math.ceil(sum * change.least / 100)), math.min(cap, math.floor(sum * change.most / 100))
end

---@param rule table settings.charge
---@param jail table settings.jail
---@param numbers integer[]
---@param wanted table { fine, minutes } nil is what the config says
---@param may boolean with the right to change it
---@return table|nil sentence { fine, minutes }, string|nil why
function Charges.judge(charges, rule, jail, numbers, wanted, may)
    local fine, minutes = Charges.sum(charges, numbers)
    local out = {}
    for _, entry in ipairs({ { "fine", fine, rule.fine }, { "minutes", minutes, jail.most } }) do
        local name, sum, cap = entry[1], entry[2], entry[3]
        local value, given = math.min(sum, cap), wanted[name]
        if given ~= nil and given ~= value then
            given = math.tointeger(tonumber(given))
            local least, most = Charges.range(sum, rule.change, cap)
            if not given or given < least or given > most then
                return nil, "bad_numbers"
            elseif not may then
                return nil, "no_right"
            end
            value = given
        end
        out[name] = value
    end
    return out
end

--@ The minutes somebody goes to jail for, never fewer than the least
---@return integer
function Charges.term(jail, minutes)
    return minutes > 0 and math.max(jail.least, math.min(jail.most, minutes)) or 0
end

--@ Lines a bill can have at most
local LINES <const> = 20

--@ The fine as lines of one bill. Each charge has its part of what an officer made of the sum, and all of them together are the fine
---@param byCode table<string, integer> settings.chargeOf
---@param codes string[] a charge that is not in the config any more has no part
---@param fine integer more than 0
---@return table[] { label, amount } one at least
function Charges.lines(charges, byCode, codes, fine)
    local out, sum, given = {}, 0, 0
    for _, code in ipairs(codes) do
        local charge = charges[byCode[code]]
        if charge and charge.fine > 0 then
            out[#out + 1] = { label = charge.label, amount = charge.fine }
            sum = sum + charge.fine
        end
    end
    for _, line in ipairs(out) do
        line.amount = math.floor(fine * (line.amount / sum))
        given = given + line.amount
    end
    for i = #out, 1, -1 do
        if i > LINES or out[i].amount < 1 then
            given = given - out[i].amount
            table.remove(out, i)
        end
    end
    out[1] = out[1] or { label = "", amount = 0 }
    out[1].amount = out[1].amount + fine - given
    return out
end

--@ As they travel: the place in the config, or the code of a charge that is not there any more
---@param byCode table<string, integer> settings.chargeOf
---@param codes string[]
---@return any[]
function Charges.wire(byCode, codes)
    local out = {}
    for i, code in ipairs(codes) do
        out[i] = byCode[code] or code
    end
    return out
end

--@ Puts more codes behind the ones that are there, each one once
---@param codes string[]
---@param more string[]
function Charges.add(codes, more)
    local seen = {}
    for _, code in ipairs(codes) do
        seen[code] = true
    end
    for _, code in ipairs(more) do
        if not seen[code] then
            seen[code], codes[#codes + 1] = true, code
        end
    end
    return codes
end

--@ "3,14,15" from the page
---@param text any
---@return integer[]|nil nil when it is something else, or too much
function Charges.numbers(text, most)
    local out = {}
    if type(text) ~= "string" or not text:find("^[%d,]+$") then
        return nil
    end
    for value in text:gmatch("%d+") do
        out[#out + 1] = math.tointeger(tonumber(value))
        if #out > most or #value > 9 then
            return nil
        end
    end
    return #out > 0 and out or nil
end

return Charges
