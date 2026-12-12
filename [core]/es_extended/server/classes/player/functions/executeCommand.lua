return function(self, command)
    if type(command) ~= "string" then
        error("xPlayer.executeCommand must be of type string!")
        return
    end

    self.triggerEvent("esx:executeCommand", command)
end