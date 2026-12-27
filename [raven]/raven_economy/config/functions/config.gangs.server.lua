Config.Hooks = Config.Hooks or {}

--@ Which gang gets the tickets of an offer, and how it gets them. Out of the box these are the gangs of raven_gangsystem.
--@ For another gang script change the functions here, nothing else has to change

local RESOURCE <const> = "raven_gangsystem"
--@ Who may hand in things for tickets there
local RIGHT <const> = "ticket_trade"
--@ How long the answer whether the server uses tickets at all is kept, in ms
local KEEP <const> = 60000

local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local ok, value, why = pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end)
    if ok then
        return value, why
    end
end

--@ A player is in one gang, or in one of each type
local function gangsOf(playerId)
    local first = ask("getGang", playerId)
    if not first then
        return {}
    end
    local out = { first }
    for _, kind in ipairs(ask("getTypes") or {}) do
        local gang = kind.name ~= first.type and ask("getGang", playerId, kind.name)
        if gang then
            out[#out + 1] = gang
        end
    end
    return out
end

local used, usedTill = false, 0

--@ For players without a gang. Tickets can be off for a type or a tier, so one gang of each is asked
local function ticketsUsed()
    local now = GetGameTimer()
    if now < usedTill then
        return used
    end
    if not ask("isReady") then
        return false
    end
    local asked = {}
    used, usedTill = false, now + KEEP
    for _, gang in ipairs(ask("getGangs") or {}) do
        local kind = ("%s %s"):format(gang.type, gang.tier)
        if not asked[kind] then
            asked[kind] = true
            if ask("getTickets", gang.id) then
                used = true
                break
            end
        end
    end
    return used
end

--@ Asked when a shop opens and again for every trade
---@param playerId integer the server id of the player
---@return table|false|nil gang { id, name, tickets, may }, may is true for somebody who can hand in for this gang. false for a
--- player without a gang, nil when there are no tickets here: offers with tickets are hidden and refused then
Config.Hooks.TicketGang = function(playerId)
    local gangs, seen = gangsOf(playerId), nil
    for _, gang in ipairs(gangs) do
        local tickets = ask("getTickets", gang.id)
        if tickets then
            local entry = { id = gang.id, name = gang.name, tickets = tickets, may = ask("hasRightIn", playerId, gang.id, RIGHT) == true }
            if entry.may then
                return entry
            end
            seen = seen or entry
        end
    end
    if not seen and #gangs == 0 and ticketsUsed() then
        return false
    end
    return seen
end

local changes, waiting = {}, {}

AddEventHandler("raven_gangsystem:tickets", function(gang, now, change)
    local list = changes[gang.id]
    if list then
        list[#list + 1] = { now = now, change = change }
    end
end)

--@ An export never answers once its resource stops, and whoever waits for it has things of a player in the hand
local function inTime(name, ...)
    local args = table.pack(...)
    local answer = { promise = promise.new(), text = ("%s, gang %s, %s tickets, %s, %s"):format(name, ...) }
    waiting[answer] = true
    Citizen.CreateThreadNow(function()
        local value, why = ask(name, table.unpack(args, 1, args.n))
        if waiting[answer] then
            waiting[answer] = nil
            answer.promise:resolve({ value, why })
        end
    end)
    local out = Citizen.Await(answer.promise)
    return out[1], out[2]
end

AddEventHandler("onResourceStop", function(name)
    if name ~= RESOURCE then
        return
    end
    usedTill = 0
    local list = waiting
    waiting = {}
    for answer in pairs(list) do
        Console.warning("gangs", "%s stopped while it changed the tickets of a gang, look there whether they were saved: %s", RESOURCE, answer.text)
        Config.FrameworkLog("default", "Economy tickets not sure", "red", answer.text)
        answer.promise:resolve({ false, "failed" })
    end
end)

--@ The answer of the gang system is what the gang has now. Others can change that at the same time, so how many of ours were
--@ added comes from its event with the same number
local function added(gangId, before, now)
    local list = changes[gangId]
    for i = #list, 1, -1 do
        if list[i].now == now then
            return list[i].change
        end
    end
    return now - before
end

---@param gangId integer the id of the gang
---@param count integer how many
---@param playerName string For the history of the gang
---@param reason string For the history of the gang
---@return integer added How many of count were added, not what the gang has now. Fewer than count undoes the trade
---@return string|nil why "tickets_full" when the gang can not have all of them
Config.Hooks.GiveTickets = function(gangId, count, playerName, reason)
    local before = ask("getTickets", gangId)
    if not before then
        return 0, "failed"
    end
    local list = changes[gangId] or { users = 0 }
    changes[gangId], list.users = list, list.users + 1
    local now, why = inTime("addTickets", gangId, count, reason, playerName)
    local got = now and added(gangId, before, now) or 0
    list.users = list.users - 1
    if list.users == 0 then
        changes[gangId] = nil
    end
    return got, now and got < count and "tickets_full" or why
end

--@ Takes back what GiveTickets added when the trade does not go through
---@param gangId integer the id of the gang
---@param count integer how many
---@param playerName string for the history of the gang
---@param reason string for the history of the gang
---@return integer removed
Config.Hooks.TakeTickets = function(gangId, count, playerName, reason)
    return inTime("removeTickets", gangId, count, reason, playerName) and count or 0
end

local trades = false

--@ raven_gangsystem 1.7.0 hides its own page for handing in things while the shops do it. It shows it again when this resource
--@ stops. Older ones do not have the export, then both are there
local function page()
    ask(trades and "takeOver" or "giveBack", "trade")
end

--@ Runs when the shops are loaded and when the items change
---@param here boolean True while at least one shop has an offer that gives tickets
Config.Hooks.TicketTrade = function(here)
    if here == trades then
        return
    end
    trades = here
    if ask("isReady") then
        page()
    end
end

AddEventHandler("raven_gangsystem:ready", function()
    if trades then
        page()
    end
end)
