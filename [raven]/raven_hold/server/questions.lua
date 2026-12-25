--@ Asking a living player whether they want to be carried

HoldQuestions = {}

local Questions, Setup = HoldQuestions, HoldSetup
local book <const>, living <const> = Setup.book, Setup.features.living

--@ An answer that was on its way when the time ran out still counts
local LATE <const> = 500

--@ Ends a question. Who was asked stops seeing it
---@param why string|nil What the one who asked reads
local function close(question, why)
    if not book.close(question) then
        return
    end
    TriggerClientEvent("raven_hold:question", question.to)
    if why then
        Config.FrameworkNotify(question.from, why, "error")
    end
end

---@param me table What Config.FrameworkPerson returned for who asks
---@return boolean asked
---@return string why
function Questions.ask(playerId, targetId, pose, me)
    local now = GetGameTimer()
    if book.question(playerId) then
        return false, "wait"
    elseif book.question(targetId) then
        return false, "target_asked"
    elseif book.rests(playerId, targetId, now) then
        return false, "wait"
    end
    local time = math.floor(living.seconds * 1000) + LATE
    local question = book.ask(playerId, targetId, pose, now + time)
    --@ Counts from the question on, so nobody is asked again and again whatever becomes of it
    book.rest(playerId, targetId, now + time + living.again * 1000)
    local name = RavenHooks.ask("Name", me.name, playerId, me)
    --@ The hook may have waited, and one of them left or was forbidden to take part
    if book.question(targetId) ~= question then
        return false, "gone"
    end
    TriggerClientEvent("raven_hold:question", targetId, question.id, pose.index, name)
    SetTimeout(time, function()
        close(question, "no_answer")
    end)
    return true, "asked"
end

--@ Only who was asked can answer, only the question that is open, and everything is looked at again
---@param yes boolean
function Questions.answer(playerId, id, yes)
    local question = book.question(playerId)
    if not question or question.to ~= playerId or question.id ~= id or GetGameTimer() > question.till then
        return
    end
    if yes ~= true then
        return close(question, "refused")
    end
    close(question)
    local done, why = HoldDesk.start(question.from, playerId, question.pose, { agreed = true })
    if not done then
        Config.FrameworkNotify(question.from, why, "error")
        Config.FrameworkNotify(playerId, "not_here", "error")
    end
end

--@ The player leaves, or is carried or carries now
---@param why string|nil What the one who asked reads, whichever side the player is on
function Questions.drop(playerId, why)
    local question = book.question(playerId)
    if question then
        close(question, why or question.to == playerId and "no_answer" or nil)
    end
end
