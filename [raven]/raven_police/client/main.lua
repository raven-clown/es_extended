--@ Listens to the framework, and what other scripts on the client can use

local Me = PoliceMe
local notice <const> = RavenNotice.new(Config.Locale)

RegisterNetEvent("raven_police:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function hello(job)
    Me.set(Config.FrameworkJob(job))
    TriggerServerEvent("raven_police:hello")
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    hello(data and data.job)
end)

RegisterNetEvent(Config.EventRoute.setJob, function(job)
    Me.set(Config.FrameworkJob(job))
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Me.set(nil)
    PoliceCuffsClient.set(false)
    PoliceJailClient.set(nil)
    PoliceCurfewClient.leave()
    PoliceCount.stop("chase")
    PoliceCard.hide()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        hello()
    end
end)

--@ For the menu of another job: what the player may do right now
---@return table[] { id, label }, empty without rights and off duty
exports("getActions", function()
    return PoliceActionsClient.list()
end)

--@ Does one of them to whoever is closest, with the same checks as the menu
---@param id string
---@return boolean started false when they may not, are busy or in handcuffs. The server still decides
exports("act", function(id)
    return PoliceActionsClient.run(id)
end)

--@ False when the job has no menu here
---@return boolean opened
exports("openMenu", function()
    return PoliceMenu.open()
end)

--@ Opens the cases, or closes them when they are open
---@return boolean opened
exports("openBoard", function()
    return PoliceWindow.open()
end)

--@ The kinds of cases the own player gets a card for while on duty, for the page of a phone that mutes them
---@return table[] { id, label } of Config.Kinds, empty for who does not go to cases
exports("getKinds", function()
    local out, book = {}, PoliceMe.book
    if book.features.board and book.features.board.cards and PoliceMe.would("take") then
        for i, kind in ipairs(book.settings.kinds) do
            out[i] = { id = kind.id, label = kind.label }
        end
    end
    return out
end)

--@ The own player
---@return boolean
exports("isCuffed", function()
    return PoliceCuffsClient.is()
end)

---@return boolean
exports("isJailed", function()
    return PoliceJailClient.is()
end)

--@ The curfew the own player is in
---@return string|false name
exports("inCurfew", function()
    return PoliceCurfewClient.inside() or false
end)

---@return integer seconds the own player still has, 0 for who is free
exports("getJailTime", function()
    return PoliceJailClient.left()
end)
