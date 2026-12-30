HudPage = {}

--@ What goes to the page. Values are collected over one look at the game and leave as one message, only what is new

local Page = HudPage

local function silent()
end

--@ Mistakes in the config are told by the server
Page.features = HudFeatures.read(Config.Features, silent)
Page.set = HudSettings.read(Config, silent)

local changes <const> = HudChanges.new()
local listeners = {}
local ready, message = false, nil

function Page.isReady()
    return ready
end

---@param group string
---@param values table<string, any> false for something that is not there
function Page.put(group, values)
    if not ready then
        return
    end
    local new = changes.of(group, values)
    if new then
        message = message or { action = "set" }
        message[group] = new
    end
end

--@ The next put of this group sends everything again
function Page.forget(group)
    changes.forget(group)
end

function Page.flush()
    if message then
        SendNUIMessage(message)
        message = nil
    end
end

function Page.sound(name)
    local sounds = Page.features.sounds
    if ready and sounds then
        SendNUIMessage({ action = "sound", name = name })
    end
end

--@ For values that come with an event and not with every look
---@param run fun()
function Page.onReady(run)
    listeners[#listeners + 1] = run
end

RegisterNUICallback("ready", function(_, cb)
    local set = Page.set
    ready, message = true, nil
    changes.forget()
    cb({
        texts = Config.Locale.ui, features = Page.features, look = set.look, units = set.units, volume = set.sounds.volume,
    })
    for _, run in ipairs(listeners) do
        run()
    end
    Page.flush()
end)

--@ The game answers with true or 1
---@return boolean
function Page.yes(value)
    return value == true or value == 1
end

local notice <const> = RavenNotice.new(Config.Locale)

--@ A message from here, by its key
---@param why string|nil A key of config.locale.lua, or a text of a hook
function Page.tell(why, kind)
    if why then
        RavenHooks.run("Notify", Config.Locale[why] or why, kind or "error", Config.Locale[why] and why or nil)
    end
end

RegisterNetEvent("raven_hud:notify", function(value, ...)
    local text, kind, code = notice.read(value, ...)
    if text then
        RavenHooks.run("Notify", text, kind, code)
    end
end)
