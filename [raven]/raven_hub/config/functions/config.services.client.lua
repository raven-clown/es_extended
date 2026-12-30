--@ What the client asks other scripts. Each one can be missing, stopped or another one than ours: change its function here.
--@ What a button opens is written with the button in config.buttons.lua

--@ Whether raven_travel opens away from its points, and opening it
---@return boolean
function Config.ServiceTravels()
    return GetResourceState("raven_travel") == "started" and exports.raven_travel:isAnywhere() == true
end

function Config.ServiceTravel()
    exports.raven_travel:open()
end

--@ Opens the rewards, for a click on the time online
function Config.ServiceRewards()
    if GetResourceState("raven_rewards") == "started" then
        exports.raven_rewards:open()
    end
end

---@return boolean whether messages to the staff can be sent
function Config.ServiceReports()
    return type(Config.Report) == "table" and GetResourceState(tostring(Config.Report.resource)) == "started"
end

--@ Sends a message to the staff. The script behind the command says whether it arrived, and refuses what is too much
---@param text string one line without anything but letters
function Config.ServiceReport(text)
    ExecuteCommand(("%s %s"):format(Config.Report.command, text))
end
