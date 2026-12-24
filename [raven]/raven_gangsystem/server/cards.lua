GangCards = {}

--@ Items and the job members have while they are in a gang. What somebody holds is written down, so it is taken back later when they
--@ were away, and leaving and coming back never gives it twice

local Cards = GangCards
local State, Kinds = GangState, GangKinds
local book = State.book

local function wanted(identifier)
    local items, jobs = {}, {}
    for _, member in ipairs(book:of(identifier)) do
        local gang = book.gangs[member.gang]
        local kind = State.kind(gang)
        local tier = Kinds.tier(kind, gang.tier)
        if State.on("cards", gang) then
            for item, count in pairs(tier.cards or kind.cards or {}) do
                items[item] = (items[item] or 0) + count
            end
        end
        if State.on("job", gang) and (tier.job or kind.job) then
            jobs[#jobs + 1] = tier.job or kind.job
        end
    end
    return items, jobs[1]
end

--@ Every job a type gives, so it can be taken from somebody who is not in one any more
local given = {}
for _, kind in ipairs(State.kinds.list) do
    if kind.job then
        given[kind.job.name] = kind.job
    end
    for _, tier in ipairs(kind.tiers) do
        if tier.job then
            given[tier.job.name] = tier.job
        end
    end
end

local busy = {}

local function settle(person)
    local items, job = wanted(person.identifier)
    --@ While the database answers they can change to another character, which must not get any of this. The rest follows when the
    --@ first one is back
    local function away()
        return State.personOf(person.identifier) ~= person
    end
    if State.on("cards") then
        local held = Config.DatabaseCards(person.identifier)
        for item, count in pairs(held) do
            if away() then
                return
            end
            local over = count - (items[item] or 0)
            if over > 0 then
                local taken = Config.FrameworkTake(person.source, item, over, "gang left")
                if taken > 0 then
                    Config.DatabaseSetCard(person.identifier, item, count - taken)
                end
            end
        end
        for item, count in pairs(items) do
            if away() then
                return
            end
            local missing = count - (held[item] or 0)
            if missing > 0 then
                local added = Config.FrameworkGive(person.source, item, missing, "gang joined")
                if added > 0 then
                    Config.DatabaseSetCard(person.identifier, item, (held[item] or 0) + added)
                end
            end
        end
    end
    if State.on("job") and not away() then
        local now, grade = Config.FrameworkJob(person.source)
        if job and (now ~= job.name or grade ~= job.grade) then
            if not Config.FrameworkSetJob(person.source, job.name, job.grade) then
                Console.warning("jobs", "the job %s with grade %d of config/types does not exist", job.name, job.grade)
            end
        elseif not job and now and given[now] then
            Config.FrameworkSetJob(person.source, given[now].leave, 0)
        end
    end
end

--@ After somebody joined, left, came online or the tier changed. Offline players are looked at when they come
function Cards.settle(identifier)
    if not State.on("cards") and not State.on("job") then
        return
    end
    CreateThread(function()
        if busy[identifier] then
            busy[identifier] = "again"
            return
        end
        repeat
            busy[identifier] = true
            local person = State.personOf(identifier)
            if person then
                local ok, err = pcall(settle, person)
                if not ok then
                    Console.error("cards", "the items of %s could not be settled: %s", identifier, tostring(err))
                    busy[identifier] = nil
                    return
                end
            end
        until busy[identifier] ~= "again"
        busy[identifier] = nil
    end)
end

return Cards
