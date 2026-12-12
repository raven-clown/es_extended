return function(self, money, reason)
    money = ESX.Math.Round(money)
    self.addAccountMoney("money", money, reason)
end