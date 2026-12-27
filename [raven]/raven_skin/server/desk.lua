SkinDesk = {}

--@ The panels. While one is open the client may only look. Distance, right, locks and price are looked at again with every request

local Desk, Parts, Who, Stock, Shop, Closet, Wardrobe, Staff, Wire = SkinDesk, SkinParts, SkinWho, SkinStock, SkinShop, SkinCloset, SkinWardrobe, SkinStaff, SkinWire

local book <const> = Stock.book
local features <const> = book.features
local SLACK <const> = tonumber(Config.DistanceSlack) or 2.0
local TIME <const> = math.max(60, tonumber(Config.Time) or 900)
local MAKING <const> = math.max(300, tonumber(Config.Creation and Config.Creation.time) or 3600)
--@ The session of raven_core ends a little later, so this one always ends first
local SPARE <const> = 60
local TICK <const> = 10000
--@ ms between two tries to open the creator, and how many of them wait for the locks
local AGAIN <const>, LOADING <const> = 2000, 8
--@ Answers that are kept, so a request that is sent twice is not done twice
local ANSWERS <const> = 8

--@ Panels without a place on the map
local SCREENS <const> = {
    wardrobe = { name = "wardrobe", index = -1, wardrobe = true, wears = true, parts = {}, keys = {}, prices = {}, pay = { cash = features.shops and features.shops.cash, bank = features.shops and features.shops.bank } },
    staff = { name = "staff", index = -2, staff = true, parts = {}, keys = {}, prices = {}, pay = {} },
}
if book.creation then
    book.creation.index = -3
    SCREENS.creation = book.creation
end
if not features.shops then
    SCREENS.wardrobe.pay = { cash = true, bank = true }
end

--@ { [playerId] = { number, shop, far, ends, answers, order } }. far: a script opened it, so it is open from anywhere. The client sends the
--@ number back when it closes, a close that was on its way must not hit the next panel
local sessions, soon, ticking, last = {}, {}, false, 0

local function odd(playerId, what, value)
    Config.FrameworkFlag(playerId, ("%s: %s"):format(what, tostring(value)))
end

local function reply(playerId, name, ...)
    TriggerClientEvent("raven_skin:" .. name, playerId, ...)
end

local function near(playerId, shop)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return false
    end
    local at = GetEntityCoords(ped)
    for _, coords in ipairs(shop.points) do
        if #(at - vector3(coords.x, coords.y, coords.z)) <= shop.radius + SLACK then
            return true
        end
    end
    return false
end

--@ Whether a player may use a panel now
---@return table|nil player, string|nil why
local function enter(playerId, shop, far)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return nil, "offline"
    elseif not Stock.ready then
        return nil, "not_ready"
    elseif RavenHooks.ask("IsDead", false, playerId) then
        return nil, "dead"
    elseif shop.staff then
        if not Staff.can(playerId, "open") then
            return nil, "no_right"
        end
        return player
    elseif not far and not near(playerId, shop) then
        return nil, "too_far"
    elseif not Who.passes(shop.who, player) then
        return nil, "not_for_you"
    end
    return player
end

local function balances(player)
    return player.money(Config.Pay.cash) or 0, player.money(Config.Pay.bank) or 0
end

