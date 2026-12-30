local People, Pictures, Albums, ServerApps, Use = PhonePeople, PhonePictures, PhoneAlbums, PhoneServerApps, PhoneUse
local Chats, Calls, Outbox, Chat, Plans, Around, Bank = PhoneChats, PhoneCalls, PhoneOutbox, PhoneChat, PhonePlans, PhoneAround, PhoneBank
local Bills, Envelopes, Share, Feed, Stories = PhoneBills, PhoneEnvelopes, PhoneShare, PhoneFeed, PhoneStories
local Music, Shops, Billing = PhoneMusic, PhoneShops, PhoneBilling
local Requests, Notices = PhoneRequests, PhoneWorkNotices
local Text, Number, Settings, Picture = PhoneText, PhoneNumber, PhoneSettings, PhonePicture
local LIMITS <const> = Config.Limits

local carries, barred, code = Use.carries, Use.barred, Use.code

--@ What others see in the hand: the model, and 16 more with the light on. nil is nothing
local function hold(person, model, light)
    local value = model and model + (light and 16 or 0) or nil
    if person.held ~= value then
        person.held = value
        Player(person.source).state:set("raven_phone", value, true)
    end
end

--@ While somebody talks the phone stays at their ear
local function put(person)
    if person.open or person.held then
        person.open = nil
        hold(person, Calls.talking(person) and (person.held or 1) % 16 or nil)
        RavenHooks.run("Closed", person.source)
    end
end

function Calls.talks(person, on)
    if People.known(person.source) ~= person then
        return
    end
    if on and not person.held then
        hold(person, carries(person.source))
    elseif not on and not person.open and person.held and person.held < 16 then
        hold(person, nil)
    end
end

Calls.changed = Around.changed

--@ Everything for the first look. Later only what changes is sent
local function boot(person)
    local row = Config.DatabaseOpen(person.uid, os.time())
    if not row then
        return nil
    end
    local ok, saved = pcall(json.decode, row.settings or "")
    person.name, person.about, person.picture, person.named = row.name, row.about, row.picture, tonumber(row.named) or 0
    person.codeSize = Config.Features.passcode and tonumber(row.code_size) or 0
    local settings = Settings.clean(ok and saved or nil, Config)
    person.near = settings.near
    local bank = Bank.enabled() and Config.BankReady()
    local sign, wraps, format
    if bank then
        sign, wraps, format = Config.BankSign()
    end
    return {
        uid = person.uid,
        number = person.number,
        name = row.name or Text.clean(Config.FrameworkName(person.source) or "", LIMITS.profileName) or "",
        about = row.about,
        picture = row.picture,
        named = person.named > 0 and person.named or nil,
        code = person.codeSize > 0 and person.codeSize or nil,
        settings = settings,
        apps = ServerApps.list(),
        bank = bank,
        sign = sign,
        format = format,
        wraps = Config.Features.envelopes and wraps or nil,
        shops = Shops.enabled() or nil,
        dues = Billing.shown(),
        services = Requests.services(),
        desks = Requests.shown(person),
        work = Notices.enabled() and Notices.may(person) and Notices.show(person) or nil,
        now = os.time(),
    }
end

Share.boot = boot

--@ The same for the phone in the hand and for its light alone
---@return string|nil why, integer|nil model
local function refused(playerId, wanted)
    local why, model = barred(playerId, wanted)
    if why then
        return why
    end
    local allowed, reason = RavenHooks.allow("CanOpen", playerId)
    if not allowed then
        return reason or "cannot"
    end
    return nil, model
end

local function open(playerId, on, wanted, light, first)
    light = light == true and Config.Features.light
    local person = People.known(playerId)
    if not person then
        return
    end
    if not on then
        --@ The light stays on in the hand while the phone is put away
        if light == true then
            local why, model = refused(playerId, wanted)
            if not why then
                person.open = nil
                return hold(person, model, true)
            end
        end
        return put(person)
    end
    local why, model = refused(playerId, wanted)
    if not why and not People.get(playerId) then
        why = "failed"
    end
    if why then
        put(person)
        return TriggerClientEvent("raven_phone:open", playerId, false, code(why))
    end
    local data
    if first then
        local ok, got = pcall(boot, person)
        if not ok or not got then
            Console.error("phone", "the phone of %s could not be read: %s", person.identifier, tostring(got))
            return TriggerClientEvent("raven_phone:open", playerId, false, code("failed"))
        end
        data = got
    end
    local before = person.open
    person.open = true
    hold(person, model, light == true)
    TriggerClientEvent("raven_phone:open", playerId, true, model, data)
    if not before then
        RavenHooks.run("Opened", playerId)
    end
end

local function flags(value, most)
    return math.type(value) == "integer" and value >= 0 and value <= most and value or 0
end

--@ One after the other for each player, so many at once can not pass a limit together
local function inTurn(run)
    return function(person, ...)
        while person.saving do
            Wait(10)
        end
        person.saving = true
        local out = table.pack(pcall(run, person, ...))
        person.saving = nil
        if not out[1] then
            error(out[2], 0)
        end
        return table.unpack(out, 2, out.n)
    end
