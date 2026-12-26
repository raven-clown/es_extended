PolicePages = {}

--@ What a page of the window asks for and does, each with the switch and the rights it needs

local Pages, Officers, Wire = PolicePages, PoliceOfficers, PoliceWire
local Cases, History, Charge, Jail, Records = PoliceCases, PoliceHistory, PoliceCharge, PoliceJail, PoliceRecords

local features <const> = Officers.book.features

local PAGES <const> = {
    history = { feature = "history", board = true, rights = { "history" }, run = History.page },
    suspects = { feature = "charge", rights = { "charge" }, run = function(playerId, ask)
        return { rows = Charge.suspects(playerId, ask.near) }
    end },
    charge = { feature = "charge", rights = { "charge" }, run = Charge.run },
    prisoners = { feature = "jail", rights = { "charge", "release" }, run = Records.prisoners },
    shorten = { feature = "jail", rights = { "release" }, run = function(playerId, ask)
        return Records.shorten(playerId, ask, false)
    end },
    free = { feature = "jail", rights = { "release" }, run = function(playerId, ask)
        return Records.shorten(playerId, ask, true)
    end },
    people = { feature = "records", rights = { "records" }, run = Records.search },
    person = { feature = "records", rights = { "records" }, run = function(_, ask)
        return Records.person(ask)
    end },
    warrant = { feature = "wanted", records = true, rights = { "wanted" }, run = Records.warrant },
    lift = { feature = "wanted", records = true, rights = { "wanted" }, run = Records.lift },
}

---@param rights string[] one of them is enough
local function may(playerId, rights, ask)
    for _, right in ipairs(rights) do
        if ask(playerId, right) then
            return true
        end
    end
    return false
end

--@ What the window shows an officer, in the order of Wire.FLAGS
---@param who table|nil an entry of PoliceOfficers
---@return boolean[]|nil flags nil when there is nothing for them
function Pages.flags(who)
    local rights = who and who.rights
    if not rights then
        return nil
    end
    local on = {
        board = features.board and rights.board, charge = features.charge and rights.charge, records = features.records and rights.records,
        prisoners = features.jail and Jail.open() and (rights.charge or rights.release),
    }
    if not (on.board or on.charge or on.records or on.prisoners) then
        return nil
    end
    on.take, on.history = on.board and rights.take, on.board and features.history and rights.history
    on.change, on.case, on.jail = on.charge and features.charge.change and rights.change, on.charge and features.charge.case, on.charge and Jail.open()
    on.release, on.wanted = on.prisoners and rights.release, on.records and features.wanted and rights.wanted
    local out = {}
    for i, name in ipairs(Wire.FLAGS) do
        out[i] = on[name] and true or false
    end
    return out
end

--@ Waits for the database
---@return table|nil answer, string|nil why
function Pages.run(playerId, code, ask)
    local name = Wire.PAGES[math.tointeger(code) or 0]
    local page = name and PAGES[name]
    if not page or type(ask) ~= "table" then
        Config.FrameworkFlag(playerId, "asked for a page of the window that does not exist")
        return nil, "not_now"
    elseif not features[page.feature] or page.board and not features.board or page.records and not features.records or not Cases.ready() then
        return nil, "not_now"
    elseif not may(playerId, page.rights, Officers.may) then
        if not may(playerId, page.rights, Officers.could) then
            Config.FrameworkFlag(playerId, ("asked for %s without a job that can"):format(name))
        end
        return nil, "no_right"
    elseif page.records and not Officers.may(playerId, "records") then
        return nil, "no_right"
    elseif RavenHooks.blocks("IsDead", playerId) then
        return nil, "you_dead"
    elseif PoliceCuffs.is(playerId) then
        return nil, "you_in_cuffs"
    elseif Jail.is(playerId) then
        return nil, "you_in_jail"
    end
    return page.run(playerId, ask)
end

return Pages
