RadioPage = {}

local loaded = false

RadioPage.book = RadioBook.new(Config.Channels)
RadioPage.settings = RadioSettings.read(Config)
RadioPage.frequency = RadioFrequency.new(RadioPage.settings.rooms, RadioPage.book)

--@ Nothing is sent before the page asked for its texts, client/main.lua sends it everything then
function RadioPage.send(message)
    if loaded then
        SendNUIMessage(message)
    end
end

function RadioPage.isLoaded()
    return loaded
end

---@param after fun() Runs once the page has its texts
function RadioPage.onReady(after)
    RegisterNUICallback("ready", function(_, cb)
        loaded = true
        cb({
            look = Config.Look,
            texts = Config.Locale,
            min = RadioPage.book.min,
            max = RadioPage.book.max,
            key = type(Config.Keys) == "table" and Config.Keys.open and Config.Keys.open.key or nil,
            window = RadioWindow.setup(),
        })
        after()
    end)
end

function RadioPage.remember(key, value)
    if Config.RememberChoice then
        SetResourceKvpInt(key, value)
    end
end

---@return integer 0 for nothing
function RadioPage.recall(key)
    return Config.RememberChoice and GetResourceKvpInt(key) or 0
end

function RadioPage.bind(entry, label, press)
    if type(entry) ~= "table" or not entry.command then
        return
    end
    RegisterCommand(entry.command, press, false)
    if entry.key then
        RegisterKeyMapping(entry.command, label, "keyboard", entry.key)
    end
end
