PhonePlans = {}

--@ The calendar. One look at the database a few times a minute finds every reminder that is due, players ask for nothing

local Plans, Plan, Chat = PhonePlans, PhonePlan, PhoneChat
local Chats, People, Outbox, Text = PhoneChats, PhonePeople, PhoneOutbox, PhoneText
local P <const> = Config.Plans
local LOOK_MS <const> = 15000
local AT_ONCE <const> = 200
--@ A reminder that is older than this goes out only while the appointment is still ahead
local LATE <const> = 600
local YEAR <const> = 366 * 86400

local REMIND <const> = {}
for _, minutes in ipairs(P.remind) do
    REMIND[minutes] = true
end

--@ The database gives large numbers back with a fraction
local function read(row)
    if row then
        for _, key in ipairs({ "id", "owner", "chat", "at", "remind", "again", "zone", "due" }) do
            row[key] = row[key] and math.tointeger(tonumber(row[key]))
        end
    end
    return row
end

local function show(p)
    return { p.id, p.owner, p.chat ~= 0 and p.chat or false, p.title, p.note, p.at, p.remind, p.again, p.zone }
end

--@ An appointment this player may change: their own, and in a group everything when they lead it
local function own(person, id)
    local plan = Chat.isId(id) and read(Config.DatabasePlan(id))
    if not plan then
        return nil, "plan_gone"
    end
    if plan.chat == 0 then
        return plan.owner == person.uid and plan or nil, "plan_gone"
    end
    local room, me = Chats.enter(person, plan.chat)
    if not room then
        return nil, "plan_gone"
    end
    if plan.owner ~= person.uid and (room.kind ~= Chat.GROUP or me.role ~= 1) then
        return nil, "plan_other"
    end
    local open, why = Chats.shape(person, plan.chat, true)
    return open and plan or nil, why, open
end

local ASK = {}
Plans.ASK = ASK

function ASK.list(person)
    local out = {}
    for i, row in ipairs(Config.DatabasePlans(person.uid, os.time() - 62 * 86400, 600) or {}) do
        out[i] = show(read(row))
    end
    return out
end

---@param id integer|false false makes a new one
---@param chat integer|false The chat a new one is for
---@param at integer Seconds since 1970
---@param remind integer Minutes before
---@param again integer Plan.ONCE to Plan.YEAR
---@param zone integer Minutes the player is ahead of UTC
function ASK.save(person, id, chat, title, note, at, remind, again, zone)
    local now = os.time()
    title, note = Text.clean(title, P.title), Text.clean(note or "", P.note, true)
    if not title or title == "" or not note then
        return false, "plan_title"
    end
    if math.type(at) ~= "integer" or at < now - YEAR or at > now + 5 * YEAR or not REMIND[remind] or math.type(again) ~= "integer" or again < 0 or again > 4
        or math.type(zone) ~= "integer" or zone < -840 or zone > 840 then
        return false, "plan_time"
    end
    local before, room, why
    if id then
        before, why, room = own(person, id)
        if not before then
            return false, why
        end
    elseif chat then
        if not Config.Features.plans then
            return false, "plan_gone"
        end
        room, why = Chats.shape(person, chat, true)
        if not room then
            return false, why
        end
        if Outbox.full() then
            return false, "chat_full"
        end
    end
    if not before and Config.DatabaseCountPlans(room and room.id or 0, not room and person.uid or nil) >= (room and P.room or P.most) then
        return false, "plans_full"
    end
    if room then
        local allowed, reason = RavenHooks.allow("WillSend", person.source, { chat = room.id, kind = Chat.DATE, text = title .. "\n" .. note, group = room.kind == Chat.GROUP })
        if not allowed then
            return false, reason or "chat_bad"
        end
    end
    local plan = {
        id = before and before.id or Outbox.id(GetGameTimer()), owner = before and before.owner or person.uid, chat = room and room.id or 0,
        title = title, note = note, at = at, remind = remind, again = again, zone = zone,
    }
    plan.due = Plan.due(plan, now)
    Config.DatabaseSavePlan(plan)
    if room and room.members[person.uid] then
        if not before then
            Chats.post(room, person.uid, Chat.DATE, ("%d %d %s"):format(plan.id, at, title))
        elseif before.at ~= at or before.title ~= title or before.again ~= again then
            Chats.event(room, person.uid, "plan " .. title)
        end
    end
    return show(plan)
end

function ASK.drop(person, id)
    local plan, why, room = own(person, id)
    if not plan then
        return false, why
    end
    Config.DatabaseDropPlan(id)
    if room then
        Chats.event(room, person.uid, "unplan " .. plan.title)
    end
    return true
end

local function remind(plan)
    local at = plan.due + plan.remind * 60
    local now = os.time()
    if now - plan.due > LATE and now >= at then
        return
    end
    if plan.chat == 0 then
        return Chats.push(plan.owner, "plan", plan.id, plan.title, at, false)
    end
    for uid in pairs(Chats.members(plan.chat)) do
        Chats.push(uid, "plan", plan.id, plan.title, at, plan.chat)
    end
end

function Plans.look()
    repeat
        local rows = Config.DatabaseDuePlans(os.time(), AT_ONCE) or {}
        for _, row in ipairs(rows) do
            local plan = read(row)
            --@ Written down first: a mistake after this loses one reminder and does not send it for ever
            --@ Nothing changed when somebody moved the appointment meanwhile, it comes again at its new time
            local changed = Config.DatabasePlanDue(plan.id, plan.due, Plan.due(plan, math.max(os.time(), plan.due)))
            if (changed or 0) > 0 then
                remind(plan)
            end
        end
    until #rows < AT_ONCE
end

CreateThread(function()
    local failed = false
    while true do
        Wait(LOOK_MS)
        if People.ready then
            local ok, err = pcall(Plans.look)
            if not ok and not failed then
                Console.error("database", "reminders could not be read: %s", tostring(err))
            end
            failed = not ok
        end
    end
end)

return Plans
