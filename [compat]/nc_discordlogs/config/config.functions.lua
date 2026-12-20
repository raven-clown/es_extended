--@ Return false to keep a log off Discord. It is still stored in SQL
Config.ServerWillSendToDiscord = function(options)
    return true
end
