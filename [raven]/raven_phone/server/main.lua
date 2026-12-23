local People, Pictures, ServerApps = PhonePeople, PhonePictures, PhoneServerApps
local Text, Number, Settings, Picture = PhoneText, PhoneNumber, PhoneSettings, PhonePicture
local notice = RavenNotice.new(Config.Locale)
local LIMITS <const> = Config.Limits

local items = {}
for i, model in ipairs(Config.Models) do
    items[i] = model.item
end

--@ The place of the phone in Config.Models the player carries, or nil
local function carries(playerId, wanted)
    if not Config.NeedItem then
        return wanted and Config.Models[wanted] and wanted or 1
    end
    local counts = Config.FrameworkCounts(playerId, items)
    if wanted and Config.Models[wanted] and (counts[items[wanted]] or 0) > 0 then
        return wanted
    end
    for i = 1, #items do
        if (counts[items[i]] or 0) > 0 then
            return i
        end
    end
end

--@ Why the player can not use a phone now, or nil
---@return string|nil why, integer|nil model
local function barred(playerId, wanted)
    local model = carries(playerId, wanted)
    if not model then
        return "no_phone"
    end
    if not Config.WhileDead and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    return nil, model
end

--@ What others see in the hand: the model, and 16 more with the light on. nil is nothing
local function hold(person, model, light)
    local value = model and model + (light and 16 or 0) or nil
    if person.held ~= value then
        person.held = value
        Player(person.source).state:set("raven_phone", value, true)
    end
end

local function put(person)
    if person.open or person.held then
        person.open = nil
        hold(person, nil)
        RavenHooks.run("Closed", person.source)
    end
end

--@ A reason of a hook can be a text of its own
local function code(why)
    return why and (notice.id(why) or why) or nil
end

--@ Everything for the first look. Later only what changes is sent
local function boot(person)
    local row = Config.DatabaseOpen(person.uid, os.time())
    if not row then
        return nil
    end
    local ok, saved = pcall(json.decode, row.settings or "")
    person.name, person.about, person.picture, person.named = row.name, row.about, row.picture, tonumber(row.named) or 0
    person.codeSize = tonumber(row.code_size) or 0
    return {
        number = person.number,
        name = row.name or Text.clean(Config.FrameworkName(person.source) or "", LIMITS.profileName) or "",
        about = row.about,
        picture = row.picture,
        named = person.named > 0 and person.named or nil,
        code = person.codeSize > 0 and person.codeSize or nil,
        settings = Settings.clean(ok and saved or nil, Config),
        apps = ServerApps.list(),
        now = os.time(),
    }
end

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
    local saved = json.encode(Settings.clean(raw, Config))
    if #saved > Settings.MOST then
        return false, "settings_big"
    end
    Config.DatabaseSettings(person.uid, saved)
    return true
end

function SELF.profile(person, name, about, picture)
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
    if before ~= name then
        Config.FrameworkLog("Profile changed", ("%s to %s"):format(before or "?", name), person.identifier, nil, { before = before, after = name })
    end
    return named
end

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

local function isCode(value)
    return type(value) == "string" and (#value == 4 or #value == 6) and value:find("^%d+$") ~= nil
end

--@ Wrong tries end after a while, for changing the passcode as well as for the lock screen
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
function SELF.unlock(person, value)
    return { checkCode(person, value) }
end

function SELF.passcode(person, old, new)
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
end

function SELF.wipe(person, value)
    local right, wait = checkCode(person, value)
    if not right then
        return false, wait > 0 and "code_wait" or "code_wrong"
    end
    local rows = Config.DatabaseWipe(person.uid)
    if not rows then
        return false, "failed"
    end
    Pictures.wiped(rows)
    person.codeSize = 0
    return boot(person)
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

function PICTURE.ticket(person, bytes, small)
    local key, why = Pictures.ticket(person, bytes, small)
    return key or false, why
end

function PICTURE.drop(person, name)
    if not Pictures.remove(person.uid, name) then
        return false, "picture_gone"
    end
    if person.picture == name then
        person.picture = nil
    end
    return true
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
            local ok, value, reason = pcall(function()
                --@ The name and the passcode have to be known here before anything asks for them
                if person.named == nil and not boot(person) then
                    return false, "failed"
                end
                return table_[what](person, table.unpack(args, 1, args.n))
            end)
            if not ok then
                Console.error("phone", "%s of %s failed: %s", what, person.identifier, tostring(value))
                value, reason = false, "failed"
            end
            TriggerClientEvent("raven_phone:answer", playerId, id, value, code(reason))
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
Config.FrameworkEvent("raven_phone:picture", Config.Rates.picture, { args = 4, string = 1000 }, Config.WhileDead, answering(PICTURE))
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
    if person and person.held then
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
    local ok, err = pcall(Config.DatabaseCreate)
    if not ok then
        return Console.error("database", "the tables of raven_phone could not be made: %s", tostring(err))
    end
    for _, playerId in ipairs(GetPlayers()) do
        People.add(tonumber(playerId))
    end
    People.start()
    Console.loaded(#Config.Apps, "apps")
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    for _, playerId in ipairs(GetPlayers()) do
        local person = People.known(tonumber(playerId))
        if person and person.held then
            Player(person.source).state:set("raven_phone", nil, true)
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

--@ target: a player id, a list of them, a phone number as text, or -1 for everybody. Players without a phone get nothing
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
