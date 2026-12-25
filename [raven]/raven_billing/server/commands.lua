--@ /adminbill, /cancelbill and /judgebill, see Config.Admin. The console can use them too

local Debtors, Cancel, Court, Write, Issue, People = BillDebtors, BillCancel, BillCourt, BillWrite, BillIssue, BillPeople
local book <const> = Debtors.book
local LIST_MOST <const> = 10

local function register(name, run)
    if type(name) ~= "string" or name == "" then
        return
    end
    RegisterCommand(name, function(playerId, args)
        local function say(key, kind, ...)
            if playerId == 0 then
                local text = Config.Locale[key] or key
                return Console.reply("%s", select("#", ...) > 0 and text:format(...) or text)
            end
            Config.FrameworkNotify(playerId, key, kind, ...)
        end
        CreateThread(function()
            local ok, problem = pcall(function()
                if not Debtors.ready() then
                    return say("not_ready", "error")
                end
                local player = playerId > 0 and Config.FrameworkPlayer(playerId) or nil
                --@ Only once it is known that they may do it, it asks the database
                local function me()
                    local person = player and People.here(player) or nil
                    return {
                        playerId = playerId > 0 and playerId or nil, person = person,
                        name = person and ("%s, %s"):format(person.name, person.identifier) or playerId > 0 and GetPlayerName(playerId) or "console",
                    }
                end
                run(say, me, args, playerId == 0 or IsPlayerAceAllowed(playerId, "command." .. name), player)
            end)
            if not ok then
                Console.error("commands", "%s: %s", name, tostring(problem))
                say("database", "error")
            end
        end)
    end, false)
end

--@ A player id or an identifier
local function personOf(value)
    local id = math.tointeger(tonumber(value))
    local player = id and Config.FrameworkPlayer(id)
    if player then
        return People.here(player)
    end
    return not id and type(value) == "string" and value ~= "" and People.find(value) or nil
end

if book.features.admin and type(Config.Admin) == "table" then
    register(Config.Admin.create, function(say, me, args, staff)
        if not staff then
            return say("no_access", "error")
        end
        local who = me()
        local person, amount = personOf(args[1]), math.tointeger(tonumber(args[2]))
        if not person or not amount then
            return say("admin_usage", "error", Config.Admin.create)
        end
        local reason = table.concat(args, " ", 3)
        local ok, answer = Write.create(person, { kind = "admin", amount = amount, reason = reason ~= "" and reason or Config.Locale.admin_reason }, who)
        if not ok then
            return say(answer, "error")
        end
        Console.staff("bills", "%s wrote bill %d over %s%d for %s", who.name, answer, Config.Currency, amount, person.identifier)
        say("admin_done", "success", answer)
    end)
end

if type(Config.Admin) == "table" then
    register(Config.Admin.cancel, function(say, me, args, staff, player)
        local agency = not staff and player and player.job and book.agency(player.job) or nil
        if not staff and (not agency or not Issue.reaches(agency.cancel, player.grade) or agency.duty and not player.duty) then
            return say("no_access", "error")
        end
        local id = math.tointeger(tonumber((tostring(args[1] or ""):gsub("^#", ""))))
        local bill = id and id > 0 and id < 4294967296 and Config.DatabaseBill(id) or nil
        local who = me()
        who.fair = agency ~= nil
        if bill and agency then
            if bill.agency ~= agency.name then
                return say("not_your_agency", "error")
            end
            if bill.uid == who.person.uid then
                Config.FrameworkFlag(who.playerId, ("tried to cancel their own bill %d"):format(id))
                return say("not_yourself", "error")
            end
        end
        if not bill then
            return say("cancel_usage", "error", Config.Admin.cancel)
        end
        local ok, answer = Cancel.run(id, table.concat(args, " ", 2), who)
        if not ok then
            return say(answer, answer == "cancel_waits" and "info" or "error")
        end
        Console.staff("bills", "%s cancelled bill %d, %s%d go back to the player", who.name, id, Config.Currency, answer)
        say("cancel_done", "success", id)
    end)

    --@ Also with the feature turned off, for disputes that are still there
    register(Config.Admin.judge, function(say, me, args, staff)
        if not staff then
            return say("no_access", "error")
        end
        if not args[1] then
            local list = Config.DatabaseDisputes(nil, LIST_MOST)
            for _, bill in ipairs(list) do
                say("judge_list", "info", bill.id, bill.amount, bill.name, bill.text)
            end
            return #list == 0 and say("judge_none", "info")
        end
        local id, word = math.tointeger(tonumber((args[1]:gsub("^#", "")))), args[2]
        local amount = math.tointeger(tonumber(word))
        local verdict = amount and "lower" or (word == "keep" or word == "cancel") and word
        if not id or id < 1 or id > 4294967295 or not verdict then
            return say("judge_usage", "error", Config.Admin.judge)
        end
        local who = me()
        who.staff = true
        local ok, answer = Court.judge(id, verdict, amount, table.concat(args, " ", 3), who)
        if not ok then
            return say(answer, answer == "cancel_waits" and "info" or "error")
        end
        Console.staff("bills", "%s decided about bill %d: %s, %s%d go back to the player", who.name, id, verdict == "lower" and verdict .. " to " .. amount or verdict, Config.Currency, answer)
        say("judge_done", "success", id)
    end)
end
