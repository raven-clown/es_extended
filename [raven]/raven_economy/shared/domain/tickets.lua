EconomyTickets = {}

--@ Offers that give tickets to the gang of the player. gang is what Config.Hooks.TicketGang answers: a table, false for somebody
--@ without a gang, nil when there are no tickets to give

---@param setting any Config.GangTickets
---@return boolean on, string|nil problem
function EconomyTickets.on(setting)
    local on = type(setting) == "table" and setting.enabled
    if type(setting) ~= "table" or type(on) ~= "boolean" then
        return false, "Config.GangTickets.enabled has to be true or false, offers with tickets are left out until then"
    end
    return on
end

---@param offers table[]
function EconomyTickets.any(offers)
    for i = 1, #offers do
        if offers[i].tickets then
            return true
        end
    end
    return false
end

function EconomyTickets.shown(offer, gang)
    return not offer.tickets or gang ~= nil
end

---@return string|nil why A key of config.locale.lua, nil when the player may use the offer
function EconomyTickets.why(offer, gang)
    if not offer.tickets then
        return nil
    end
    if gang == nil then
        return "unavailable"
    end
    if not gang then
        return "no_gang"
    end
    return gang.may ~= true and "gang_right" or nil
end

return EconomyTickets
