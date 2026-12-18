return function(self, money, reason)
    money = ESX.Math.Round(money)
    self.removeAccountMoney("money", money, reason)
end