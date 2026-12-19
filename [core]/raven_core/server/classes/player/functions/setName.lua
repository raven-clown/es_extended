return function(self, newName)
    self.name = newName
    Player(self.source).state:set("name", self.name, true)
    Core.AnnouncePlayerName(self)
end