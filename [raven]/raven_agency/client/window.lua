AgencyWindow = {}

--@ The window. The page asks, this hands it to the server and back, and unpacks what the server sent

local Window, Screen, Keys, Wire = AgencyWindow, AgencyScreen, AgencyKeys, AgencyWire
local L <const> = Config.Locale

local book <const> = AgencyBook.new(Config)
local on <const> = book.features.window ~= false
local PAGES <const> = { overview = true, members = true, pay = true, history = true }
--@ ms until an answer that never came is given up. A rank of somebody who just leaves the game waits for them
local PATIENCE <const>, LONG <const> = 10000, 45000
local SLOW <const> = { rank = true, kick = true, quit = true, paynow = true, extra = true, rules = true }

--@ opening is a table of its own for each try, so an answer to an older one is not taken for it
local open, opening, down = false, nil, false
local agency = nil
--@ The ranks the page has already
local mark, grades = nil, {}
--@ { [token] = done } what is on its way, and { [token] = true } the openings that were given up
local waiting, late, last = {}, {}, 0

local function lines(rows)
    rows = Wire.log.unpackAll(rows)
    for _, row in ipairs(rows) do
        row.kind = Wire.KINDS[row.kind]
        if row.kind == "off" then
            row.why = Wire.WHYS[row.b]
        end
    end
    return rows
end

--@ The rows as the page reads them
local function read(page)
    page.crew = page.crew and Wire.member.unpackAll(page.crew) or nil
    page.latest = page.latest and lines(page.latest) or nil
    return page
end

--@ The rules of the pay as the page shows them. The server only sends what leaders changed, the rest is in the config
local function rules(page)
    local rule = book.settings.agencies[agency].pay
    local function read(text)
        local now, salary = AgencyPay.with(rule, grades, text), {}
        for i, entry in ipairs(grades) do
            salary[i] = { grade = entry.grade, value = now.salary[entry.grade] or 0 }
        end
        return { share = now.share, perCase = now.perCase, bonus = now.bonus, fund = now.fund, salary = salary }
    end
    page.rules, page.coming = read(page.rules), page.coming and read(page.coming) or nil
    page.every, page.day, page.at, page.within, page.most = rule.every, rule.day, ("%02d:%02d"):format(rule.hour, rule.min), rule.within, rule.limits
    page.rows = Wire.pay.unpackAll(page.rows)
    return page
end

local function ask(name, options, done)
    last = last + 1
    local token = last
    waiting[token] = done
    TriggerServerEvent("raven_agency:ask", token, Wire.ASK[name], options)
    SetTimeout(SLOW[name] and LONG or PATIENCE, function()
        if waiting[token] then
            waiting[token], late[token] = nil, name == "open" or nil
            done(nil)
        end
    end)
end

--@ The server thinks that the window is open, and it is not
local function unwanted(board)
    if board and not open and not opening then
        TriggerServerEvent("raven_agency:close")
    end
end

RegisterNetEvent("raven_agency:answer", function(token, page)
    local done = waiting[token]
    waiting[token] = nil
    if done then
        done(page or nil)
    elseif late[token] then
        late[token] = nil
        unwanted(page)
    end
end)

local function shut(told)
    opening = nil
    if not open then
        return
    end
    open = false
    SetNuiFocus(false, false)
    Screen.send("close")
    if not told then
        TriggerServerEvent("raven_agency:close")
    end
    RavenHooks.run("OnClose")
end

---@param page string|nil "overview", "members", "pay" or "history"
---@return boolean opening false when it can not be opened, or was open and is closed now
function Window.open(page)
    if open then
        shut()
        return false
    elseif not on or opening or down or not agency or IsPauseMenuActive() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen")
    if not allowed then
        if why then
            Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
        end
        return false
    end
    local try, name = {}, agency
    opening = try
    ask("open", { have = mark }, function(board)
        if opening ~= try then
            --@ It was closed again before the answer was here
            unwanted(board)
            return
        end
        opening = nil
        if not board or agency ~= name then
            unwanted(board)
            return
        end
        local rule = book.settings.agencies[name]
        if board.setup then
            mark, grades = board.setup.mark, board.setup.grades
            board.setup.anywhere, board.setup.leaveAnywhere = rule.anywhere, rule.leaveAnywhere
            board.setup.pay, board.setup.work = book.features.pay and rule.pay ~= nil, rule.work ~= nil
        end
        open = true
        Screen.send("open", { board = read(board), page = PAGES[page] and page or nil })
        SetNuiFocus(true, true)
        RavenHooks.run("OnOpen")
    end)
    return true
end

function Window.close()
    shut()
end

---@return boolean
function Window.isOpen()
    return open
end

--@ Only what changed. false: the server closed it
RegisterNetEvent("raven_agency:board", function(news)
    if not news then
        shut(true)
    elseif open then
        news.rows = news.rows and Wire.member.unpackAll(news.rows) or nil
        news.lines = news.lines and lines(news.lines) or nil
        Screen.send("news", news)
    end
end)

RegisterNetEvent("raven_agency:open", function(page)
    if not open then
        Window.open(page)
    end
end)

---@param name string|nil the agency the player is in
function Window.agency(name)
    if agency ~= name then
        agency = name
        shut()
    end
end

---@param is boolean
function Window.down(is)
    down = is
    if is then
        shut()
    end
end

if on then
    RegisterNUICallback("close", function(_, done)
        shut()
        done({})
    end)

    RegisterNUICallback("ask", function(data, done)
        local name = data.name
        if not open or not Wire.ASK[name] or name == "open" then
            done({ failed = true })
            return
        end
        local options = type(data.options) == "table" and data.options or {}
        if name == "near" then
            options = { ids = AgencyInvite.around() }
        end
        ask(name, options, function(page)
            if not page then
                done({ failed = true })
                return
            end
            if name == "members" then
                page.rows = Wire.member.unpackAll(page.rows)
            elseif name == "log" then
                page.rows = lines(page.rows)
            elseif name == "pay" then
                if not agency or not book.settings.agencies[agency].pay then
                    done({ failed = true })
                    return
                end
                page = rules(page)
            elseif name == "slip" then
                page.rows = Wire.extra.unpackAll(page.rows)
            elseif name == "bank" then
                shut()
            end
            done(page)
        end)
    end)

    if type(Config.Command) == "string" and Config.Command ~= "" then
        RegisterCommand(Config.Command, function()
            Window.open()
        end, false)
        RegisterKeyMapping(Config.Command, L.key_window, "keyboard", tostring(Config.Key or ""))
    end
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
