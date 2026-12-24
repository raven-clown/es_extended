BankConfirm = {}

--@ A large transfer is asked for twice: the first time nothing moves and the player is told what to do, the second time comes with the
--@ PIN, or after the button was held long enough. It only counts for the same accounts and the same amount

local Confirm, Desk, Pin = BankConfirm, BankDesk, BankPin

--@ What the way of a request can take off the time a button was held
local SLACK <const> = 300
local LASTS <const> = 120000

--@ What a player was asked to confirm: { [playerId] = { key, at } }
local asked = {}

--@ A phone that pays at a sign is only asked when the phone itself can ask
local function ruleOf(session)
    return session.sure ~= false and Desk.rulesOf(session).features.confirm
end

--@ Whether a transfer has to be confirmed at all
---@param move table { account, other = the account it goes to, amount }
function Confirm.needs(session, member, move)
    local rule, me, other = ruleOf(session), member.person.identifier, move.other
    if not rule or session.approved or move.amount < rule.from then
        return false
    end
    return rule.own or not other or other.owner ~= me or move.account.owner ~= me
end

---@param move table { action, account, other, amount }
---@param given any true after the button was held, the PIN as text, nil the first time, false for a button that just went down and sends nothing yet
---@param came integer GetGameTimer of when the request came in
---@return boolean ok, string|nil why, any
function Confirm.passes(playerId, session, member, player, move, given, came)
    local rule = ruleOf(session)
    if not Confirm.needs(session, member, move) then
        if given == false then
            return false, "confirm", { with = "hold", seconds = rule and rule.seconds or 0 }
        end
        return true
    end
    local pin, account = Desk.rulesOf(session).features.pin, move.account
    --@ An account without a PIN can only ask for the button
    if rule.with == "pin" and pin and account.coded then
        if type(given) == "string" then
            return Pin.check(playerId, session, member, player, account, given)
        end
        return false, "confirm", { with = "pin", digits = pin.digits }
    end
    local last = asked[playerId]
    local key = table.concat({ member.person.uid, session.channel.index, move.action, account.id, move.other and move.other.id or 0, move.amount }, ":")
    local again = last and last.key == key and came - last.at <= LASTS
    if again and given == true and came - last.at >= rule.seconds * 1000 - SLACK then
        asked[playerId] = nil
        return true
    end
    if not again or given ~= true then
        asked[playerId] = { key = key, at = came }
    end
    return false, "confirm", { with = "hold", seconds = rule.seconds }
end

--@ A button that was held when the window closed counts for nothing
function Confirm.forget(playerId)
    asked[playerId] = nil
end

AddEventHandler(Config.EventRoute.playerDropped, Confirm.forget)

return Confirm
