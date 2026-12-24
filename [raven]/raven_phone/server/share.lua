PhoneShare = {}

--@ A contact or the number of an account for somebody next to the player: offered to one of them, or as a code others scan.
--@ The page only says what it is, everything on the card is read here

local Share = PhoneShare
local People, Text, Number, Money, Around, Bank, Use = PhonePeople, PhoneText, PhoneNumber, PhoneMoney, PhoneAround, PhoneBank, PhoneUse
local S <const>, F <const> = Config.Share, Config.Features

local asked = PhoneQuota.new(S.offers, 60000)
--@ { [id] = { from = person, to = person, till } }, and { [token] = { person, card, till } } with the token of each person
local offers, lastOffer = {}, 0
local codes, codeOf = {}, {}

local ASK = {}
Share.ASK = ASK

--@ Set by server/main.lua: the name and the settings of somebody who did not open the phone yet
function Share.boot()
end

local function known(person)
    return person.named ~= nil or Share.boot(person) ~= nil
end

local function push(person, ...)
    if People.known(person.source) == person then
        TriggerClientEvent("raven_phone:push", person.source, "share", ...)
    end
end

local function face(person)
    return S.names and person.name or false, S.names and person.picture or false
end

--@ Who hands something out has a name on it, also without a profile
local function signed(person)
    return known(person) and person.name or Text.clean(Config.FrameworkName(person.source) or "", Config.Limits.profileName) or false
end

---@param what string "contact" or "account"
---@param value string A phone number, or the number of an account of this player
---@param amount integer|nil Only with an account: how much is asked for
---@return table|nil card, string|nil why
local function read(person, what, value, amount)
    if what == "contact" then
        local number = Number.clean(value)
        if number and number == person.number then
            return { "contact", number, signed(person), person.picture or false }
        end
        for _, c in ipairs(number and Config.DatabaseContacts(person.uid) or {}) do
            if c.number == number then
                return { "contact", number, c.name, c.face or false }
            end
        end
        return nil, "share_gone"
    end
    if what ~= "account" or not F.shareAccount or not Bank.enabled() then
        return nil, "share_gone"
    end
    if amount and not Money.amount(amount) then
        return nil, "bank_bad_amount"
    end
    local account, format = Bank.owned(person, value)
    if not account then
        return nil, format
    end
    return { "account", tostring(account.number), signed(person), person.picture or false, format or false, amount or false }
end

--@ Who is next to the player and can get something. The game says who is near, here it is checked
function ASK.near(person, text)
    if type(text) ~= "string" then
        return {}
    end
    local list, uids = {}, {}
    for id in pairs(Around.near(person.source, text, S.range, S.most)) do
        local other = People.known(id)
        if other and Use.carries(id) then
            other = People.get(id)
            if other and known(other) and other.near then
                list[#list + 1], uids[#uids + 1] = other, other.uid
            end
        end
    end
    local against, out, at = Config.DatabaseWhoBlocked(person.uid, uids), {}, GetEntityCoords(GetPlayerPed(person.source))
    for _, other in ipairs(list) do
        if not against[other.uid] then
            local name, picture = face(other)
            out[#out + 1] = { other.uid, name, picture, math.floor(#(GetEntityCoords(GetPlayerPed(other.source)) - at) + 0.5) }
        end
    end
    table.sort(out, function(a, b)
        return a[1] < b[1]
    end)
    return out
end

---@param uid integer Who gets it
function ASK.give(person, uid, what, value, amount)
    local other = math.type(uid) == "integer" and People.ofUid(uid)
    if not other or other == person or not known(other) or not other.near or not Use.carries(other.source) or not Around.within(person.source, other.source, S.range) then
        return false, "share_far"
    end
    if asked.full(person.uid, GetGameTimer()) then
        return false, "share_many"
    end
    local card, why = read(person, what, value, amount or nil)
    if not card then
        return false, why
    end
    asked.add(person.uid, GetGameTimer())
    lastOffer = lastOffer + 1
    --@ Somebody who blocked this player never hears of it, and is not told on
    if not Config.DatabaseWhoBlocked(person.uid, { uid })[uid] then
        offers[lastOffer] = { from = person, to = other, till = GetGameTimer() + S.wait * 1000 }
        push(other, "offer", lastOffer, signed(person), person.picture or false, card, S.wait)
    end
    return lastOffer
end

function ASK.reply(person, id, yes)
    local offer = offers[id]
    if not offer or offer.to ~= person then
        return false, "share_late"
    end
    offers[id] = nil
    if GetGameTimer() > offer.till then
        return false, "share_late"
    end
    push(offer.from, "answer", id, yes == true)
    return true
end

--@ The last time each phone wanted to show one
local showing = setmetatable({}, { __mode = "k" })

local function hide(person)
    showing[person] = nil
    local token = codeOf[person]
    if token then
        codes[token], codeOf[person] = nil, nil
    end
end

local LETTERS <const> = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local function draw()
    local out = {}
    for i = 1, 16 do
        local at = math.random(#LETTERS)
        out[i] = LETTERS:sub(at, at)
    end
    return table.concat(out)
end

--@ What a code on the screen stands for. There is one for each phone, the page takes it away again
function ASK.show(person, what, value, amount)
    local turn = {}
    showing[person] = turn
    local card, why = read(person, what, value, amount or nil)
    if not card then
        return false, why
    end
    local token = draw()
    --@ The page was closed while this was read
    if showing[person] ~= turn then
        return token
    end
    hide(person)
    codes[token], codeOf[person] = { person = person, card = card, till = GetGameTimer() + S.minutes * 60000 }, token
    return token
end

function ASK.hide(person)
    hide(person)
    return true
end

local function visible(person, token)
    local code = codes[token]
    local other = code and code.person
    if not code or other == person or GetGameTimer() > code.till or People.known(other.source) ~= other or not other.open then
        return nil
    end
    return Around.within(person.source, other.source, S.scan) and code or nil
end

--@ The codes that are held up next to the player
function ASK.scan(person, text)
    local out = {}
    if type(text) ~= "string" or next(codes) == nil then
        return out
    end
    for id in pairs(Around.near(person.source, text, S.scan, S.most)) do
        local other = People.known(id)
        local token = other and codeOf[other]
        local code = token and visible(person, token)
        if code then
            local name, picture = face(other)
            out[#out + 1] = { token, code.card[1], name, picture }
        end
    end
    return out
end

function ASK.take(person, token)
    local code = type(token) == "string" and visible(person, token)
    if not code then
        return false, "share_far"
    end
    push(code.person, "taken", known(person) and face(person) or false)
    return code.card
end

function Share.gone(person)
    hide(person)
    for id, offer in pairs(offers) do
        if offer.from == person or offer.to == person then
            offers[id] = nil
        end
    end
end

function Share.tidy()
    local now = GetGameTimer()
    asked.tidy(now)
    for id, offer in pairs(offers) do
        if now > offer.till then
            offers[id] = nil
        end
    end
    for _, code in pairs(codes) do
        if now > code.till then
            hide(code.person)
        end
    end
end

--@ What config.features.lua turns off is a request nobody knows
if not F.near then
    ASK.near, ASK.give, ASK.reply = nil, nil, nil
end
if not F.codes then
    ASK.show, ASK.hide, ASK.scan, ASK.take = nil, nil, nil, nil
end

return Share
