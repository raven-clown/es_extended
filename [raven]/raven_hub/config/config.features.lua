--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, and the server does not ask for it

--@ profile     who the player is
--@             picture, job, phone, id
--@ players     how many are online
--@ duty        how many are on duty, see Config.Duty
--@             police, medics
--@             hud        what Config.Features.duty of raven_hud hides is hidden here too, so it is set in one place
--@ rewards     the time online today with its rewards. Needs raven_rewards, the time since they came is shown without it
--@ banners     the large pictures of config.banners.lua
--@             seconds    until the next one glides in, 0 waits for a click
--@ events      the events of config.schedule.lua with the time of each round
--@             battles    the matches planned in raven_battleworld come by themselves
--@ categories  the pages with buttons of config.buttons.lua, and the ones other scripts add
--@ news        the announcements of config.news.lua
--@ travel      a button for raven_travel. It only shows while Config.Features.anywhere is on there
--@ report      a message to the staff
--@ settings    what a player can set, see Config.Settings in config.buttons.lua
Config.Features = {
    profile = { picture = true, job = true, phone = true, id = true },
    players = true,
    duty = { police = true, medics = true, hud = true },
    rewards = true,
    banners = { seconds = 7 },
    events = { battles = true },
    categories = true,
    news = true,
    travel = true,
    report = true,
    settings = true,
}
