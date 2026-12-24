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

    --@ In the bank app: sending money, to a phone number and not only to the number of an account, the people of the last transfers,
    --@ and a slip for everything that came or went
    transfer = true,
    phoneNumber = true,
    recent = true,
    slip = true,

    --@ Giving a contact to somebody nearby, or as a code others scan. The same for the number of an account
    near = true,
    codes = true,
    shareAccount = true,

    --@ Money in a chat: sending it, asking for it, and asking several people of a group at once. Paying needs transfer,
    --@ sending needs phoneNumber too
    chatMoney = true,
    bills = true,
    split = true,

    --@ In the world chat: pictures, answers, likes, bringing a post up again, and reporting a post to the staff
    feedPictures = true,
    feedReplies = true,
    feedLikes = true,
    feedReposts = true,
    feedReport = true,
}