--@ Which outfits have a piece in them that the player can not wear, as { { id, place of the part }, ... }
local function marksOf(player, shop)
    local out = {}
    if features.locks and features.wardrobe and shop.wardrobe then
        for _, outfit in ipairs(Wardrobe.list(player.identifier)) do
            local found = Wardrobe.shut(player, outfit)
            if found then
                out[#out + 1] = { outfit.id, found.part.index }
            end
        end
    end
    return out
end

--@ What the player can not wear. Both bodies, because the character creator and some shops change the sex
local function locksFor(player, shop)
    if not features.locks or shop.staff then
        return { { {}, {} }, { {}, {} }, {} }
    end
    player = Who.once(player)
    local out = {}
    for sex = 0, 1 do
        local fixed, rows = Stock.locks:shut(player, sex)
        for i, row in ipairs(rows) do
            rows[i] = Wire.packLock(row)
        end
        out[sex + 1] = { fixed, rows }
    end
    out[3] = marksOf(player, shop)
    return out
end

local function closetOf(player, shop)
    if not shop.wardrobe or not features.wardrobe then
        return nil
    end
    local slots = Wardrobe.slots(player)
    return { Wardrobe.pack(player), slots }
end

local tick

local function watch()
    if not ticking then
        ticking = true
        SetTimeout(TICK, tick)
    end
end

--@ Opening

---@param shop table of the book
---@param far boolean|nil true from anywhere, for scripts
---@param extra any for the staff menu: the player it opens with. For the creator: true when the character was finished before
---@return boolean done, string|nil why
function Desk.open(playerId, shop, far, extra)
    local player, why = enter(playerId, shop, far)
    if not player then
        return false, why
    end
    local creating = shop == book.creation
    if sessions[playerId] and sessions[playerId].shop == book.creation and not creating then
        return false, "refused"
    elseif not creating then
        local allowed
        allowed, why = RavenHooks.allow("WillOpen", playerId, shop.name)
        if not allowed then
            return false, why or "refused"
        elseif Config.FrameworkLocked(playerId) then
            return false, "locked"
        end
    end
    local closet = closetOf(player, shop)
    --@ The hook and the wardrobe can have waited, and nobody closes a panel of somebody who left
    player = Config.FrameworkPlayer(playerId)
    local skin = player and Config.FrameworkSkin(playerId)
    if not skin then
        return false, "offline"
    elseif not creating and sessions[playerId] and sessions[playerId].shop == book.creation then
        return false, "refused"
    end
    local seconds = creating and MAKING or TIME
    if not Config.FrameworkOpenSkin(playerId, seconds + SPARE) then
        return false, "refused"
    end
    last = last + 1
    local session = { number = last, shop = shop, far = far == true or creating, ends = GetGameTimer() + seconds * 1000, answers = {}, order = {}, again = creating and extra == true }
    session.cash, session.bank = balances(player)
    sessions[playerId] = session
    watch()
    local staff = nil
    if shop.staff then
        local jobs, gangs, ranks = Config.FrameworkLists()
        staff = { Staff.rights(playerId), Staff.list(), jobs, gangs, ranks, math.type(extra) == "integer" and extra or nil }
    end
    reply(playerId, "window", shop.index, session.number, Parts.pack(skin), { session.cash, session.bank }, locksFor(player, shop), closet, staff, session.again or nil)
    return true
end

function Desk.wardrobe(playerId)
    if not features.wardrobe then
        return false, "not_here"
    end
    return Desk.open(playerId, SCREENS.wardrobe, true)
end

---@param target integer|nil The player whose outfit is looked at first
function Desk.staff(playerId, target)
    if not features.staff then
        return false, "not_here"
    end
    return Desk.open(playerId, SCREENS.staff, true, target)
end

---@param again boolean|nil true for a character that was finished before
function Desk.create(playerId, again)
    if not book.creation then
        return false, "not_here"
    end
    return Desk.open(playerId, book.creation, true, again == true)
end

---@param tell string|nil Key of a text that says why
---@return boolean closed
function Desk.close(playerId, tell)
    local session = sessions[playerId]
    if not session then
        return false
    end
    sessions[playerId] = nil
    Config.FrameworkCloseSkin(playerId)
    reply(playerId, "shut")
    if tell then
        Config.FrameworkNotify(playerId, tell, "info")
    end
    return true
end

--@ Nobody goes into the city without a character. Whoever is down waits for the panel, the sliders of raven_core only come when it
--@ really can not open
function Desk.begin(playerId, again)
    CreateThread(function()
        local tries, ok, done, why = 0, nil, nil, nil
        repeat
            if tries > 0 then
                Wait(AGAIN)
            end
            tries = tries + 1
            if Desk.at(playerId) == "creation" or not Config.FrameworkPlayer(playerId) then
                return
            end
            --@ A script can have opened a wardrobe for them first
            Desk.close(playerId)
            ok, done, why = pcall(Desk.create, playerId, again)
            if ok and done then
                return
            end
        until not ok or why ~= "dead" and (why ~= "not_ready" or tries > LOADING)
        if Config.FrameworkPlayer(playerId) then
            Console.error("creation", "the panel did not open for %d, the sliders of raven_core do it: %s", playerId, tostring(ok and why or done))
            Config.FrameworkEditor(playerId)
        end
    end)
end

tick = function()
    ticking = false
    local now, late = GetGameTimer(), {}
    for playerId, session in pairs(sessions) do
        if now >= session.ends and not session.busy then
            late[#late + 1] = playerId
        end
    end
    for _, playerId in ipairs(late) do
        local creating, again = sessions[playerId].shop == book.creation, sessions[playerId].again
        Desk.close(playerId, not creating and "time_over" or nil)
        if creating then
            Desk.begin(playerId, again)
        end
    end
    if next(sessions) then
        watch()
    end
end

---@return boolean may, string|nil why
function Desk.may(playerId, shop)
    local player, why = enter(playerId, shop, true)
    return player ~= nil, why
end

---@return string|nil name
function Desk.at(playerId)
    return sessions[playerId] and sessions[playerId].shop.name
end

--@ Changes from outside

local function later(playerId, key, wait, run)
    local id = key .. playerId
    local session = sessions[playerId]
    if not session or soon[id] then
        return
    end
    soon[id] = true
    CreateThread(function()
        Wait(wait)
        soon[id] = nil
        local player = sessions[playerId] == session and Config.FrameworkPlayer(playerId)
        if player then
            run(player, session)
        end
    end)
end

--@ Money of a player changed. Nobody without a panel open costs more than this look
function Desk.money(playerId)
    later(playerId, "money", 50, function(player, session)
        local cash, bank = balances(player)
        if cash ~= session.cash or bank ~= session.bank then
            session.cash, session.bank = cash, bank
            reply(playerId, "money", cash, bank)
        end
    end)
end

local function relock(playerId)
    later(playerId, "locks", 100, function(player, session)
        reply(playerId, "locks", locksFor(player, session.shop))
    end)
end

--@ Another job, or on duty or not
function Desk.job(playerId)
    local session = sessions[playerId]
    if not session or session.shop == book.creation then
        return
    end
    local player, why = enter(playerId, session.shop, true)
    if not player and why == "not_for_you" then
        return Desk.close(playerId, why)
    end
    relock(playerId)
end

--@ Every open panel hears about this one lock. For a player it is only there when it keeps them out
Staff.changed = function(row, there)
    for playerId, session in pairs(sessions) do
        local staff = session.shop.staff == true
        local player = not staff and there and Config.FrameworkPlayer(playerId)
        local shows = there and (staff or player and not Who.passes(row.who, player))
        reply(playerId, "lock", shows and Wire.packLock(row, staff) or row.id)
        if features.wardrobe and session.shop.wardrobe then
            later(playerId, "marks", 100, function(who)
                reply(playerId, "marks", marksOf(Who.once(who), session.shop))
            end)
        end
    end
end

function Desk.dead(playerId)
    local session = sessions[playerId]
    if session and session.shop ~= book.creation then
        Desk.close(playerId)
    end
end

function Desk.leave(playerId)
    sessions[playerId] = nil
end

--@ raven_skin stops. Whoever makes a character goes on with the sliders of raven_core
function Desk.stop()
    for playerId, session in pairs(sessions) do
        if session.shop == book.creation then
            Config.FrameworkEditor(playerId)
        else
            Config.FrameworkCloseSkin(playerId)
        end
    end
    sessions = {}
end

--@ The last word about an outfit an old script or the client put on for a while
function Desk.guard(playerId, clothes)
    local player = Config.FrameworkPlayer(playerId)
    if not player or type(clothes) ~= "table" then
        return
    end
    --@ On top of what they own and on top of a uniform, because a uniform comes off again without a question
    for _, skin in pairs({ Config.FrameworkSkin(playerId) or {}, Config.FrameworkAppearance(playerId) or {} }) do
        local parts, after = {}, {}
        for _, part in ipairs(Parts.outfit) do
            if clothes[part.piece] ~= nil or clothes[part.colour] ~= nil then
                parts[#parts + 1] = part
                for _, key in ipairs({ part.piece, part.colour }) do
                    after[key] = clothes[key] or Parts.value(skin, key)
                end
            end
        end
        local found = Stock.refuses(player, Parts.sex(skin), after, parts)
        if found then
            Config.FrameworkTakeOff(playerId)
            return Config.FrameworkNotify(playerId, "piece_locked", "error", found.part.name)
        end
    end
end

--@ Buying, also for scripts

---@param wanted table<string, integer>
---@return boolean done, string|nil why, any extra
function Desk.buy(playerId, shop, wanted, way, far)
    local player, why = enter(playerId, shop, far)
    if not player then
        return false, why
    end
    return Shop.buy(playerId, shop, wanted, way, function()
        local here, no = enter(playerId, shop, far)
        return not here and no or nil
    end)
end

--@ Requests

local does = {}

function does.buy(playerId, session, raw, way)
    local wanted = Parts.read(raw, session.shop.keys)
    if not wanted or session.shop.wears or session.shop.staff then
        odd(playerId, "clothes", type(raw) == "table" and raw[1] or raw)
        return false, "refused"
    end
    if session.shop == book.creation then
        if session.busy then
            return false, "refused"
        end
        session.busy = true
        local ok, done, why, extra = pcall(Shop.create, playerId, wanted, session.again)
        session.busy = nil
        if not ok then
            error(done, 0)
        end
        session.over = done
        return done, why, extra
    end
    local done, why, extra = Desk.buy(playerId, session.shop, wanted, way, session.far)
    if done and sessions[playerId] == session then
        local skin = Config.FrameworkSkin(playerId)
        reply(playerId, "skin", skin and Parts.pack(skin) or {})
    end
    return done, why, extra
end

--@ What all requests of the wardrobe need
---@param option string|nil of Config.Features.wardrobe
---@return string|nil why not
local function closetShut(playerId, session, option)
    if not features.wardrobe or not session.shop.wardrobe or option and not features.wardrobe[option] then
        return "not_here"
    end
    local player, why = enter(playerId, session.shop, session.far)
    return not player and why or nil
end

local function sendCloset(playerId, session)
    local player = Config.FrameworkPlayer(playerId)
    if player and sessions[playerId] == session then
        reply(playerId, "closet", closetOf(player, session.shop), marksOf(Who.once(player), session.shop))
    end
end

---@param option string|nil
---@param show boolean The list changed
local function closet(option, show, run)
    return function(playerId, session, ...)
        local why = closetShut(playerId, session, option)
        if why then
            return false, why
        end
        local done, no, extra = run(playerId, session, ...)
        if done and show then
            sendCloset(playerId, session)
        end
        return done, not done and no or nil, extra
    end
end

does.save = closet("save", true, function(playerId, _, name)
    return Wardrobe.save(playerId, name)
end)

does.rename = closet(nil, true, function(playerId, _, id, name)
    return Wardrobe.rename(playerId, id, name)
end)

does.delete = closet(nil, true, function(playerId, _, id)
    return Wardrobe.delete(playerId, id)
end)

does.slot = closet("buy", true, function(playerId, session, way)
    return Wardrobe.buySlot(playerId, way, session.shop.pay)
end)

does.wear = closet(nil, false, function(playerId, session, id)
    local done, why, extra = Wardrobe.wear(playerId, id)
    if done and sessions[playerId] == session then
        local skin = Config.FrameworkSkin(playerId)
        reply(playerId, "skin", skin and Parts.pack(skin) or {})
    end
    return done, why, extra
end)

does.send = closet("send", false, function(playerId, _, id, target)
    if math.type(target) ~= "integer" then
        return false, "not_near"
    end
    return Wardrobe.send(playerId, id, target)
end)

function does.near(playerId, session, ids)
    local why = closetShut(playerId, session, "send")
    if why or type(ids) ~= "table" then
        return false, why or "refused"
    end
    return true, Wire.person.packAll(Wardrobe.near(playerId, ids))
end

for name, run in pairs(Staff.does) do
    does[name] = function(playerId, session, ...)
        if not session.shop.staff or not Staff.can(playerId, "open") then
            return false, "no_right"
        end
        local done, answer = run(playerId, session, ...)
        if (name == "put" or name == "undo" or name == "give") and sessions[playerId] == session then
            reply(playerId, "undo", session.undo and #session.undo or 0)
            local skin = done and Config.FrameworkSkin(playerId)
            if skin then
                reply(playerId, "skin", Parts.pack(skin))
            end
        end
        return done, answer
    end
end

Config.FrameworkEvent("raven_skin:open", function(playerId, index)
    local shop = math.type(index) == "integer" and book.shops[index]
    if not shop then
        return odd(playerId, "open", index)
    end
    local ok, done, why = pcall(Desk.open, playerId, shop)
    if not ok then
        Console.error("panels", "%s for %d: %s", shop.name, playerId, tostring(done))
        done, why = false, "refused"
    end
    if not done then
        reply(playerId, "denied")
        Config.FrameworkNotify(playerId, why, "error")
    end
end)

Config.FrameworkEvent("raven_skin:close", function(playerId, number)
    local session = sessions[playerId]
    if not session or session.number ~= number then
        return
    end
    --@ Nobody goes into the city without a character, whatever closed it
    if session.shop == book.creation then
        if session.busy or session.over then
            --@ The first look is being written right now. Only when that fails there is something to open again
            session.left = true
            return
        end
        sessions[playerId] = nil
        Config.FrameworkCloseSkin(playerId)
        return Desk.begin(playerId, session.again)
    end
    sessions[playerId] = nil
    Config.FrameworkCloseSkin(playerId)
end, true)

Config.FrameworkEvent("raven_skin:offer", function(playerId, id, yes)
    Wardrobe.answer(playerId, id, yes == true)
end, true)

Config.FrameworkEvent("raven_skin:do", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.NAMES[what]
    if math.type(request) ~= "integer" or not name or not does[name] then
        return odd(playerId, "do", what)
    end
    local session = sessions[playerId]
    if not session then
        return reply(playerId, "shut")
    end
    local before = session.answers[request]
    if before == true then
        return
    elseif before then
        return reply(playerId, "answer", request, table.unpack(before, 1, before.n))
    end
    session.answers[request] = true
    session.order[#session.order + 1] = request
    if #session.order > ANSWERS then
        session.answers[table.remove(session.order, 1)] = nil
    end
    local result = table.pack(pcall(does[name], playerId, session, ...))
    local done, why, extra = result[2], result[3], result[4]
    if not result[1] then
        Console.error("panels", "%s for %d: %s", name, playerId, tostring(done))
        done, why, extra = false, "database", nil
    end
    local answer = done and table.pack(true, why) or table.pack(false, Config.FrameworkMessage(why or "refused", "error", extra))
    if session.answers[request] then
        session.answers[request] = answer
    end
    if sessions[playerId] == session then
        reply(playerId, "answer", request, table.unpack(answer, 1, answer.n))
        if session.over then
            Desk.close(playerId)
        elseif session.left and not session.busy then
            sessions[playerId] = nil
            Config.FrameworkCloseSkin(playerId)
            Desk.begin(playerId, session.again)
        end
        return
    end
    --@ The panel is gone, the player still wants to know
    if not done and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why or "refused", "error", extra)
    end
end)

return Desk
