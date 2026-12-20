return function(self, newGroup)
    local lastGroup = self.group

    ExecuteCommand(("remove_principal identifier.%s group.%s"):format(self.license, self.group))

    self.group = newGroup
    TriggerEvent("esx:playerDataChanged", self.source, "group")
    Core.MarkPlayerDirty(self.source)

    TriggerEvent("esx:setGroup", self.source, self.group, lastGroup)
    self.triggerEvent("esx:setGroup", self.group, lastGroup)
    Player(self.source).state:set("group", self.group, true)

    if lastGroup == "user" and self.group ~= "user" then
        TriggerLatentClientEvent("esx:registerSuggestions", self.source, 50000, Core.CommandSuggestions)
    end

    ExecuteCommand(("add_principal identifier.%s group.%s"):format(self.license, self.group))
    Core.AnnouncePlayerGroup(self, lastGroup)
end