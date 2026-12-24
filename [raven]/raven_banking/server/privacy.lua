BankPrivacy = {}

--@ Who may ask a player for money and who may send them envelopes. The bank keeps the choice, a phone asks for it before it shows either

local Privacy, Desk, People, Wire = BankPrivacy, BankDesk, BankPeople, BankWire
local book <const> = BankAccounts.book

local WHAT <const> = { ask = true, envelope = true }
local PLACE <const> = {}
for i, name in ipairs(Wire.WHO) do
    PLACE[name] = i
end

--@ Without the resource that asks for money there is nothing to choose
local function rule()
    local own = book.features.privacy
    return own and (not own.needs or GetResourceState(own.needs) == "started") and own or nil
end

function Privacy.on()
    return rule() ~= nil
end

---@param what string "ask" or "envelope"
---@return string who
local function choice(own, person, what)
    return Wire.WHO[person[what]] or own[what]
end

--@ What the window shows for the main account of whoever looks at it
---@return string|nil ask, string|nil envelope
function Privacy.shown(session, member, account)
    local own = Desk.rulesOf(session).features.privacy and account.kind == "main" and account.owner == member.person.identifier and rule()
    if own then
        return choice(own, member.person, "ask"), choice(own, member.person, "envelope")
    end
    return nil
end

local function save(member, ask, envelope)
    local person = member.person
    ask, envelope = ask or person.ask, envelope or person.envelope
    if ask ~= person.ask or envelope ~= person.envelope then
        Config.DatabasePrivacy(person.uid, ask, envelope)
        person.ask, person.envelope = ask, envelope
    end
end

--@ From the settings of the main account
---@param ask integer|nil A place in Wire.WHO
---@param envelope integer|nil
---@return boolean ok, string|nil why
function Privacy.choose(playerId, session, member, account, ask, envelope)
    if not Privacy.shown(session, member, account) then
        return false, "not_here"
    end
    for _, value in pairs({ ask = ask, envelope = envelope }) do
        if math.type(value) ~= "integer" or not Wire.WHO[value] then
            Desk.odd(playerId, "privacy", value)
            return false, "refused"
        end
    end
    save(member, ask, envelope)
    return true
end

--@ Whether somebody wants to hear from a player
---@param from table person
---@param to table person
---@return boolean ok, string|nil why
function Privacy.accepts(from, to, what)
    local own = rule()
    if not own or from.uid == to.uid then
        return true
    end
    local who = choice(own, to, what)
    if who == "all" or who == "known" and Config.DatabaseKnown(to, from) then
        return true
    end
    return false, "not_wanted"
end

--@ What a player chose: { ask, envelope }, both "all", "known" or "none". false, "not_here" while the feature is off
BankRemote.export("getPrivacy", function(_, playerId)
    local member, own = Desk.join(tonumber(playerId)), rule()
    if not member or not own then
        return false, member and "not_here" or "not_ready"
    end
    return { ask = choice(own, member.person, "ask"), envelope = choice(own, member.person, "envelope") }
end)

---@param choices table { ask, envelope }, what is left out stays
BankRemote.export("setPrivacy", function(_, playerId, choices)
    local member, own = Desk.join(tonumber(playerId)), rule()
    if not member or not own then
        return false, member and "not_here" or "not_ready"
    end
    choices = type(choices) == "table" and choices or {}
    for name in pairs(WHAT) do
        if choices[name] ~= nil and not PLACE[choices[name]] then
            return false, "refused"
        end
    end
    save(member, PLACE[choices.ask], PLACE[choices.envelope])
    Desk.refresh(member.person.identifier)
    return true
end)

--@ Whether somebody wants to hear from a player, asked before a request or an envelope is shown to them
---@param to string|integer The identifier of whoever would get it, here or not, or their player id
---@param what string "ask" for money, or "envelope"
---@return boolean ok, string|nil why
BankRemote.export("accepts", function(_, playerId, to, what)
    local member = Desk.join(tonumber(playerId))
    if not member then
        return false, "not_ready"
    end
    if not WHAT[what] then
        return false, "refused"
    end
    local other = math.type(to) == "integer" and Desk.member(to)
    local person = other and other.person or type(to) == "string" and People.find(to)
    if not person then
        return false, "bad_player"
    end
    return Privacy.accepts(member.person, person, what)
end)

return Privacy
