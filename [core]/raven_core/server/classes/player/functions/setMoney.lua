return function(self, money)
    if type(money) ~= "number" then
        return ESX.Trace('error', ("Invalid money type! Expected ^5number^7, received ^1%s^7 for Player ID: ^5%s^7"):format(type(money), self.source), true)
    end

    money = ESX.Math.Round(money)
    self.setAccountMoney("money", money)
end