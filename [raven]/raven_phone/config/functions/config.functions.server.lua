Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_phone". The other hooks run after it happened

--@ Before the phone opens
Config.Hooks.CanOpen = function(playerId)
    return true
end

Config.Hooks.Opened = function(playerId)
end

Config.Hooks.Closed = function(playerId)
end

--@ Before a picture is kept. picture = { bytes, width, height }
Config.Hooks.WillAddPicture = function(playerId, picture)
    return true
end

--@ name is what the picture is called from now on, exports.raven_phone:removePicture takes it away again
Config.Hooks.PictureAdded = function(playerId, name)
end

--@ Before a name or a text others see changes. The place for a list of words nobody may use
Config.Hooks.WillChangeProfile = function(playerId, name, about)
    return true
end

--@ Before a notification of a script goes out. notice = { app, title, text }. Not asked for one that goes to everybody (-1)
Config.Hooks.WillNotify = function(playerId, notice)
    return true
end

--@ Before a message goes out. message = { chat, kind, text, group }. kind 1 is text, 2 a picture, 3 a place, 4 a contact.
--@ The place for a list of words nobody may use
Config.Hooks.WillSend = function(playerId, message)
    return true
end

--@ message = { chat, id, kind, text }
Config.Hooks.Sent = function(playerId, message)
end

--@ Somebody reported a message: { chat, message, text, number }. number is who wrote it
Config.Hooks.Reported = function(playerId, report)
end

--@ Before a post or an answer in the world chat. post = { text, pictures, root, audience }, root is the post an answer is below,
--@ audience 0 everybody, 1 followers, 2 close friends. The place for a list of words nobody may use, or for people who may not write
Config.Hooks.WillPost = function(playerId, post)
    return true
end

--@ post = { id, text, pictures, root, audience }
Config.Hooks.Posted = function(playerId, post)
end

--@ Before a story. story = { text, picture, song, title, audience }, song is the number of the clip
Config.Hooks.WillStory = function(playerId, story)
    return true
end

--@ story = { id, text, picture, song, audience }
Config.Hooks.StoryPosted = function(playerId, story)
end

--@ Somebody reported a post or a story: { id, text, pictures, number, story, song }. number is who wrote it, story is true for a story
Config.Hooks.PostReported = function(playerId, report)
end

--@ Before a player pins a shop, moves or changes it. shop = { id, name, account, price, coords }, id is nil for a new one, price is nil when
--@ whoever pays types it. The place for words nobody may use and for land that belongs to somebody
Config.Hooks.WillPinShop = function(playerId, shop)
    return true
end

--@ shop = { id, uid, name, account, price, coords, till }
Config.Hooks.ShopPinned = function(playerId, shop)
end

--@ why is "time", "owner", "staff" or "account" when the bank does not know the account any more
Config.Hooks.ShopGone = function(shop, why)
end

--@ Somebody paid at a shop. shop is what it was when they paid, waits is true while the bank still works on it, id is the number of the payment.
--@ A script that gives something for it writes the id down, after a restart of the phone the same payment may be told once more
Config.Hooks.ShopPaid = function(playerId, shop, amount, waits, id)
end

--@ Before a player calls a number, digits only
Config.Hooks.WillCall = function(playerId, number)
    return true
end

Config.Hooks.CallStarted = function(id, fromId, toId)
end

Config.Hooks.CallEnded = function(id, seconds)
end

--@ The weather of the next days for the weather app. raven_weather with its real weather, nil shows only the weather of now
---@return table|nil forecast { now, first, names, sky, degrees, rain }, see raven_weather
Config.Hooks.Forecast = function()
    if GetResourceState("raven_weather") ~= "started" then
        return nil
    end
    local ok, forecast = pcall(function()
        return exports.raven_weather:getForecast()
    end)
    return ok and forecast or nil
end

--@ True when the player is dead
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their things, for example handcuffed or being robbed. The default asks raven_core's item guards
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
