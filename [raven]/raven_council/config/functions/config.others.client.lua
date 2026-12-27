--@ The lines of the menu that open something of another resource. Change this file to use another one. A line is only there while its
--@ resource runs, and what the player may do in it is checked over there

Config.Lines = {
    bill = {
        resource = "raven_billing",
        open = function()
            exports.raven_billing:open("pad")
        end,
    },
    gangs = {
        resource = "raven_gangsystem",
        open = function()
            exports.raven_gangsystem:open("council")
        end,
    },
    agency = {
        resource = "raven_agency",
        open = function()
            exports.raven_agency:open()
        end,
    },
}

--@ What raven_police lends the council: list answers { { id, label }, ... } with what this player may do right now, run does it
Config.Lent = {
    resource = "raven_police",
    ---@return table[] the actions of raven_police
    list = function()
        return exports.raven_police:getActions()
    end,
    ---@param id string the id of the action from list
    run = function(id)
        exports.raven_police:act(id)
    end,
}
