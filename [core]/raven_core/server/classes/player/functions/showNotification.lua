return function(self, msg, notifyType, length, title, position)
    self.triggerEvent("esx:showNotification", msg, notifyType, length, title, position)
end