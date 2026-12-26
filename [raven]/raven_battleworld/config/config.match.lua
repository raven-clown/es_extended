--@ A round
Config.Round = {
    --@ Seconds ROUND stands on the screen and everybody waits in place
    intro = 4,
    --@ Seconds WIN, LOSE or DRAW stand on the screen
    result = 3,
    --@ Everybody starts a round with this much health in percent. false leaves it as it is
    health = 100,
    --@ Armour in percent at the start of a round. false leaves what a player wears
    armour = false,
    --@ A round nobody won is played again. After this many of them the match ends as it stands
    replays = 2,
    --@ Seconds after a pause until everybody moves again
    resume = 3,
    --@ How far somebody may be from their base when a round starts, in meters. Further away they are brought back
    base = 8.0,
}

--@ Leaving the arena
Config.Ring = {
    --@ Seconds until it hurts, and how much health a second
    wait = 7.5,
    hurt = 5,
    --@ Features.shrink: the last seconds of a round in which it gets smaller, and how small, 0.4 is 40 percent
    shrink = { seconds = 90, to = 0.4 },
    --@ The wall players see: { r, g, b, a }. false shows none
    wall = { 140, 190, 230, 40 },
}

--@ What counts as a kill and an assist. All of it is what the server saw itself
Config.Kills = {
    --@ Damage that counts as an assist, and how many seconds before the kill
    assist = { damage = 25, seconds = 10 },
    --@ Seconds after their own death in which somebody still gets a kill, for two who hit each other at once
    trade = 2,
    --@ Seconds after a hit in which a fall or leaving the server is still the kill of who hit
    last = 10,
    --@ Metres a hit with the fists or a melee weapon reaches at most, as the server sees both of them. Some room for a bad connection is
    --@ in it. 0 is no limit
    reach = 8.0,
}

--@ Getting a member of the own side up during a round
Config.Revive = {
    seconds = 5,
    distance = 2.0,
    --@ Health in percent afterwards
    health = 50,
    anim = { dict = "mini@cpr@char_a@cpr_str", clip = "cpr_pumpchest", flag = 1 },
}

--@ The locker in the middle of a base
Config.Locker = {
    distance = 3.0,
    object = { model = "prop_ld_int_safe_01", heading = 0.0, ground = true, collision = true },
    --@ The names of the vaults in raven_vault
    vaults = { personal = "personal", gang = "gang" },
}

--@ The best player of a match. Every deed counts this much, equal ones are told apart by their damage
Config.MVP = {
    kill = 3,
    assist = 1,
    revive = 2,
    --@ The kill that ends a round
    closer = 2,
    death = -1,
    --@ false: only somebody of the side that won
    losers = true,
}

--@ Small awards. Nobody gets two, the first in the list is given first. stat is kills, deaths, assists, revives, damage, first (first kill
--@ of a round), best (most kills in one round) or clutch (won a round as the last one of their side). least is what it takes. The text
--@ is award_<name> in config.locale.lua
Config.Awards = {
    { name = "medic", stat = "revives", least = 2 },
    { name = "damage", stat = "damage", least = 100 },
    { name = "opener", stat = "first", least = 2 },
    { name = "survivor", stat = "clutch", least = 1 },
}

--@ Buffs the screen shows. seconds is how long one lasts, icon is "speed", "shield", "health", "power" or a picture address. items are
--@ items that give it when they are used. Other scripts show theirs with exports.raven_battleworld:setBuff(playerId, name, seconds)
Config.Buffs = {
    speed = { icon = "speed", seconds = 20, items = {} },
    shield = { icon = "shield", seconds = 20, items = {} },
    health = { icon = "health", seconds = 20, items = {} },
    power = { icon = "power", seconds = 20, items = {} },
}

--@ What a player sees of the other side. Off, the numbers never reach their game
Config.Enemies = {
    health = false,
    armour = false,
    buffs = false,
    --@ Every weapon they hold. Off, only the ones they already killed with in this match
    weapons = false,
}
