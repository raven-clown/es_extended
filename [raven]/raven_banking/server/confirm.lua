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
---@param other table|nil The account it goes to
function Confirm.needs(session, member, other, amount)
    local rule = ruleOf(session)
    if not rule or session.approved or amount < rule.from then
        return false
    end
    return rule.own or not other or other.owner ~= member.person.identifier
end

---@param move table { action, account, other, amount, ref }
---@param given any true after the button was held, the PIN as text, nil the first time, false for a button that just went down and sends nothing yet
---@param came integer GetGameTimer of when the request came in
---@return boolean ok, string|nil why, any
function Confirm.passes(playerId, session, member, player, move, given, came)
    if not Confirm.needs(session, member, move.other, move.amount) then
        local rule = given == false and ruleOf(session)
        if rule then
            return false, "confirm", { with = "hold", seconds = rule.seconds }
        end
        return true
    end
    --@ It was confirmed when a second person was asked. The answer is only what became of that
    if move.ref and Config.DatabaseApprovalOf(move.ref) then
        return true
    end
    local rule, pin, account = ruleOf(session), Desk.rulesOf(session).features.pin, move.account
    --@ An account without a PIN can only ask for the button
    if rule.with == "pin" and pin and account.coded then
        if type(given) == "string" then
            return Pin.check(playerId, session, member, player, account, given)
        end
        return false, "confirm", { with = "pin", digits = pin.digits }
    end
    local before = asked[playerId]
    local key = table.concat({ member.person.uid, session.channel.index, move.action, account.id, move.other and move.other.id or 0, move.amount }, ":")
    local again = before and before.key == key and came - before.at <= LASTS
    if again and given == true and came - before.at >= rule.seconds * 1000 - SLACK then
        asked[playerId] = nil
        return true
    end
    if not again or given ~= true then
        asked[playerId] = { key = key, at = came }
    end
    return false, "confirm", { with = "hold", seconds = rule.seconds }
end

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    asked[playerId] = nil
end)

return Confirm
