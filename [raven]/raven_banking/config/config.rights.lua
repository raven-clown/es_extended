--@ What somebody may do in an account that is not their own

--@ see        the balance
--@ history    what everybody did. Without it a member reads only their own rows
--@ deposit, withdraw, transfer
--@ people     inviting and removing members, changing their rights and limits. Only the owner can give this one
--@ settings   name, color, and from which amount on a notice comes

--@ Sets to choose from, in this order on the buttons. A player can still change every right on its own.
--@ name is what config.accounts.lua uses. Add as many as you like
Config.RightSets = {
    { name = "manager", label = "Manager", rights = { "see", "history", "deposit", "withdraw", "transfer", "people", "settings" } },
    { name = "spend", label = "Spends", rights = { "see", "history", "deposit", "withdraw", "transfer" } },
    { name = "member", label = "Member", rights = { "see", "history", "deposit" } },
    { name = "deposit", label = "Pays in", rights = { "deposit" } },
    { name = "withdraw", label = "Takes out", rights = { "withdraw" } },
    { name = "view", label = "Looks", rights = { "see", "history" } },
}

--@ An invitation somebody does not answer is gone after this many hours
Config.InviteHours = 48

--@ Who can freeze an account: nothing leaves it any more through the bank, money still comes in. Fines and other scripts still work.
--@ command and undo can be used by whoever has the ace command.<name>, and by these jobs. The first value is the number of the account
--@ or the server id of a player, the rest is the reason the owner reads: /bankfreeze 110-0-33211-3 Tax debt
Config.Freeze = {
    command = "bankfreeze",
    undo = "bankunfreeze",
    jobs = {},          --@ { police = 3 } from grade 3 up
    duty = true,        --@ jobs only while they are on duty
}
