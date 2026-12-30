--@ Writing to a service of config.calls.lua, and what the people who work there hear of. Features.requests and Features.workNotices
--@ in config.features.lua turn them off
Config.Requests = {
    --@ Calling a service makes a request as well, or joins the one that is open. false: only messages do
    calls = true,
    --@ The place is known from the first message or call, the one the server knows. false: only once somebody sends their location
    locate = true,
    --@ Metres. Who did not take a request only gets the place rounded to this, which is enough for the name of the area. 0 = exact.
    --@ Only for the phone: a board of cases shows the place its own config allows, such as blur of a kind in raven_police
    blur = 150,
    --@ The caller sees the name of who took it and who writes, not only the one of the service
    names = false,

    --@ Whoever took a request can call the caller back: from its chat, and from the case in raven_police or raven_ambulance
    back = {
        enable = true,
        --@ Also callers who hide their number. It works through the request, nobody gets to see the number. false: they can only be written to
        hidden = true,
        --@ Minutes it still works after the request is finished, for whoever had it. 0 = only while it is open
        after = 10,
        --@ The caller sees the number and the name of who calls. false: only the service, and a missed call goes back to the service
        number = false,
    },

    --@ Requests one player can have open at once, and new ones within an hour
    open = 3,
    hour = 10,
    --@ Messages of one player to services within so many seconds
    pace = { times = 8, within = 60 },
    --@ Open requests of one service at once, more are not accepted
    most = 200,

    --@ Days until a request is deleted with its messages, also one nobody took. 0 = never
    keep = 7,
}

--@ The page for work notifications in the settings of the phone. Its rows:
--@   call     somebody calls the service
--@   new      a new request
--@   mine     a new message in a request the player took
--@   others   a new message in a request somebody else took
--@ Job scripts add rows, see config.cases.client.lua: "case:rob" for a kind of raven_police, "down" and "queue" of raven_ambulance
Config.Work = {
    --@ Rows that are off on a new phone
    off = { "others" },
    --@ Rows nobody can turn off, also not with the button for a break: { "new", "case:rob" }
    locked = {},
    --@ Minutes the button for a break keeps everything quiet, 0 = until it is turned off again
    quiet = 60,
}
