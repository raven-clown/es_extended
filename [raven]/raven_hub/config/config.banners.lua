--@ The large pictures on the front page. They change by themselves, see banners in config.features.lua
--@   title, text    written on it, both can be left out when the picture says it
--@   tag            the small tab at the top
--@   image          a picture, about 1200 x 610, see Config.Images. Without one, or until it is there, the scene is drawn
--@   scene          "city", "battle" or "gifts"
--@   jobs           only shown to these jobs: { police = 0 }
--@   and what a click does, the same as for a button in config.buttons.lua. A banner without any of it is only a picture
Config.Banners = {
    { title = "Welcome to the city", text = "What is new, and what comes next", tag = "News", scene = "city", page = "news" },
    { title = "Battle night", text = "Bring your gang and take the arena", tag = "Event", scene = "battle", resource = "raven_battleworld", export = "open", args = { "rooms" } },
    { title = "Something every day", text = "Stay a while and pick up your rewards", tag = "Rewards", scene = "gifts", resource = "raven_rewards", export = "open" },
}
