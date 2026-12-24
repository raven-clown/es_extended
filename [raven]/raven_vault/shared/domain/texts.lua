--@ Texts a config.locale.lua from before 2.11.0 does not have. Write them there to change or translate them.
--@ storage_slots and player_limit are left out: without them the messages from before are used
local NEW <const> = {
    part_moved = "%d of %s moved, the rest did not fit",
    some_stayed = "%d things did not fit and stayed where they were",
    none_moved = "Nothing could be moved",
    nothing_here = "There is no vault here for you",
    not_yours = "You may not do that with this vault",
    bad_name = "Choose another name for the vault",
    too_many = "You cannot have more vaults of this kind",
    not_allowed_create = "You cannot get a vault of this kind",
    not_allowed_upgrade = "You cannot upgrade this vault",
    missing_thing = "You need %d %s",
    created = "%s is yours now",
    upgraded = "The vault was upgraded",
    upgraded_already = "Someone upgraded this vault a moment ago",
    not_near = "This player is not close enough",
    member_already = "This player is in the vault already",
    member_most = "No more people fit in this vault",
    member_added = "%s can open the vault now",
    member_removed = "%s cannot open the vault anymore",
    shared_with = "%s lets you open a vault",
    member_limit = "%s can not be in more vaults of this kind",
    join_limit = "You can not be in more vaults of this kind",
    invited = "%s wants to share %s with you. Accept with %s",
    accept_vault = "Accept a shared vault",
    invite_sent = "%s was asked and has to accept",
    invite_waits = "This player is being asked already, try again in a moment",
    invite_gone = "This is not on offer any more",
    joined = "You can open %s now",
    in_use = "This vault is in use, %d of %d are using it",
    idle_closed = "The vault closed, nobody used it",
    not_empty = "Empty the vault first",
    deleted = "The vault is gone",
    left_vault = "You left the vault",
    renamed = "The vault has a new name",
    day_limit = "You can not take more of %s out today",
    day_part = "You took %d of %s, that is all for today",
}

for key, text in pairs(NEW) do
    if Config.Locale[key] == nil then
        Config.Locale[key] = text
    end
end
