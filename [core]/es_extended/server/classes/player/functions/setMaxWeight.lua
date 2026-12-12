return function(self, newWeight)
    self.maxWeight = newWeight
    self.triggerEvent("esx:setMaxWeight", self.maxWeight)
end