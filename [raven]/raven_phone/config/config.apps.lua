--@ The apps that come with the phone, in the order of the home screen. Their names are in config.locale.lua
--@ enable = false: nobody has it
--@ keep = true: on every phone, can be taken off the home screen but not removed
--@ keep = false: waits in the app store. preinstalled = true puts it on a new phone, the player may remove it
--@ jobs = { police = 0 }: only these jobs from that grade up
Config.Apps = {
    { id = "calls", keep = true, category = "people" },
    { id = "messages", keep = true, category = "people" },
    { id = "contacts", keep = true, category = "people" },
    { id = "feed", preinstalled = true, category = "city" },
    { id = "photos", keep = true, category = "people" },
    --@ Only with camera = true in config.features.lua
    { id = "camera", keep = true, category = "people" },
    { id = "music", preinstalled = true, category = "fun" },
    { id = "clock", keep = true, category = "tools" },
    { id = "calendar", preinstalled = true, category = "tools" },
    { id = "bank", preinstalled = true, category = "money" },
    --@ Only on phones without a bank app, with one the bills are a page there. See config.billing.lua
    { id = "bills", preinstalled = true, category = "money" },
    { id = "weather", preinstalled = true, category = "tools" },
    { id = "notes", preinstalled = true, category = "tools" },
    { id = "calculator", preinstalled = true, category = "tools" },
    { id = "store", keep = true, category = "tools" },
    { id = "settings", keep = true, category = "tools" },
}

--@ The row at the bottom of a new phone, four at most
Config.Dock = { "calls", "messages", "contacts", "photos" }

--@ Shelves of the app store in this order. The names are in config.locale.lua as category_<name>, an app of another resource
--@ with a category that is not here goes to the last one
Config.Categories = { "people", "city", "money", "work", "fun", "tools" }

Config.Store = {
    --@ false: exports.raven_phone:addApp of other resources is refused
    enable = true,
    --@ Apps of other resources, together
    most = 60,
    --@ Rows and buttons of one page of an app without its own web page
    rows = 60,
    --@ ms an app has to answer
    timeout = 5000,
}
