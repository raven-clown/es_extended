--@ For other scripts. Exports that change something answer true, or false and a key of config.locale.lua that says why not

local Book, Rules, Wire, People, Claims, Desk = RewardBook, RewardRules, RewardWire, RewardPeople, RewardClaims, RewardDesk
local book <const> = People.book

local KINDS <const> = { today = Book.TODAY, calendar = Book.CALENDAR, streak = Book.STREAK }
local DAY <const> = 86400

--@ Opens the window of a player
---@return boolean sent
exports("open", function(playerId)
    playerId = tonumber(playerId)
    if not playerId or not People.at(playerId) then
        return false
    end
    TriggerClientEvent("raven_rewards:open", playerId)
    return true
end)

--@ What somebody has reached
---@return table|nil { seconds = online today, left = seconds until the next day, days and played = days and seconds of this round,
---              streak = days in a row, premium, still = the time stands still }, nil without a character or before it is read
exports("getProgress", function(playerId)
    local page = Desk.page(tonumber(playerId))
    return page and { seconds = page.seconds, left = page.left, days = page.days, played = page.played, streak = page.streak, premium = page.pass, still = page.still } or nil
end)

--@ The rewards for the time online today
---@return table[]|nil { { minutes, premium, state = "open", "ready", "waits" or "taken", things = { { kind, name, count }, ... } }, ... }
exports("getToday", function(playerId)
    local page = Desk.page(tonumber(playerId))
    if not page then
        return nil
    end
    local states, out = {}, {}
    for _, code in ipairs(page.today) do
        local slot, _, waits = Wire.read(code)
        states[slot] = waits and "waits" or "taken"
    end
    for i, entry in ipairs(book.today.list) do
        local things = {}
        for n, thing in ipairs(entry.things) do
            things[n] = { kind = thing.kind, name = thing.name, count = thing.count, days = thing.days }
        end
        local ready = page.seconds >= entry.slot * 60 and (not entry.premium or page.pass)
        out[i] = { minutes = entry.slot, premium = entry.premium == true, state = states[entry.slot] or ready and "ready" or "open", things = things }
    end
    return out
end)

--@ Takes a reward for somebody who is here, everything counts as if they did it themself
---@param kind string "today", "calendar" or "streak"
---@param need table { minutes = 60 }, { hours = 10 } or { days = 3 }, with premium = true for the second track of the calendar
---@return boolean done, string|nil why
exports("claim", function(playerId, kind, need)
    need = type(need) == "table" and need or {}
    local number = KINDS[kind]
    local slot = kind == "today" and need.minutes or kind == "calendar" and need.hours and Book.HOURS + need.hours or need.days
    if not number or math.type(slot) ~= "integer" then
        return false, "not_here"
    end
    return Claims.claim(tonumber(playerId), number, slot, number == Book.CALENDAR and need.premium and Book.PREMIUM or Book.NORMAL)
end)

---@return boolean
exports("hasPremium", function(playerId)
    local entry = People.look(tonumber(playerId))
    local player = entry and Config.FrameworkPlayer(tonumber(playerId))
    return player ~= nil and People.premium(entry, player)
end)

local function changed(who, till)
    local entry = People.at(who)
    local owner = entry and entry.owner or who
    Config.FrameworkLog("Premium changed", till > 0 and ("%s has premium until %s"):format(owner, os.date("%Y-%m-%d %H:%M", till)) or ("%s has no premium any more"):format(owner), who, nil, { owner = owner, till = till })
    TriggerEvent("raven_rewards:premium", owner, till > 0 and till or false)
end

--@ Premium for some days. Whoever has some left gets them on top
---@param who integer|string A player id, or an owner as the table has it: the license, or the identifier with Config.Owner = "character"
---@param days integer from 1 to 3650
---@return boolean done
exports("givePremium", function(who, days)
    who, days = People.named(who), RavenThings.whole(days, 1, 3650)
    if not who or not days then
        return false
    end
    return People.locked(who, function()
        local has = People.premiumTill(who)
        local till = has and math.max(os.time(), has) + days * DAY
        local done = till ~= nil and People.setPremium(who, till)
        if done then
            changed(who, till)
        end
        return done
    end)
end)

--@ Takes away what givePremium gave. An item or a group still counts
---@return boolean done
exports("takePremium", function(who)
    who = People.named(who)
    return who ~= nil and People.locked(who, function()
        local done = People.setPremium(who, 0)
        if done then
            changed(who, 0)
        end
        return done
    end)
end)

--@ Every reward of the config
---@return table { today = { { minutes, premium, things } }, calendar = { { days or hours, premium, things } }, streak = { { days, things } } }
exports("getRewards", function()
    local out = { today = {}, calendar = {}, streak = {} }
    local function add(list, entry, premium)
        local things = {}
        for n, thing in ipairs(entry.things) do
            things[n] = { kind = thing.kind, name = thing.name, count = thing.count, days = thing.days }
        end
        list[#list + 1] = { minutes = list == out.today and entry.slot or nil, days = entry.days, hours = entry.hours, premium = premium, things = things }
    end
    for _, entry in ipairs(book.today.list) do
        add(out.today, entry, entry.premium == true)
    end
    for _, track in ipairs({ Book.NORMAL, Book.PREMIUM }) do
        for _, entry in ipairs(book.calendar[track].list) do
            add(out.calendar, entry, track == Book.PREMIUM)
        end
    end
    for _, entry in ipairs(book.streak.list) do
        add(out.streak, entry, false)
    end
    return out
end)
