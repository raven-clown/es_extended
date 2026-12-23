--@ What a phone can do. false: it is nowhere on the phone, and the server refuses it as well.
--@ More switches of this kind: enable of every app in config.apps.lua, Config.Calls with its speaker, Config.Pictures, Config.Store,
--@ Config.Vibrate, Config.Around and Config.Motion
Config.Features = {
    --@ Do not disturb with its plan
    quiet = true,
    --@ A passcode on the lock screen
    passcode = true,
    --@ The light of the phone
    light = true,
    --@ The page of the control panel that opens from the top right
    control = true,
    --@ Clock and weather on the home screen
    widgets = true,

    --@ A second call while one waits, and both made into one
    twoCalls = true,

    --@ In messages: groups, marks on a message, nicknames, colours, pinned messages, sending a place, a contact or an appointment,
    --@ "is writing", whether somebody read it, and reporting a message to the staff
    groups = true,
    reactions = true,
    nicknames = true,
    themes = true,
    pins = true,
    places = true,
    contacts = true,
    plans = true,
    typing = true,
    read = true,
    report = true,
}