end

--@ Each returns what the page gets, or false and why not
local SELF <const> = {}

--@ Everything of Settings as one text
function SELF.settings(person, text)
    local ok, raw = pcall(json.decode, type(text) == "string" and text or "")
    if not ok or type(raw) ~= "table" then
        return false, "failed"
    end
    local clean = Settings.clean(raw, Config)
    local saved = json.encode(clean)
    if #saved > Settings.MOST then
        return false, "settings_big"
    end
    Config.DatabaseSettings(person.uid, saved)
    person.near = clean.near
    return true
end

SELF.profile = inTurn(function(person, name, about, picture)
    name = Text.clean(name, LIMITS.profileName)
    about = Text.clean(about or "", LIMITS.profileAbout, true)
    if not name or name == "" or not about then
        return false, "name_bad"
    end
    picture = picture or nil
    if picture and (not Picture.isName(picture) or not Config.DatabaseOwnsPicture(person.uid, picture)) then
        return false, "picture_gone"
    end
    local now = os.time()
    local changed = person.name and name ~= person.name
    if changed and person.named > 0 and now < person.named + Config.ProfileNameHours * 3600 then
        return false, "name_wait"
    end
    local allowed, why = RavenHooks.allow("WillChangeProfile", person.source, name, about)
    if not allowed then
        return false, why or "name_bad"
    end
    local before = person.name
    local named = changed and now or person.named
    Config.DatabaseProfile(person.uid, name, about ~= "" and about or nil, picture, named)
    person.name, person.about, person.picture, person.named = name, about, picture, named
    Chats.changed(person)
    Requests.changed(person)
    if before ~= name then
        Config.FrameworkLog("Profile changed", ("%s to %s"):format(before or "?", name), person.identifier, nil, { before = before, after = name })
    end
    return named
end)

function SELF.contacts(person)
    local out = {}
    for i, c in ipairs(Config.DatabaseContacts(person.uid) or {}) do
        out[i] = { c.number, c.name, c.note, c.picture or false, c.flags, c.shown or false, c.about or false, c.face or false }
    end
    return out
end

--@ before is the old number when it was changed
SELF.contact = inTurn(function(person, number, name, note, picture, mark, before)
    number, name, note = Number.clean(number), Text.clean(name, LIMITS.contactName), Text.clean(note or "", LIMITS.contactNote, true)
    if not number then
        return false, "number_bad"
    end
    if not name or name == "" or not note then
        return false, "contact_name"
    end
    if picture and (not Picture.isName(picture) or not Config.DatabaseOwnsPicture(person.uid, picture)) then
        return false, "picture_gone"
    end
    before = before and Number.clean(before)
    local all, known = Config.DatabaseCountContacts(person.uid, number, before or number)
    if not known and all >= LIMITS.contacts then
        return false, "contacts_full"
    end
    Config.DatabaseSaveContact(person.uid, { number = number, name = name, note = note, picture = picture or nil, flags = flags(mark, 3) })
    if before and before ~= number then
        Config.DatabaseDropContact(person.uid, before)
    end
    local card = Config.DatabaseCard(number)
    return { card and card.name or false, card and card.about or false, card and card.picture or false }
end)

--@ For the list of services: which ones have somebody on duty
function SELF.duty(person)
    return Requests.staffed(person)
end

function SELF.dropContact(person, number)
    number = Number.clean(number)
    if number then
        Config.DatabaseDropContact(person.uid, number)
    end
    return true
end

function SELF.notes(person)
    local out = {}
    for i, n in ipairs(Config.DatabaseNotes(person.uid) or {}) do
        out[i] = { n.id, n.title, n.body, n.flags, n.changed }
    end
    return out
end

--@ id is when the note was made, in ms, from the phone. It only has to differ from the other notes of the same character
SELF.note = inTurn(function(person, id, title, body, mark)
    title, body = Text.clean(title or "", LIMITS.noteTitle), Text.clean(body or "", LIMITS.noteBody, true)
    if math.type(id) ~= "integer" or id < 1 or id > 1 << 52 or not title or not body then
        return false, "note_long"
    end
    local all, known = Config.DatabaseCountNotes(person.uid, id)
    if not known and all >= LIMITS.notes then
        return false, "notes_full"
    end
    local now = os.time()
    Config.DatabaseSaveNote(person.uid, { id = id, title = title, body = body, flags = flags(mark, 1), changed = now })
    return now
end)

function SELF.dropNote(person, id)
    if math.type(id) == "integer" then
        Config.DatabaseDropNote(person.uid, id)
    end
    return true
end

--@ The same for everybody, so it is asked once a minute at most
local sky, skyAt = nil, -math.huge
function SELF.forecast()
    local now = GetGameTimer()
    if now - skyAt > 60000 then
        sky, skyAt = Config.Hooks.Forecast(), now
    end
    return sky or {}
end

