RewardClaim = {}

--@ A reward on its way. What goes into the bag is saved in the row of the player, a vehicle in the garage, points in another script, and
--@ the claim in a table of ours. No single command writes all of them, so a claim is written down first and says how far it is

local Claim = RewardClaim

--@ BEGUN is written down, DONE is with the player
Claim.BEGUN, Claim.DONE = 1, 3

local BAG <const> = { item = true, weapon = true, account = true }

--@ Everything for the bag is one part, because it is saved together. Anything else is a part of its own
---@param things table[]
---@return table[] parts { { bag = things } or { thing = thing, at = place in things }, ... }
function Claim.parts(things)
    local out, bag = {}, {}
    for i, thing in ipairs(things) do
        if BAG[thing.kind] then
            bag[#bag + 1] = thing
        else
            out[#out + 1] = { thing = thing, at = i }
        end
    end
    if #bag > 0 then
        table.insert(out, 1, { bag = bag })
    end
    return out
end

--@ step is two for each part that is there. An odd one says that a part was begun and nobody wrote down how it ended
---@return integer part the one that is next, boolean unsure
function Claim.next(step)
    return step // 2 + 1, step % 2 == 1
end

function Claim.began(part)
    return part * 2 - 1
end

function Claim.ended(part)
    return part * 2
end

--@ What a row of the table says, whatever somebody did to it
---@return table[]|nil
function Claim.things(raw)
    if type(raw) ~= "table" or #raw == 0 then
        return nil
    end
    local out = {}
    for i, thing in ipairs(raw) do
        local count = type(thing) == "table" and math.tointeger(tonumber(thing.count))
        if not count or count < 1 or type(thing.name) ~= "string" or type(thing.kind) ~= "string" then
            return nil
        end
        out[i] = {
            kind = thing.kind, name = thing.name, count = count, ammo = math.tointeger(tonumber(thing.ammo)), days = math.tointeger(tonumber(thing.days)), type = thing.type, garage = thing.garage,
            plate = thing.plate,
        }
    end
    return out
end

return Claim
