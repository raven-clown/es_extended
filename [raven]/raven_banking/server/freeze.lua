BankFreeze = {}

--@ A frozen account still gets money, but nothing leaves it through the bank

local Freeze, Desk, Accounts, Members, Locks = BankFreeze, BankDesk, BankAccounts, BankMembers, BankLocks
local book <const> = Accounts.book
local REASON_MOST <const> = 120

---@param account table
---@param reason string|false false lets the money go again
---@param uid integer|nil Who did it
---@param who string For the log
---@param playerId integer|nil
---@return boolean ok, string|nil why
function Freeze.set(account, reason, uid, who, playerId)
    if not book.features.freeze then
        return false, "not_here"
    end
    local was = account.frozen > 0
    if not reason and not was then
        return false, "not_frozen"
    end
    reason = reason and (BankWire.text(reason, REASON_MOST) or "") or nil
    local at = reason and os.time() or 0
    --@ Whoever is taking something out right now is finished before this answers
    Locks.run({ "account:" .. account.id }, function()
        Config.DatabaseFreeze(account.id, at, reason)
        Desk.frozen(account, at, reason or "")
    end)
    Members.log(account, reason and "frozen" or "thawed", uid, nil, nil, reason)
    Config.FrameworkLog("Account frozen", ("%s: %s"):format(who, reason and "frozen" or "not frozen any more"), playerId, {
        { name = "Account", value = BankNumber.show(account.number, Config.NumberFormat) },
        { name = "Owner", value = account.owner },
        { name = "Reason", value = reason and reason ~= "" and reason or "-" },
    }, { account = account.number, owner = account.owner })
    for _, bossId in ipairs(Members.bosses(account)) do
        Config.FrameworkNotify(bossId, reason and "frozen_now" or "thawed_now", reason and "error" or "success", account.name ~= "" and account.name or book.kind(account.kind).label)
    end
    Desk.touched(account.id)
    return true
end

local function mayUse(playerId, name)
    if playerId == 0 or IsPlayerAceAllowed(playerId, "command." .. name) then
        return true
    end
    local player = Config.FrameworkPlayer(playerId)
    return player ~= nil and type(Config.Freeze.jobs) == "table" and next(Config.Freeze.jobs) ~= nil and RavenThings.jobOk(Config.Freeze.jobs, player.job, player.grade)
        and (Config.Freeze.duty == false or player.duty ~= false)
end

--@ The number of an account, or the id of a player for their main account
local function accountOf(value)
    local number = BankNumber.read(value)
    if number then
        return Accounts.find(number)
    end
    local id = math.tointeger(tonumber(value))
    local member = id and Desk.member(id)
    return member and Accounts.find(member.main.number) or nil
end

local function register(name, on)
    if type(name) ~= "string" or name == "" then
        return
    end
    RegisterCommand(name, function(playerId, args)
        local function say(key, kind, ...)
            if playerId == 0 then
                return Console.reply("%s", select("#", ...) > 0 and Config.Locale[key]:format(...) or Config.Locale[key])
            end
            Config.FrameworkNotify(playerId, key, kind, ...)
        end
        if not mayUse(playerId, name) then
            return say("no_access", "error")
        end
        CreateThread(function()
            local ok, problem = pcall(function()
                local account = Desk.ready() and accountOf(args[1])
                if not account or not book.kind(account.kind) then
                    return say("freeze_who", "error", name)
                end
                local member = playerId > 0 and Desk.member(playerId)
                local who = member and ("%s, %s"):format(member.person.name, member.person.identifier) or playerId > 0 and GetPlayerName(playerId) or "console"
                local done, why = Freeze.set(account, on and table.concat(args, " ", 2), member and member.person.uid or nil, who, playerId > 0 and playerId or nil)
                if not done then
                    return say(why, "error")
                end
                Console.staff("freeze", "%s: account %s of %s is %s", who, tostring(account.number), account.owner, on and "frozen" or "not frozen any more")
                say(on and "freeze_done" or "unfreeze_done", "success")
            end)
            if not ok then
                Console.error("freeze", "%s", tostring(problem))
                say("database", "error")
            end
        end)
    end, false)
end

if book.features.freeze and type(Config.Freeze) == "table" then
    register(Config.Freeze.command, true)
    register(Config.Freeze.undo, false)
end

return Freeze
