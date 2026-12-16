--@ Filter tabs above the item grid, in order. Icons: https://icon-sets.iconify.design/
--@ name is matched against the category set in config.items.lua, config.weapons.lua and config.accounts.lua
--@ default = true marks the tab that is selected when the inventory opens
Config.Filters = {
    { name = "all", label = "ALL", icon = "ion:grid-outline", default = true },
    { name = "combat", label = "COMBAT", icon = "mdi:pistol" },
    { name = "work", label = "WORK", icon = "mdi:briefcase-outline" },
    { name = "illegal", label = "ILLEGAL", icon = "mdi:skull-outline" },
    { name = "fashion", label = "FASHION", icon = "mdi:tshirt-crew-outline" },
}

--@ Go back to the default tab every time the inventory closes
Config.ResetFilterOnClose = true

--@ Sort order inside a tab, lower comes first. Favorites always come first, then this, then the name
Config.CategoryOrder = {
    default = 1,
    accounts = 2,
    combat = 3,
    work = 4,
    items = 5,
    illegal = 6,
    fashion = 7,
}