local function isCode(value)
    return type(value) == "string" and (#value == 4 or #value == 6) and value:find("^%d+$") ~= nil
end

--@ Wrong tries end after a while, for changing the passcode as well as for the lock screen. Only in turn, or many at once
--@ would all count as the first try
local function checkCode(person, value)
    if (person.codeSize or 0) == 0 then
        return true
    end
    local now = GetGameTimer()
    if person.lockedUntil and now < person.lockedUntil then
        return false, math.ceil((person.lockedUntil - now) / 1000)
    end
    if isCode(value) and Config.DatabaseCheckCode(person.uid, value) then
        person.tries, person.lockedUntil = nil, nil
        return true
    end
    person.tries = (person.tries or 0) + 1
    if person.tries >= Config.Passcode.tries then
        person.tries, person.lockedUntil = nil, now + Config.Passcode.wait * 1000
        return false, Config.Passcode.wait
    end
    return false, 0
end

--@ { true } or { false, seconds to wait }
SELF.unlock = inTurn(function(person, value)
    return { checkCode(person, value) }
end)

SELF.passcode = inTurn(function(person, old, new)
    local right, wait = checkCode(person, old)
    if not right then
        return false, wait > 0 and "code_wait" or "code_wrong"
    end
    new = new or nil
    if new and not isCode(new) then
        return false, "code_wrong"
    end
    Config.DatabaseSetCode(person.uid, new)
    person.codeSize = new and #new or 0
    return true
end)

SELF.wipe = inTurn(function(person, value)
    local right, wait = checkCode(person, value)
    if not right then
        return false, wait > 0 and "code_wait" or "code_wrong"
    end
    Requests.wiped(person)
    Outbox.flush()
    if not Pictures.wipe(person) or not Config.DatabaseWipeTalk(person.uid, Config.Features.staffKeep) then
        return false, "failed"
    end
    Config.DatabaseWipePlans(person.uid)
    Config.DatabaseWipePosts(person.uid)
    Feed.wiped(person)
    Stories.wiped(person)
    Config.DatabaseWipeMusic(person.uid)
    Shops.wiped(person)
    Chats.wiped(person)
    person.codeSize = 0
    return boot(person)
end)

if not Config.Features.passcode then
    SELF.passcode = nil
end

local PICTURE <const> = {}

function PICTURE.list(person)
    local out = {}
    for i, p in ipairs(Config.DatabasePictures(person.uid) or {}) do
        out[i] = { p.id, p.name, p.width, p.height, p.created }
    end
    return out
end

function PICTURE.link(person, url)
    local key, why = Pictures.link(person, url)
    return key or false, why
end

function PICTURE.ticket(person, bytes, small, own)
    local key, why = Pictures.ticket(person, bytes, small, own)
    return key or false, why
end

for what, run in pairs(Albums.ASK) do
    --@ Bringing one back waits for the store, the rest of the phone does not wait for that
    PICTURE[what] = (what == "shelf" or what == "trash" or what == "back") and run or inTurn(run)
end

--@ The phone in the hand of somebody else, dead or in handcuffs does nothing. Every request asks again
local function answering(table_)
    return function(playerId, id, what, ...)
        if math.type(id) ~= "integer" or type(what) ~= "string" or not table_[what] then
            return
        end
        local args = table.pack(...)
        CreateThread(function()
            local why = barred(playerId)
            local person = not why and People.get(playerId)
            if not person then
                return TriggerClientEvent("raven_phone:answer", playerId, id, false, code(why or "failed"))
            end
            local ok, value, reason, extra = pcall(function()
                --@ The name and the passcode have to be known here before anything asks for them
                if person.named == nil and not boot(person) then
                    return false, "failed"
                end
                return table_[what](person, table.unpack(args, 1, args.n))
            end)
            if not ok then
                Console.error("phone", "%s of %s failed: %s", what, person.identifier, tostring(value))
                value, reason, extra = false, "failed", nil
            end
            TriggerClientEvent("raven_phone:answer", playerId, id, value, code(reason), extra)
        end)
    end
end

Config.FrameworkEvent("raven_phone:open", Config.Rates.open, { args = 4, string = 1 }, true, function(playerId, ...)
    local args = table.pack(...)
    CreateThread(function()
        open(playerId, table.unpack(args, 1, args.n))
    end)
end)
Config.FrameworkEvent("raven_phone:self", Config.Rates.self, { args = 9, string = 8400 }, Config.WhileDead, answering(SELF))
--@ The names of all pictures have to fit when they are deleted at once
Config.FrameworkEvent("raven_phone:picture", Config.Rates.picture, { args = 5, string = math.max(1000, Config.Pictures.most * 13) }, Config.WhileDead, answering(PICTURE))
Config.FrameworkEvent("raven_phone:app", Config.Rates.app, { args = 6, string = 800 }, Config.WhileDead, answering({
    page = function(person, id, name, data)
        local page, why = ServerApps.run(person.source, id, "page", name, data)
        return page or false, why
    end,
    action = function(person, id, name, data, input)
        local page, why = ServerApps.run(person.source, id, "action", name, data, input)
        return page or false, why
    end,
}))

Config.FrameworkEvent("raven_phone:chat", Config.Rates.chat, { args = 8, string = 2400 }, Config.WhileDead, answering(Chats.ASK))
if next(Requests.ASK) then
    for _, what in ipairs({ "take", "give", "close", "set", "pause" }) do
        Requests.ASK[what] = Requests.ASK[what] and inTurn(Requests.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:desk", Config.Rates.desk or Config.Rates.chat, { args = 6, string = 2400 }, Config.WhileDead, answering(Requests.ASK))
end
Plans.ASK.save = inTurn(Plans.ASK.save)
Config.FrameworkEvent("raven_phone:plan", Config.Rates.plan, { args = 10, string = 8200 }, Config.WhileDead, answering(Plans.ASK))
if Bank.enabled() then
    for _, what in ipairs({ "pay", "again", "judge" }) do
        Bank.ASK[what] = Bank.ASK[what] and inTurn(Bank.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:bank", Config.Rates.bank, { args = 9, string = 1000 }, Config.WhileDead, answering(Bank.ASK))
    for _, what in ipairs({ "make", "pay", "send" }) do
        Bills.ASK[what] = Bills.ASK[what] and inTurn(Bills.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:bill", Config.Rates.bill, { args = 9, string = 1000 }, Config.WhileDead, answering(Bills.ASK))
    if Config.Features.envelopes then
        for _, what in ipairs({ "make", "open" }) do
            Envelopes.ASK[what] = Envelopes.ASK[what] and inTurn(Envelopes.ASK[what])
        end
        Config.FrameworkEvent("raven_phone:envelope", Config.Rates.envelope, { args = 10, string = 1000 }, Config.WhileDead, answering(Envelopes.ASK))
    end
    if Config.Features.shops then
        for _, what in ipairs({ "put", "change", "move", "drop" }) do
            Shops.ASK[what] = inTurn(Shops.ASK[what])
        end
        Config.FrameworkEvent("raven_phone:shop", Config.Rates.shop, { args = 9, string = 400 }, Config.WhileDead, answering(Shops.ASK))
    end
    Config.BankWatch(Bank.changed)
    AddEventHandler("onResourceStart", function(name)
        if name == Config.BankResource then
            TriggerClientEvent("raven_phone:push", -1, "banks", true)
        end
    end)
end
if Billing.enabled() then
    for _, what in ipairs({ "pay", "answer", "send", "cover" }) do
        Billing.ASK[what] = Billing.ASK[what] and inTurn(Billing.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:billing", Config.Rates.billing, { args = 7, string = 400 }, Config.WhileDead, answering(Billing.ASK))
    Config.BillingWatch(Billing.changed)
    AddEventHandler("onResourceStart", function(name)
        if name == Config.BillingResource then
            --@ It is still starting while this event runs
            CreateThread(function()
                for _ = 1, 100 do
                    if Config.BillingReady() then
                        break
                    end
                    Wait(100)
                end
                TriggerClientEvent("raven_phone:push", -1, "dues", Billing.shown() or false)
            end)
        end
    end)
end
if Config.Features.near or Config.Features.codes then
    Config.FrameworkEvent("raven_phone:share", Config.Rates.share, { args = 6, string = 200 }, Config.WhileDead, answering(Share.ASK))
end
if Feed.enabled() then
    Feed.ASK.post = inTurn(Feed.ASK.post)
    for _, what in ipairs({ "follow", "private", "allow", "setClose" }) do
        Feed.ASK[what] = Feed.ASK[what] and inTurn(Feed.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:feed", Config.Rates.feed, { args = 6, string = Config.Feed.length * 4 + 100 }, Config.WhileDead, answering(Feed.ASK))
    if Config.Features.stories then
        Stories.ASK.post = inTurn(Stories.ASK.post)
        Config.FrameworkEvent("raven_phone:story", Config.Rates.story, { args = 10, string = Config.Stories.length * 4 + 100 }, Config.WhileDead, answering(Stories.ASK))
    end
end
if Music.app() or Feed.enabled() and Config.Features.stories and Config.Features.storySongs then
    for _, what in ipairs({ "make", "add" }) do
        Music.ASK[what] = Music.ASK[what] and inTurn(Music.ASK[what])
    end
    Config.FrameworkEvent("raven_phone:music", Config.Rates.music, { args = 5, string = 320 }, Config.WhileDead, answering(Music.ASK))
end
if Config.Calls.enable then
    Config.FrameworkEvent("raven_phone:call", Config.Rates.call, { args = 5, string = 32 }, Config.WhileDead, answering(Calls.ASK))
end

if Config.Around.enable or Config.Calls.speaker.enable or Config.Features.musicSpeaker then
    Config.FrameworkEvent("raven_phone:around", Config.Rates.around, { args = 5, string = 400 }, true, Around.say)
end

--@ Messages and calls that waited while they were away
function People.arrived(list)
    local uids, byUid = {}, {}
    for i, person in ipairs(list) do
        uids[i], byUid[person.uid] = person.uid, person
    end
    Outbox.flush()
    local ok, rows = pcall(Config.DatabaseWaiting, uids)
    if not ok then
        return Console.error("database", "unread messages could not be counted: %s", tostring(rows))
    end
    for _, person in pairs(byUid) do
        person.unread, person.missed = 0, 0
    end
    for _, row in ipairs(rows or {}) do
        local person = byUid[row.uid]
        person.unread, person.missed = tonumber(row.unread) or 0, tonumber(row.missed) or 0
        if person.unread > 0 or person.missed > 0 then
            TriggerClientEvent("raven_phone:push", person.source, "waiting", person.unread, person.missed)
        end
    end
    for _, person in pairs(byUid) do
        Requests.duty(person.source)
    end
end

function People.renumbered(person)
    Chats.changed(person)
    Requests.changed(person)
end

--@ What they are now is only known after everybody heard of it
local function soonDuty(playerId)
    SetTimeout(0, function()
        Requests.duty(playerId)
    end)
end

if Requests.enabled() then
    AddEventHandler(Config.EventRoute.serverSetJob or "esx:setJob", soonDuty)
    AddEventHandler(Config.EventRoute.serverSetDuty or "esx:setDuty", soonDuty)
end

for i, model in ipairs(Config.Models) do
    if Config.NeedItem then
        Config.FrameworkUsable(model.item, function(playerId)
            TriggerClientEvent("raven_phone:take", playerId, i)
        end)
    end
end

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    People.add(playerId)
end)

local function gone(playerId)
    local person = People.remove(playerId)
    Around.gone(playerId)
    if not person then
        return
    end
    Bank.gone(person)
    Share.gone(person)
    Feed.gone(person)
    if person.uid then
        Calls.drop(person.uid)
        Requests.gone(person)
        Chats.left(person)
    end
    if person.held then
        Player(playerId).state:set("raven_phone", nil, true)
    end
end

AddEventHandler(Config.EventRoute.playerDropped, gone)
AddEventHandler(Config.EventRoute.playerLeft, gone)

Config.DatabaseReady(function()
    local wrong = Number.problem(Config.Number)
    if wrong then
        return Console.error("config", "%s, the phones stay off", wrong)
    end
    local ok, err = pcall(function()
        Config.DatabaseCreate()
        Config.DatabaseCreateTalk()
        Config.DatabaseCreatePlans()
        Config.DatabaseCreateBills()
        Config.DatabaseCreateFeed()
        Config.DatabaseCreateStories()
        Config.DatabaseCreateMusic()
        Config.DatabaseCreateShops()
        Config.DatabaseCreateBilling()
        Config.DatabaseCreateAlbums()
        Config.DatabaseCreateStaff()
        Config.DatabaseCreateRequests()
        Pictures.sweep()
        Shops.start()
        Requests.start()
    end)
    if not ok then
        return Console.error("database", "the tables of raven_phone could not be made: %s", tostring(err))
    end
    for _, playerId in ipairs(GetPlayers()) do
        People.add(tonumber(playerId))
    end
    People.start()
    Console.loaded(#Config.Apps, "apps")
    if Config.Features.camera then
        for _, wrong_ in ipairs(PhoneView.problems(Config.Camera)) do
            Console.warning("camera", "config.camera.lua: %s", wrong_)
        end
    end
    if Config.Calls.enable and not Config.VoiceReady() then
        Console.warning("calls", "the voice resource of config.voice.server.lua does not run, calls have no sound")
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == Config.BankResource and Bank.enabled() then
        TriggerClientEvent("raven_phone:push", -1, "banks", false)
    end
    if name == Config.BillingResource and Billing.enabled() then
        TriggerClientEvent("raven_phone:push", -1, "dues", false)
    end
    if name ~= GetCurrentResourceName() then
        return
    end
    CreateThread(Outbox.flush)
    for _, playerId in ipairs(GetPlayers()) do
        local person = People.known(tonumber(playerId))
        if person and person.channel then
            pcall(Config.VoiceStop, person.source)
        end
        if person and person.held then
            Player(person.source).state:set("raven_phone", nil, true)
        end
    end
end)

--@ Old messages, calls and appointments go at the time of Config.CleanAt, a few at a time so nobody notices
local function clean()
    local jobs = { { "messages", Config.Messages.keep }, { "reactions", Config.Messages.keep }, { "calls", Config.Calls.keep }, { "unsent", Config.Messages.keep } }
    for _, job in ipairs(jobs) do
        while job[2] > 0 do
            local before = Chat.idOf(os.time() - job[2] * 86400)
            local ok, gone
            if job[1] == "unsent" then
                ok, gone = pcall(Config.DatabaseCleanUnsent, before, 1000)
            else
                ok, gone = pcall(Config.DatabaseClean, job[1], before, 1000)
            end
            if not ok then
                return Console.error("database", "old %s could not be deleted: %s", job[1], tostring(gone))
            end
            if (tonumber(gone) or 0) < 1000 then
                break
            end
            Wait(250)
        end
    end
    while Config.Plans.keep > 0 do
        local ok, gone = pcall(Config.DatabaseCleanPlans, os.time() - Config.Plans.keep * 86400, 1000)
        if not ok then
            return Console.error("database", "old appointments could not be deleted: %s", tostring(gone))
        end
        if (tonumber(gone) or 0) < 1000 then
            break
        end
        Wait(250)
    end
    while Config.Bills.keep > 0 do
        local ok, gone = pcall(Config.DatabaseCleanBills, Chat.idOf(os.time() - Config.Bills.keep * 86400), 1000)
        if not ok then
            return Console.error("database", "old bills could not be deleted: %s", tostring(gone))
        end
        if (tonumber(gone) or 0) < 1000 then
            break
        end
        Wait(250)
    end
    while Config.Billing.keep > 0 do
        local ok, gone = pcall(Config.DatabaseCleanPayers, os.time() - Config.Billing.keep * 86400, 1000)
        if not ok then
            return Console.error("database", "old payments of bills could not be deleted: %s", tostring(gone))
        end
        if (tonumber(gone) or 0) < 1000 then
            break
        end
        Wait(250)
    end
    if Config.Feed.keep > 0 then
        local before = Chat.idOf(os.time() - Config.Feed.keep * 86400)
        local ok, gone
        repeat
            ok, gone = pcall(Config.DatabaseCleanPosts, before, 200)
            Wait(250)
        until not ok or (tonumber(gone) or 0) < 200
        if ok then
            ok, gone = pcall(Config.DatabaseCleanMarks, before)
        end
        if not ok then
            return Console.error("database", "old posts could not be deleted: %s", tostring(gone))
        end
    end
    local ok, gone
    repeat
        ok, gone = pcall(Config.DatabaseCleanStories, Chat.idOf(os.time() - Config.Stories.hours * 3600), 200)
        Wait(250)
    until not ok or (tonumber(gone) or 0) < 200
    if ok then
        ok, gone = pcall(Music.renew)
    end
    if ok then
        ok, gone = pcall(Config.DatabaseCleanSongs, os.time() - Config.Music.keep * 86400)
    end
    if not ok then
        return Console.error("database", "old stories and songs could not be deleted: %s", tostring(gone))
    end
    ok, gone = pcall(Requests.clean)
    if not ok then
        return Console.error("database", "old requests could not be deleted: %s", tostring(gone))
    end
    ok, gone = pcall(Albums.clean)
    if not ok then
        return Console.error("database", "deleted pictures could not be cleared: %s", tostring(gone))
    end
end

CreateThread(function()
    local done = nil
    while true do
        Wait(60000)
        Chats.tidy()
        Calls.tidy()
        Bank.tidy()
        Envelopes.tidy()
        Bills.tidy()
        Billing.tidy()
        Share.tidy()
        Feed.tidy()
        Stories.tidy()
        Music.tidy(GetGameTimer())
        Shops.tidy()
        Requests.tidy()
        local now = os.date("*t")
        local at = ("%02d:%02d"):format(now.hour, now.min)
        --@ The first time also catches a server that starts after it
        if People.ready and done ~= now.yday and at >= Config.CleanAt then
            done = now.yday
            CreateThread(clean)
        end
    end
end)

--@ { app, title, text, sound, page, data }. app is one of the phone or of addApp
local function readNotice(value)
    if type(value) ~= "table" then
        return nil
    end
    local text = Text.clean(tostring(value.text or ""), Config.Notices.text, true)
    local title = Text.clean(tostring(value.title or ""), Config.Notices.title)
    if not text or not title or text == "" and title == "" then
        return nil
    end
    return {
        app = Settings.appId(value.app) and value.app or "settings", title = title, text = text,
        silent = value.sound == false or nil, page = type(value.page) == "string" and value.page:sub(1, 40) or nil,
        data = (type(value.data) == "string" and #value.data <= 200 or type(value.data) == "number") and value.data or nil,
    }
end

--@ target: a player id, a list of them, a phone number as text, or -1 for everybody, which does not ask the hook WillNotify.
--@ Players without a phone get nothing
---@return boolean sent
exports("notify", function(target, value)
    local sent = readNotice(value)
    if not sent then
        return false
    end
    if target == -1 then
        TriggerClientEvent("raven_phone:push", -1, "notice", sent)
        return true
    end
    if type(target) == "string" then
        local person = People.ofNumber(Number.clean(target) or "")
        target = person and person.source
    end
    local list = type(target) == "table" and target or { target }
    local any = false
    for i = 1, #list do
        local playerId = tonumber(list[i])
        if playerId and People.known(playerId) and carries(playerId) and RavenHooks.allow("WillNotify", playerId, sent) then
            TriggerClientEvent("raven_phone:push", playerId, "notice", sent)
            any = true
        end
    end
    return any
end)

--@ The character behind a player id, a phone number or an identifier, also when they are not in the game
---@return integer|nil uid
local function uidOf(target)
    if type(target) == "number" then
        local person = People.get(target)
        return person and person.uid
    end
    if type(target) ~= "string" or not People.ready then
        return nil
    end
    local number = Number.clean(target)
    local card = number and Config.DatabaseCards("number", { number })[1]
    return card and card.uid or Config.DatabaseUid(target)
end

--@ A message of a script in the app for messages: value = { from, text }, { from, coords } or { from, picture }. They read it when they
--@ come back if they are not here
---@return boolean sent
exports("message", function(target, value)
    if type(value) ~= "table" then
        return false
    end
    local from = Text.clean(tostring(value.from or ""), 30)
    local kind, body = Chat.TEXT, Text.clean(tostring(value.text or ""), Config.Messages.length, true)
    if value.coords then
        kind = Chat.PLACE
        body = Chat.read(kind, ("%.1f %.1f"):format(tonumber(value.coords.x) or 1e6, tonumber(value.coords.y) or 1e6), Config.Messages)
    elseif value.picture then
        local size = Picture.isName(value.picture) and Config.DatabasePictureSize(nil, value.picture)
        kind, body = Chat.PICTURE, size and body and ("%s %d %d %s"):format(value.picture, size.width, size.height, body) or nil
    end
    local uid = from and from ~= "" and body and body ~= "" and uidOf(target)
    return uid and Chats.write(uid, from, kind, body) or false
end)

--@ Lets one player call a number. options = { hidden }
---@return integer|false id, string|nil why
exports("call", function(playerId, number, options)
    local person = Config.Calls.enable and People.get(tonumber(playerId))
    if not person or barred(person.source) then
        return false, "no_phone"
    end
    return Calls.ASK.dial(person, number, type(options) == "table" and options.hidden == true)
end)

--@ Lets a player call back who a request came from, with every rule of the phone. options = { hidden }
---@param id integer the number of a request they took
---@return integer|false call, string|nil why
exports("callBack", function(playerId, id, options)
    local person = Config.Calls.enable and People.get(tonumber(playerId))
    if not person or barred(person.source) then
        return false, "no_phone"
    end
    return Calls.ASK.back(person, math.tointeger(tonumber(id)), type(options) == "table" and options.hidden == true)
end)

exports("endCall", function(playerId)
    local person = People.known(tonumber(playerId))
    return person ~= nil and person.uid ~= nil and Calls.drop(person.uid, "call_ended")
end)

exports("isInCall", function(playerId)
    return Calls.talking(People.known(tonumber(playerId)))
end)

--@ A number on the icon of an app, 0 takes it away
exports("setBadge", function(playerId, app, count)
    playerId, count = tonumber(playerId), tonumber(count)
    if not playerId or not People.known(playerId) or not Settings.appId(app) or not count then
        return false
    end
    TriggerClientEvent("raven_phone:push", playerId, "badge", app, math.max(0, math.min(999, math.floor(count))))
    return true
end)

--@ A player id, or an identifier of somebody who may not be here. A player who never had a phone gets the number now
---@return string|nil number digits only
exports("getNumber", function(target)
    if type(target) == "number" then
        local person = People.get(target)
        return person and person.number
    end
    return type(target) == "string" and People.ready and Config.DatabaseNumberOf(target) or nil
end)

--@ An export loses what comes after a nil, so it is false for somebody who is not in the game
---@return integer|false|nil playerId, string|nil identifier Also there when they are not in the game
exports("getPlayer", function(value)
    local number = Number.clean(value)
    if not number then
        return nil
    end
    local person = People.ofNumber(number)
    if person then
        return person.source, person.identifier
    end
    local identifier = People.ready and Config.DatabaseWho(number)
    if identifier then
        return false, identifier
    end
end)

exports("setNumber", function(target, number)
    return People.setNumber(target, number)
end)

exports("hasPhone", function(playerId)
    return carries(tonumber(playerId)) ~= nil
end)

exports("isOpen", function(playerId)
    local person = People.known(tonumber(playerId))
    return person ~= nil and person.open == true
end)

exports("close", function(playerId)
    local person = People.known(tonumber(playerId))
    if not person or not person.open then
        return false
    end
    put(person)
    TriggerClientEvent("raven_phone:open", person.source, false)
    return true
end)

exports("formatNumber", function(number)
    return Number.show(Number.clean(number) or "", Config.Number.pattern)
end)

exports("addApp", function(def)
    return ServerApps.add(def, GetInvokingResource() or GetCurrentResourceName())
end)

exports("removeApp", function(id)
    return ServerApps.remove(id, GetInvokingResource() or GetCurrentResourceName())
end)

--@ Shows a page of an app again when the player looks at it. name = nil is any page
exports("refreshApp", function(playerId, id, name)
    playerId = tonumber(playerId)
    if not playerId or not ServerApps.has(id) then
        return false
    end
    TriggerClientEvent("raven_phone:push", playerId, "refresh", id, name)
    return true
end)

--@ For the staff, whoever the picture belongs to
exports("removePicture", function(name, by)
    return People.ready and Pictures.remove(nil, name, by or GetInvokingResource() or "script")
end)

--@ For the staff: a post of the world chat with everything below it, or a story. The number is in the log of a report
local function removePost(id, by)
    return Feed.remove(id, by) or Stories.remove(id, by)
end
exports("removePost", function(id, by)
    return People.ready and removePost(id, by or GetInvokingResource() or "script")
end)

--@ Pins a shop for a player, with every rule of the phone: value = { coords, name, account, price, hours }, price = nil when it is typed
---@return integer|false id, string|nil why
exports("addShop", function(playerId, value)
    local person = Shops.enabled() and People.get(tonumber(playerId))
    local at = type(value) == "table" and value.coords
    if not person or not at then
        return false, "failed"
    end
    if person.named == nil and not boot(person) then
        return false, "failed"
    end
    local row, why = Shops.ASK.put(person, at.x, at.y, at.z, value.name, tostring(value.account), value.price or false, value.hours)
    return row and row[1] or false, why
end)

--@ Sends an open bill of a player to somebody who can pay it for them, to the number of a chat or a phone number as text
---@return integer|false chat, string|nil why
exports("sendBill", function(playerId, bill, chat)
    local person = Billing.enabled() and Billing.ASK.send and People.get(tonumber(playerId))
    if not person then
        return false, "failed"
    end
    local value, why = Billing.ASK.send(person, chat, bill)
    return value and value[1] or false, why
end)

--@ Open requests to the services: { { id, service, state = "waiting" or "taken", playerId, name, number, coords, taker, at }, ... }
---@param service string|nil only the ones of this name in Config.Services
exports("getRequests", function(service)
    return Requests.all(service)
end)

--@ Writes to a service for a player, with every rule of the phone
---@return boolean sent, string|nil why
exports("openRequest", function(playerId, service, text)
    local number = Requests.enabled() and Requests.numberOf(service)
    local person = number and People.get(tonumber(playerId))
    if not person then
        return false, "failed"
    end
    local sent, why = Chats.ASK.send(person, number, Chat.TEXT, text)
    return sent ~= false, why
end)

---@param run string
local function worker(run)
    return function(playerId, id, ...)
        local person = Requests.enabled() and People.get(tonumber(playerId))
        if not person or barred(person.source) then
            return false, "no_phone"
        end
        local done, why = Requests.ASK[run](person, math.tointeger(tonumber(id)), ...)
        return done ~= false, why
    end
end

--@ (playerId, id) as if the player had done it on their phone. Each returns boolean done, string|nil why
exports("takeRequest", worker("take"))
exports("giveBackRequest", worker("give"))

--@ Ends a request, whoever took it. A case of a job script is not closed by this
---@return boolean closed
exports("closeRequest", function(id)
    return Requests.finish(id)
end)

--@ The work notifications a player chose, for the rows of keys: { [key] = { bits, quiet } }. bits is 1 off, 2 no sound, 4 no vibration and
--@ 8 no banner, quiet the os.time until when everything is off, 0 is not at all
---@param keys string[] { "down", "case:rob" }
---@return table<string, table>
exports("getWork", function(playerId, keys)
    local person = People.known(tonumber(playerId))
    return person and Notices.enabled() and Notices.public(person, keys) or {}
end)

--@ Shops there are right now, of one player or all: { { id, uid, account, name, price, coords, till }, ... }
exports("getShops", function(playerId)
    return Shops.list(playerId ~= nil and (tonumber(playerId) or 0) or nil)
end)

exports("removeShop", function(id, by)
    return Shops.enabled() and Shops.remove(id, by or GetInvokingResource() or "script")
end)

--@ Without a number the one the member of the staff stands at
RegisterCommand("phoneshop", function(source, args)
    local id = args[2] or source > 0 and Shops.at(source) or nil
    if args[1] ~= "remove" or not id and source <= 0 then
        return Console.reply("phoneshop remove <number of the shop>")
    end
    local done = Shops.enabled() and Shops.remove(id, source > 0 and Config.FrameworkIdentifier(source) or "console")
    if source > 0 then
        return Config.FrameworkNotify(source, done and "shop_removed" or "shop_gone", done and "success" or "error")
    end
    Console.reply(done and "the shop is gone" or "there is no such shop")
end, true)

RegisterCommand("phonepost", function(source, args)
    if args[1] ~= "remove" or not tonumber(args[2]) then
        return Console.reply("phonepost remove <number of the post>")
    end
    local done = removePost(args[2], source > 0 and Config.FrameworkIdentifier(source) or "console")
    if source > 0 then
        return Config.FrameworkNotify(source, done and "post_removed" or "post_gone", done and "success" or "error")
    end
    Console.reply(done and "the post is gone" or "there is no such post")
end, true)

RegisterCommand("phonepicture", function(source, args)
    if args[1] ~= "remove" or not Picture.isName(args[2]) then
        return Console.reply("phonepicture remove <name of the picture, 12 letters>")
    end
    local by = source > 0 and Config.FrameworkIdentifier(source) or "console"
    local done = Pictures.remove(nil, args[2], by)
    if source > 0 then
        return Config.FrameworkNotify(source, done and "picture_removed" or "picture_gone", done and "success" or "error")
    end
    Console.reply(done and "the picture is gone" or "there is no such picture")
end, true)

RegisterCommand("phonenumber", function(source, args)
    local playerId = tonumber(args[1])
    local ok, why = false, "bad"
    if playerId and args[2] then
        ok, why = People.setNumber(playerId, args[2])
    end
    if source > 0 then
        return Config.FrameworkNotify(source, ok and "number_set" or why == "taken" and "number_taken" or "number_usage", ok and "success" or "error")
    end
    Console.reply(ok and "the number was changed" or why == "taken" and "somebody has this number" or "phonenumber <player id> <number>")
end, true)
