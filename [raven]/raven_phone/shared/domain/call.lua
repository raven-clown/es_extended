PhoneCall = {}

--@ What a call is made of. Who does what with it and who may is in server/calls.lua

local Call = PhoneCall

--@ Of one person in one call: waits for an answer, it rings, talks, or put the call on hold
Call.DIALING, Call.RINGING, Call.TALKING, Call.HELD = 1, 2, 3, 4
--@ Of a row in the list of calls. SEEN is missed and looked at
Call.OUT, Call.IN, Call.MISSED, Call.SEEN = 1, 2, 3, 4

---@return table call { id, channel, legs = { [uid] = leg } }
function Call.new(id, channel, from)
    return { id = id, channel = channel, from = from, legs = {} }
end

--@ leg = { uid, state, number, hidden, muted, since, other }
function Call.join(call, leg)
    call.legs[leg.uid] = leg
    return leg
end

---@param states? table<integer, boolean>
---@return integer
function Call.count(call, states)
    local count = 0
    for _, leg in pairs(call.legs) do
        if not states or states[leg.state] then
            count = count + 1
        end
    end
    return count
end

Call.INSIDE = { [Call.TALKING] = true, [Call.HELD] = true }
Call.WAITING = { [Call.RINGING] = true }

--@ Nobody is left to talk to
---@return boolean
function Call.over(call)
    local inside, waiting = Call.count(call, Call.INSIDE), Call.count(call, Call.WAITING)
    local dialing = Call.count(call) - inside - waiting
    if dialing > 0 then
        return inside == 0 and waiting == 0
    end
    return inside < 2
end

--@ Seconds a person was in the call
function Call.seconds(leg, now)
    return leg.since and math.max(0, (now - leg.since) // 1000) or 0
end

--@ The row for the list of calls
---@param own boolean The person ended it on their own
function Call.row(call, leg, now, own)
    local state = leg.out and Call.OUT or Call.IN
    if not leg.out and not leg.since then
        state = own and Call.SEEN or Call.MISSED
    end
    return { owner = leg.uid, id = call.id, number = leg.other or "", state = state, seconds = Call.seconds(leg, now) }
end

--@ The service behind a number
function Call.service(services, number)
    for _, service in ipairs(services or {}) do
        if service.number == number then
            return service
        end
    end
end

return Call
