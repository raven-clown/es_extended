Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_phone". The other hooks run after it happened

--@ Before the phone opens
---@param playerId integer the server id of the player
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(playerId)
    return true
end

---@param playerId integer the server id of the player
Config.Hooks.Opened = function(playerId)
end

---@param playerId integer the server id of the player
Config.Hooks.Closed = function(playerId)
end

--@ Before a picture is kept. picture = { bytes, width, height }
---@param playerId integer the server id of the player
---@param picture table { bytes, width, height }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillAddPicture = function(playerId, picture)
    return true
end

--@ name is what the picture is called from now on, exports.raven_phone:removePicture takes it away again
---@param playerId integer the server id of the player
---@param name string what the picture is called
Config.Hooks.PictureAdded = function(playerId, name)
end

--@ Before a name or a text others see changes. The place for a list of words nobody may use
---@param playerId integer the server id of the player
---@param name string the new name
---@param about string|nil the new text about them
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillChangeProfile = function(playerId, name, about)
    return true
end

--@ Before a notification of a script goes out. notice = { app, title, text }. Not asked for one that goes to everybody (-1)
---@param playerId integer the server id of the player
---@param notice table { app, title, text }
---@return boolean|nil false stops it, nobody is told why
Config.Hooks.WillNotify = function(playerId, notice)
    return true
end

--@ Before a player has a new request at a service, by writing or by calling. request = { service, kind, text, call }, service is the name in
--@ config.calls.lua, kind and text are the ones of WillSend and nil for a call. A call that is refused here still rings
---@param playerId integer the server id of the player
---@param request table { service, kind, text, call }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillRequest = function(playerId, request)
    return true
end

--@ request = { id, service, state, playerId, name, number, coords, taker, at }, the same as the export getRequests answers
---@param playerId integer the server id of the player
---@param request table
Config.Hooks.Requested = function(playerId, request)
end

--@ Before somebody on duty takes a request on the phone
---@param playerId integer the server id of the player
---@param request table the same as in Requested
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTakeRequest = function(playerId, request)
    return true
end

--@ Somebody goes there, taken on the phone or in the job script
---@param playerId integer the server id of the player
---@param request table the same as in Requested
Config.Hooks.RequestTaken = function(playerId, request)
end

---@param playerId integer the server id of who closed it on the phone, 0 when a script or the time did
---@param request table the same as in Requested
Config.Hooks.RequestClosed = function(playerId, request)
end

--@ Before a message goes out. message = { chat, kind, text, group, service }. kind 1 is text, 2 a picture, 3 a place, 4 a contact.
--@ service is the name in config.calls.lua for one to a service or of one. The place for a list of words nobody may use
---@param playerId integer the server id of the player
---@param message table { chat, kind, text, group, service }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSend = function(playerId, message)
    return true
end

--@ message = { chat, id, kind, text }
---@param playerId integer the server id of the player
---@param message table { chat, id, kind, text }
Config.Hooks.Sent = function(playerId, message)
end

--@ Somebody reported a message: { chat, message, text, number }. number is who wrote it
---@param playerId integer the server id of the player
---@param report table { chat, message, text, number }
Config.Hooks.Reported = function(playerId, report)
end

--@ Before a post or an answer in the world chat. post = { text, pictures, root, audience }, root is the post an answer is below,
--@ audience 0 everybody, 1 followers, 2 close friends. The place for a list of words nobody may use, or for people who may not write
---@param playerId integer the server id of the player
---@param post table { text, pictures, root, audience }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPost = function(playerId, post)
    return true
end

--@ post = { id, text, pictures, root, audience }
---@param playerId integer the server id of the player
---@param post table { id, text, pictures, root, audience }
Config.Hooks.Posted = function(playerId, post)
end

--@ Before a story. story = { text, picture, song, title, audience }, song is the number of the clip
---@param playerId integer the server id of the player
---@param story table { text, picture, song, title, audience }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillStory = function(playerId, story)
    return true
end

--@ story = { id, text, picture, song, audience }
---@param playerId integer the server id of the player
---@param story table { id, text, picture, song, audience }
Config.Hooks.StoryPosted = function(playerId, story)
end

--@ Somebody reported a post or a story: { id, text, pictures, number, story, song }. number is who wrote it, story is true for a story
---@param playerId integer the server id of the player
---@param report table { id, text, pictures, number, story, song }
Config.Hooks.PostReported = function(playerId, report)
end

--@ Before a player pins a shop, moves or changes it. shop = { id, name, account, price, coords }, id is nil for a new one, price is nil when
--@ whoever pays types it. The place for words nobody may use and for land that belongs to somebody
---@param playerId integer the server id of the player
---@param shop table { id, name, account, price, coords }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPinShop = function(playerId, shop)
    return true
end

--@ shop = { id, uid, name, account, price, coords, till }
---@param playerId integer the server id of the player
---@param shop table { id, uid, name, account, price, coords, till }
Config.Hooks.ShopPinned = function(playerId, shop)
end

--@ why is "time", "owner", "staff" or "account" when the bank does not know the account any more
---@param shop table { id, uid, name, account, price, coords, till }
---@param why string "time", "owner", "staff" or "account"
Config.Hooks.ShopGone = function(shop, why)
end

--@ Somebody paid at a shop. shop is what it was when they paid, waits is true while the bank still works on it, id is the number of the payment.
--@ A script that gives something for it writes the id down, after a restart of the phone the same payment may be told once more
---@param playerId integer the server id of the player
---@param shop table { id, uid, name, account, price, coords, till }
---@param amount integer how much
---@param waits boolean true while the bank still works on it
---@param id integer|string the number of the payment
Config.Hooks.ShopPaid = function(playerId, shop, amount, waits, id)
end

--@ Before a player calls a number, digits only
---@param playerId integer the server id of the player
---@param number string the number, digits only. Empty when it belongs to somebody who hid it and is called back
---@param service string|nil the name of the service in Config.Services when somebody who asked it for help is called back
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCall = function(playerId, number, service)
    return true
end

---@param id integer the number of the call
---@param fromId integer|nil the server id of who calls
---@param toId integer the server id of who answered
Config.Hooks.CallStarted = function(id, fromId, toId)
end

---@param id integer the number of the call
---@param seconds integer how long they talked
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
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their things, for example handcuffed or being robbed. The default asks raven_core's item guards
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
