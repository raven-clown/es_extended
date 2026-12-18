return function(self)
    return self.lastPlaytime + GetPlayerTimeOnline(self.source)
end