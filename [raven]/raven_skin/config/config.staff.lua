--@ The staff menu: trying pieces on and locking them right there, a list of every lock, and copying the outfit of a player

Config.Staff = {
    --@ Command that opens it, false for none. raven_admin 1.13.0 has buttons for it as well
    command = "clothes",

    --@ Who may use each button.
    --@   permission   while raven_admin 1.13.0 runs: a permission of a role there. A player ranked as high as you or higher can not be
    --@                copied or changed
    --@   groups       without raven_admin: groups of the framework
    --@
    --@   open     the menu itself and trying clothes on
    --@   lock     locking a piece or a colour, and changing who may wear it
    --@   unlock
    --@   copy     looking at the outfit of a player
    --@   put      wearing a copied outfit yourself
    --@   give     putting it on another player
    --@   store    keeping it in your own wardrobe
    --@   text     as a text for a config
    --@ What staff put on or give does not ask for locks. Out of a wardrobe locks count for staff too
    rights = {
        open = { permission = "clothes", groups = { "admin", "superadmin" } },
        lock = { permission = "clothes.lock", groups = { "admin", "superadmin" } },
        unlock = { permission = "clothes.lock", groups = { "admin", "superadmin" } },
        copy = { permission = "clothes.copy", groups = { "admin", "superadmin" } },
        put = { permission = "clothes.copy", groups = { "admin", "superadmin" } },
        give = { permission = "clothes.give", groups = { "admin", "superadmin" } },
        store = { permission = "clothes.copy", groups = { "admin", "superadmin" } },
        text = { permission = "clothes.copy", groups = { "admin", "superadmin" } },
    },
}
