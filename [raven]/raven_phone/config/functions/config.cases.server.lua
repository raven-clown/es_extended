--@ The scripts that keep cases for a service, so a request on the phone and a case there are the same thing: raven_police and raven_ambulance.
--@ Change this file for another one. A service without an entry here, or one whose script does not run, keeps its requests on the phone alone

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
---@param ... any what the export gets
---@return boolean answered false when it does not run, has no such export or took too long
---@return any ... what it answered
local function call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return false
    end
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(answer)
        if not over then
            over = true
            waiting:resolve(answer)
        end
    end
    Citizen.CreateThreadNow(function()
        finish(table.pack(pcall(function()
            return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    if answer[1] ~= true then
        return false
    end
    return table.unpack(answer, 1, answer.n)
end

--@ What raven_ambulance answers, in the words below
local MEDICS <const> = { case_gone = "gone", have_case = "busy", case_asked = "asked", not_turn = "asked" }

--@ { [name of the service in config.calls.lua] = { resource, open, take, leave, close } }. The reasons take and close give:
--@   "gone"   there is no such case any more
--@   "busy"   they have another one
--@   "asked"  somebody else is being asked for it
--@   Anything else is only refused
Config.Cases = {
    police = {
        resource = "raven_police",
        --@ The same ref again has to answer with the same case
        ---@param request table { ref, playerId, name, phone, coords, bucket }
        ---@return integer|nil case its number
        ---@return integer[]|nil crew the player ids of who goes there already
        ---@return string[]|nil ends how it can end, the player chooses one. The texts are in config.locale.lua as desk_end_<name>, nil asks nothing
        ---@return table|nil seen { key, players }: who sees this new case on the screen already, unless they turned off that row of the work notifications. The phone stays quiet for them
        open = function(request)
            local answered, case, crew, ends, seen = call("raven_police", "openService", "police", request)
            return answered and case or nil, answered and crew or nil, ends, seen
        end,
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who takes it
        ---@return boolean taken
        ---@return string|nil why
        take = function(case, playerId)
            local answered, ok, why = call("raven_police", "takeCase", playerId, case)
            return answered and (ok or why == "on_it"), (not answered or why == "case_gone") and "gone" or why == "have_case" and "busy" or why
        end,
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who does not go there any more
        leave = function(case, playerId)
            call("raven_police", "leaveCase", playerId, case)
        end,
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who closes it
        ---@param how string|nil one of the ends
        ---@return boolean closed
        ---@return string|nil why
        close = function(case, playerId, how)
            local answered, ok, why = call("raven_police", "finishCase", playerId, case, how)
            return answered and ok, (not answered or why == "case_gone") and "gone" or why
        end,
    },
    ambulance = {
        resource = "raven_ambulance",
        --@ Somebody who is down has a case of their own, it answers with that one
        ---@param request table { ref, playerId, name, phone, coords, bucket }
        ---@return integer|nil case its number
        ---@return integer[]|nil crew the player ids of who goes there already
        open = function(request)
            local answered, case, crew = call("raven_ambulance", "openService", request)
            return answered and case or nil, answered and crew or nil
        end,
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who takes it
        ---@return boolean taken
        ---@return string|nil why
        take = function(case, playerId)
            local answered, ok, why = call("raven_ambulance", "acceptCase", playerId, case)
            return answered and (ok or why == "on_it"), not answered and "gone" or MEDICS[why] or why
        end,
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who does not go there any more
        leave = function(case, playerId)
            call("raven_ambulance", "leaveCase", playerId, case)
        end,
        --@ Somebody who is down stays a case until they are up
        ---@param case integer the number of the case
        ---@param playerId integer the server id of who closes it
        ---@return boolean closed
        close = function(case, playerId)
            call("raven_ambulance", "closeCase", case, playerId)
            return true
        end,
    },
}

--@ Tells the phone what happens to the cases over there
---@param run fun(service: string, what: string, case: integer|nil, playerId: integer|nil) what is
--@   "taken"    playerId goes there, also when others do already
--@   "left"     playerId does not go to their case any more, case can be nil
--@   "closed"   it is over
--@   "expired"  nobody took it in time. The request waits on without a case
--@   "ready"    the script started and knows no cases yet
--@   "stopped"  the script is gone with all its cases
function Config.CasesWatch(run)
    AddEventHandler("raven_police:caseTaken", function(case, playerId)
        run("police", "taken", case.id, playerId)
    end)
    AddEventHandler("raven_police:caseLeft", function(case, playerId)
        run("police", "left", case.id, playerId)
    end)
    AddEventHandler("raven_police:caseClosed", function(case)
        run("police", case.result == "expired" and "expired" or "closed", case.id)
    end)
    AddEventHandler("raven_police:ready", function()
        run("police", "ready")
    end)
    AddEventHandler("raven_ambulance:taken", function(playerId, case)
        for _, patient in ipairs(case.patients) do
            run("ambulance", "taken", patient.id, playerId)
        end
    end)
    AddEventHandler("raven_ambulance:released", function(playerId)
        run("ambulance", "left", nil, playerId)
    end)
    AddEventHandler("raven_ambulance:closed", function(case)
        run("ambulance", case.how == "nobody" and "expired" or "closed", case.id)
    end)
    AddEventHandler("raven_ambulance:ready", function()
        run("ambulance", "ready")
    end)
    AddEventHandler("onResourceStop", function(name)
        for service, way in pairs(Config.Cases) do
            if way.resource == name then
                run(service, "stopped")
            end
        end
    end)
end
