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

    --@ The phone goes away and the player takes pictures with the whole screen. More of it is in config.camera.lua, and it needs
    --@ Config.Pictures
    camera = false,
    --@ In the photos app: albums with favourites, cutting, turning and colouring a picture, and the trash. Without the trash a
    --@ deleted picture is gone at once
    albums = true,
    edit = true,
    trash = true,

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

    --@ Writing to a service such as the police: one request everybody on duty sees and one of them takes. More in config.requests.lua
    requests = true,
    --@ The page where the people of a service choose which work notifications they get
    workNotices = true,

    --@ Scripts for the staff can read who somebody talks to, their calls and their chats, such as raven_logs 1.22.0 for the people
    --@ its config allows. staffKeep keeps a message somebody took back, and a call they took out of their list, for the staff until it
    --@ is as old as the days of config.messages.lua and config.calls.lua. On the phones it is gone either way
    staffRead = true,
    staffKeep = true,

    --@ In the bank app: sending money, to a phone number and not only to the number of an account, the people of the last transfers,
    --@ and a slip for everything that came or went
    transfer = true,
    phoneNumber = true,
    recent = true,
    slip = true,

    --@ Scanning the sign of a shop to pay there, transfers that repeat, and saying yes or no to payments that wait for a second person.
    --@ Only as far as the bank has them: raven_banking has signs, schedule and approve in its own config.features.lua. All but approvals need transfer
    signs = true,
    schedules = true,
    approvals = true,

    --@ Giving a contact to somebody nearby, or as a code others scan. The same for the number of an account
    near = true,
    codes = true,
    shareAccount = true,

    --@ Players set up a shop anywhere: the code of their account pinned to a place for some hours, for everybody who scans there. The rules are in
    --@ config.shops.lua. Needs transfer
    shops = false,

    --@ Money in a chat: sending it, asking for it, and asking several people of a group at once. Paying needs transfer,
    --@ sending needs phoneNumber too
    chatMoney = true,
    bills = true,
    split = true,

    --@ Envelopes with money in a chat, for one person or for several of a group, first come first served. raven_banking has envelope for how much and how
    --@ many, and false there only ends new ones. Making one needs transfer
    envelopes = true,

    --@ Bills of agencies, jobs and scripts in the bank app, for raven_billing. The rest is in config.billing.lua.
    --@ billingPay is paying them by phone, billingPart only a part of one and billingAll everything at once.
    --@ billingAnswer is saying yes or no to an invoice, billingHistory the bills that are over.
    --@ billingChat sends a bill to a chat so somebody else can pay it. It needs the export payFor of raven_billing
    billing = true,
    billingPay = true,
    billingPart = true,
    billingAll = true,
    billingAnswer = true,
    billingHistory = true,
    billingChat = false,

    --@ In the world chat: pictures, answers, likes, bringing a post up again, following people, and reporting a post to the staff
    feedPictures = true,
    feedReplies = true,
    feedLikes = true,
    feedReposts = true,
    feedFollow = true,
    feedReport = true,

    --@ Private accounts, choosing who a post or a story is for, and close friends as one of the choices. All three need feedFollow
    feedPrivate = true,
    feedAudience = true,
    feedClose = true,

    --@ Stories that are gone after a day, hearts for them, and who saw the own ones
    stories = true,
    storyHearts = true,
    storySeen = true,
    storySongs = true,

    --@ In the music app: playlists, letting people nearby hear it, and going on while the phone is put away.
    --@ Searching by name needs a key: config.music.lua
    playlists = true,
    musicSpeaker = true,
    musicAway = true,
    musicSearch = true,
}
