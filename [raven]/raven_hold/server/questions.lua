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
    TriggerClientEvent("raven_hold:question", targetId, question.id, pose.index, RavenHooks.ask("Name", me.name, playerId, me))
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
function Questions.drop(playerId)
    local question = book.question(playerId)
    if question then
        close(question, question.to == playerId and "no_answer" or nil)
    end
end
