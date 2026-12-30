<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_gangsystem</h1>
<p align="center">Gangs, families and clubs with ranks, stories, a monthly ranking and a council.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/gangsystem.webp" width="860" alt="The page of a gang"></p>
<p align="center">
  <img src="../../docs/media/ui/gangsystem-ranking.webp" width="860" alt="The ranking of the month">
</p>
<p align="center"><sub>The page of a gang, the ranking of the month. The names and numbers are samples.</sub></p>

Gangs, families, clubs and other groups next to the job. Each has a tier, ranks with rights, a badge, a history and a page of its own. A council looks after all of them from the same window, and other scripts ask who is in which gang and what they may do.

```lua
if exports.raven_gangsystem:hasRight(playerId, "kick") then ... end
```

## Features

- Types of gangs, one small file each: gang, family, MC and women come with it. A type has its own tiers, ranks, room for members and conditions, such as only women
- Tiers with room for members and reserves. The council can give a single gang more or less room
- Ranks with rights. The leader changes the names and rights of the ranks in the game
- Invitations with a yes or no on the screen. The server checks everything again when the answer comes
- Leaving, being taken out, giving the lead away, reserves with a limit of their own
- Days to wait before joining a gang again, different for leaving, being taken out and a gang that was disbanded
- A filter for members who were away for 7, 14 or 30 days
- A board with every gang by type and tier, with search
- A ranking with a board for each type and one for citizens in no gang, by month and all time. Points come from other scripts or from the council, and everybody reads who got how many and why
- Prizes for the best of a month: items, money, weapons and vehicles, set in the config or in the game, seen by everybody beforehand
- A council with its own pages: gangs, who has to wait, the ranking, who is in the council with what each grade can do, and a log nobody can delete in the game
- Stories: fights two gangs agree on, with a contract, points and an end of their own. The council draws them up, everybody can look at them
- A win rate with the last results on the page of the gang, the board and the page of the council
- A bar on top of the screen for a start, new points and an end
- Vehicles the gang uses together, lent by a member or given to the gang, with who has which one, who may take it and what happened to it
- Vaults for each gang, with rights by rank, a size by tier, who put in and took out what, and a limit for a day when you want one
- Tickets of the gang, from items members hand in or from other scripts, and a shop that takes them for items, money, weapons and vehicles
- Welfare members sign for together. What they reach goes into a store of the gang, and who has the right hands it out
- Members see each other on the map, and every gang has a radio channel nobody else gets on. The tag of the gang above the head is possible
- A history for each gang: who came, left, was moved up and changed what. The gangs a player was in before
- Disbanded gangs can be brought back with their members for some days
- Protection until a date and marks such as a blacklist, for other scripts to ask about
- Badges made of the tag, a shape and a colour, or a logo of its own the gang uploads as a PNG, with every size of it to look at before saving. A fee, days to wait and a yes of the council are possible. Logos from a folder or from sites you allow are possible as well
- Items and a job for members, for scripts that go by those
- One switch for each of these in `config/config.general.lua`. What is off is nowhere in the window, the server refuses it and nothing of it runs. A type or a tier can turn off more
- Changes show up in open windows at once. Nobody has to close and open them
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

A bank account is not part of this version.

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.10.0 or newer
- oxmysql

[raven_logs](../raven_logs/README.md) is used when it runs. Without it the logs go to the Discord logs of the core.

Vehicles need [raven_garage](../raven_garage/README.md) 3.4.0 or newer. Without it their tab, rights and history are not in the window. [raven_keys](../raven_keys/README.md) 1.7.0 and [raven_trunk](../raven_trunk/README.md) 1.13.0 see to it that only the person who took a vehicle out last locks it and opens its trunk. The shop sells vehicles only while raven_garage runs.

These are used when they run, and what needs them is not there without them:

| Resource | For what |
| --- | --- |
| [raven_vault](../raven_vault/README.md) 2.13.0 | Vaults of the gang |
| [raven_squad](../raven_squad/README.md) 1.1.0 | Members on the map |
| [raven_radiolist](../raven_radiolist/README.md) 1.1.0 | The radio channel |
| [raven_playersname](../raven_playersname/README.md) | The tag above the head, off at the start |

## Install

1. Start it after raven_lib. The tables are made when it starts, `sql/raven_gangsystem.sql` is only needed when the database user may not create tables

```
ensure raven_lib
ensure raven_gangsystem
```

2. Make a job `council` with the grades 0 to 3, or write another job into `Config.Council.jobs`. Admins of the core can do everything of the council without it
3. Open the window with `K` or `/gang`, go to Council and found the first gang. Players change the key in the key bindings of FiveM

For a colour and a time to keep of its own in raven_logs add a line to `Config.Categories` there:

```lua
gang = { webhook = "raven_logs_gang", color = "orange", keep = 180 },
```

## Turning things off

`Config.Features` in `config/config.general.lua` has one switch for each feature. Off counts for everybody:

| Off | What is gone |
| --- | --- |
| `window` | The whole window with its key and command. The exports still work |
| `board`, `council` | The page |
| `create`, `disband`, `invite`, `leave` | The button and the request |
| `kick`, `promote` | The buttons of the members. The council still can, when its grade has the right |
| `ranks` | Changing names and rights in the game. The ranks of the config still count |
| `reserve` | Reserves. Those there were are full members until it is on again |
| `wait` | Nobody has to wait, and the page of the council for it |
| `notice`, `history`, `profile`, `seen` | The text, the page, the earlier gangs, when somebody was here |
| `protect`, `marks` | Protection and marks, also from what the exports say |
| `story` | Stories, with their page, exports and everything below. The clock has nothing to do for them |
| `winrate` | The win rate, the last results and sorting the board by it |
| `banner` | The bar on top of the screen |
| `stake` | The stake in the contract |
| `ranking` | The ranking, with its page, exports and everything below. Points that were given stay until it is on again |
| `rankLog` | The log of the points for everybody. The council still reads it |
| `rankPeople` | The board of the citizens |
| `prizes` | What the best of a month win. Off at the start |
| `cars` | Vehicles of the gang, with everything below. Lent ones go back to their owners |
| `carLend`, `carGive` | One way of putting a vehicle in. With both off none go in, and those that are there stay |
| `carRules` | Setting who may take which vehicle. Everybody with the right takes every one |
| `carLock` | Locking a vehicle to the gang |
| `carHistory` | What happened to each vehicle |
| `vault` | Vaults of the gang, with everything below. What is in them stays until it is on again |
| `vaultHistory` | Who put in and took out what |
| `vaultLimit` | How much a member takes out in a day. Off at the start |
| `vaultAnywhere` | Opening a vault from the window, wherever the player is. Off at the start |
| `map` | Members on the map for each other |
| `radio` | The channel of the gang |
| `names` | The tag above the head. Off at the start |
| `bank` | The rights for the account of the gang, with the one below |
| `bankBills` | The right to pay bills from it |
| `tickets` | Tickets and the shop. What a gang has stays until it is on again. Off at the start |
| `shop` | The shop, which needs `tickets`. Without it the tab only has the tickets. Off at the start |
| `welfare` | Signing, the store and its tab. What is in the store stays until it is on again. Off at the start |
| `colorOwn` | Any colour for a gang, from a picker or as a code such as `#3f78c8`. Without it only those of `Config.Colors` |
| `logo` | Logos, with everything below. Every gang has its badge then, and its logo again when it is on. Off at the start |
| `logoUpload` | A PNG of the gang. Off at the start |
| `logoLink` | A link to a picture on a site in `Config.LogoHosts`. Off at the start |
| `cards`, `job` | Off at the start |

A type turns off more for itself, and so does a tier:

```lua
AddType("crew", {
    label = "Crew",
    features = { reserve = false },
    tiers = {
        { name = "Big", members = 20 },
        { name = "Small", members = 6, features = { history = false } },
    },
})
```

`story` works for a type or a tier too: their gangs get no new story then, and one that is open goes on until it is over. It can not turn on what is off in `Config.Features`. A value that does not work is named in the console when the resource starts, and never gives anybody more rights.

## Add a type

Put a file into `config/types`. Everything it leaves out comes from `Config.Defaults` in `config/config.types.lua`:

```lua
AddType("club", {
    label = "Club",
    most = 10,
    require = { sex = "f" },
    tiers = { { name = "Open", members = 12, reserve = 2 } },
    ranks = {
        { name = "leader", label = "Chair", rights = "all" },
        { name = "member", label = "Member", rights = { "seen" } },
    },
})
```

The names of a type, a tier and a rank are saved in the database. Change the `label` as often as you like, and keep the `name` once gangs exist. The first rank is the leader, the last one is for new members.

## Rights

| Right | What it allows |
| --- | --- |
| `invite` | Ask somebody to join |
| `kick` | Take out members with a lower rank |
| `rank` | Move members up and down, up to one below the own rank |
| `reserve` | Make members with a lower rank reserves, and back |
| `seen` | See when members were here |
| `notice` | Write the notice |
| `edit` | Change what `config/config.fields.lua` leaves to the gang, out of the box the badge and the logo |
| `history` | Read the history |
| `car_take` | Take out vehicles of the gang |
| `car_put` | Put own vehicles into the gang |
| `car_remove` | Take vehicles out of the gang |
| `car_rules` | Set who may take which vehicle |
| `car_lock` | Lock a vehicle to the gang |
| `vault_open` | Open the vaults, and see how full they are and who moved what. The three below need it |
| `vault_put` | Put things in |
| `vault_take` | Take things out |
| `vault_craft` | Use what is in them at a crafting table, without taking it out |
| `bank_see` | See the account of the gang |
| `bank_in` | Put money in |
| `bank_out` | Take money out, also by a transfer |
| `bank_bill` | Pay bills from the account. It does not allow taking money out |
| `bank_manage` | Change the name, colour, notices and PIN of the account. It does not allow taking money out |
| `ticket_trade` | Hand in items for tickets |
| `shop_buy` | Buy with the tickets of the gang |
| `welfare_take` | Take things out of the welfare store. Signing needs no right |
| `reward_take` | Take what the gang won in the ranking |

The rights for vehicles are there while raven_garage runs, the ones for the vaults while raven_vault runs, the ones for the account while raven_banking runs. The account itself belongs to raven_banking, which asks for the rights. `bank_bill` needs raven_billing next to it. Until there are versions of both that know gangs, these rights can be set and do nothing. Giving the lead away, the page with the ranks and disbanding belong to the leader. Add a right for your own script to `Config.Rights`, it shows up on the page with the ranks while the resource runs. With a list like `{ "my_shop", "my_bank" }` all of them have to run:

```lua
{ group = "gang", name = "smuggle", label = "Start a smuggling run", resource = "my_smuggling" },
```

```lua
if exports.raven_gangsystem:hasRight(playerId, "smuggle") then ... end
```

## Stories

A story is a fight between two gangs over some days. The council draws up the contract on the page Stories: both gangs, a name, how many fights, how points count, the points to win, the place of the first fight, start, end and a stake. The stake is only written down, no money moves.

It starts at its time and is over when a gang reaches the points to win or when the time is up. Then the higher score wins, and the same score is a draw. The council pauses it, ends it early or cancels it, and a pause moves the end by as much. Points can be corrected later too, the results of both gangs follow, and the history has who changed what.

- A gang has one story at a time, `most` allows more
- A protected gang can not be drawn into one
- The leader can not disband with an open story. When the council disbands, the story is cancelled
- `lock` keeps members from joining or leaving during a story, it is off at the start

The win rate is won stories out of those won and lost. Draws and cancelled ones are in the row of results only. `rate.days` counts the last days instead of all, `rate.least` hides it until there are enough.

Points from another script, such as one that sees who is still standing:

```lua
exports.raven_gangsystem:addScore(storyId, { [gangId] = 1 }, "round:" .. roundId)
```

The last argument is a number or text of your own. The same one again for the same story does not count twice, so it is safe to send it again after an error.

## Ranking

Every type has a board of its own, and citizens in no gang have one too, person by person. The names in `Config.Ranking.groups` say what points are for, such as zones, stories and events, and the page shows each of them or all together. A script gives points like this:

```lua
exports.raven_gangsystem:addPoints(gangId, 10, "zone", "Zone held", "zone-512")
exports.raven_gangsystem:addCitizenPoints(playerId, 5, "event", "Race won")
```

The last argument is a number or text of your own. The same one again for the same gang does not count twice.

- `reset = "month"` starts the board at zero on the first of every month, `"never"` counts on. The points of each month and all of them together are kept either way, and older months can be looked at with the place everybody had
- The log says who got or lost how many points, what for, why and when. For points by hand it says council or admin. The name is only there for the council and admins
- The council gives and takes points and resets a board, a kind of points or one gang, always with a reason. A reset stands in the log, nothing of the log goes away
- Points can not go below zero
- Who joins a gang is off the board of the citizens. Their points wait until they are in no gang again

### Prizes

`Config.Prizes.places` is what the places win, `prizes` in the file of a type replaces it, and `people` is for the citizens. Admins change it in the game on the page of the council, where items, money, weapons and vehicles are picked by picture and name. Pictures come from the folders `images` in `config/config.vault.lua` and `config/config.garage.lua`. Only vehicles of a type with a garage in `Config.Prizes.garage` can be picked. Everybody sees the prizes beforehand.

- The points of the month decide, also with `reset = "never"`. When the month is over, the places and what they win are fixed. When the server was off at that moment, it happens at the next start
- A member with `reward_take` takes it on the page Ranking, once. A vehicle goes to the garage of the gang, the rest to who takes it. What does not fit stays
- `days` is how long it waits, 0 is for ever
- Something apart from the places is given on the page of the council too, with a reason
- Only admins set prizes and give rewards. With a table in `Config.Prizes.council` council members with the right `prize` do too, up to the numbers in it
- Everybody reads who won what, for which place, and who took it when

## Vehicles

Members put their own vehicles into the gang on the tab Vehicles, and take them out and store them at any garage like their own.

- Lent: it stays the property of the member, who takes it back whenever they want, also while somebody drives it. It goes back when they leave
- Given: it belongs to the gang and stays when they leave
- Only the person who took a vehicle out last locks it and opens its trunk. That ends when it is stored, when somebody else takes it out and when they leave the gang
- Who may take a vehicle is everybody with the right, or a rank and those above it, with single members beside them
- A given vehicle can be locked to the gang. Then nobody takes it out of the gang, the leader neither, until an admin unlocks it
- A rented vehicle can not go in, and one with an end date can only be lent. While a vehicle is in a gang it can not be sold, rented out or given to anybody
- The leader can not disband while a vehicle is outside

When a gang is disbanded, lent vehicles go back at once. Given ones wait as long as the gang can be brought back, then `Config.Garage.gone` says whether the last leader gets them or they are deleted. Locked ones wait for an admin, who finds them below the gang on the page of the council.

`cars` in a tier says how many fit. Garages for certain gangs only, and whether a trunk has to be empty, are set in raven_garage.

## Vaults

raven_vault keeps what is in them and shows them in the inventory. This resource says whose they are and what each member may do. The vaults `gang` and `gang_boss` come with it and stand at the places of the bank in `config/config.vaults.lua` there. Add one like this:

1. A vault with `group = true` in `config/config.vaults.lua` of raven_vault, with its places, size and `levels`
2. Its name in `vaults` in `config/config.types.lua`, or in the file of one type. `least` leaves it to a rank and those above it

```lua
vaults = {
    { name = "gang" },
    { name = "gang_boss", least = "deputy" },
},
```

- `vault` in a tier is which entry of `levels` counts, 0 is the size a vault starts with. When a gang goes down a tier nothing is lost: what is over the size can be taken out
- With `vaultLimit` on, `Config.Vault.perDay` says how much a rank takes out by hand in a day of the server, all vaults of the gang together. Leaving and coming back does not start a new day. Crafting does not count
- With `vaultAnywhere` on, the window has a button that opens the vault where the player stands. `Config.Vault.blocked` has the places where it does not
- The council sees every vault of a gang and its history, and opens none
- The leader can not disband while something is in a vault, or while raven_vault is stopped for a moment. When the council disbands, the vaults wait as long as the gang can be brought back, and then they are deleted with what is in them

## Tickets and shop

Tickets belong to the gang and stay when members come and go. `Config.Tickets.trade` in `config/config.shop.lua` lists the items members hand in for them, and it is empty at the start. A script that rewards a gang gives them:

```lua
exports.raven_gangsystem:addTickets(gangId, 5, "Zone held")
```

`Config.Shop.goods` is what every type sells, `shop` in the file of a type replaces it. Each entry is an item, an account, a weapon or a vehicle with a price in tickets:

```lua
{ item = "med_bandage", count = 10, price = 5 },
{ weapon = "WEAPON_PISTOL", ammo = 50, price = 60, level = 2 },
{ vehicle = "baller2", price = 400, level = 3, to = "both" },
```

- `level` is the `shop` a tier needs. Gangs below it see the entry with the tier it takes
- `to` of a vehicle is `gang`, `buyer` or `both`. One for the gang stands in its garage, counts for `cars` of the tier and can be locked like any other
- New cars stand in `Config.Shop.garage`, a name of `config/garages` in raven_garage. A boat, aircraft or heli needs its `type` and a `garage` of its own
- Items, money and weapons go to the member who buys. When they do not fit or can not be handed over, the tickets stay
- An item, account or weapon the server does not have is named in the console and not sold

## Welfare

`config/config.welfare.lua` has levels with a number of signatures and the things a gang gets for them. Members sign in the window, each of them once in a round, and a level with enough signatures goes into the welfare store at once.

- A round is a week, a month or one time only. Leaving for another gang and signing there again does not work in the same round
- `days` is how long somebody has to be in the gang first
- `welfare` in a tier is how many levels its gangs can reach
- Members with `welfare_take` take things out for themselves, all of it or a part, and hand it on. Everybody in the gang sees what is left and who took what
- What is not taken out stays for the next rounds
- The leader can not disband while something is in the store. When the council disbands, the store and the tickets wait as long as the gang can be brought back, and then they are deleted

## Map, radio and tag

Members who are on the server see each other on the map, with the tag and the colour of the gang. How they look is the squad `gang` in `config/squads/teams.lua` of raven_squad.

Every gang has a channel from `Config.Radio.first` to `last`, in the order they were founded. Only its members get on it, and who leaves the gang is taken off. The same channels have to be `private` in `config/config.channels.lua` of raven_radiolist, as they are there from the start. The page of the gang shows the number, a click goes to it.

`names` puts the tag above the head with raven_playersname. Everybody who sees the name then sees which gang they are in, so it is off at the start.

## Who changes what

`config/config.fields.lua` has a line for the name, the tag, the colour, the badge (`shape`) and the logo of a gang:

```lua
Config.Fields = {
    name = { by = "gang", price = 50000, from = "gang", days = 14, ask = true },
    tag = "council",
    color = "nobody",
    shape = "gang",
}
```

| | |
| --- | --- |
| `by` | `"council"` for the council alone, `"gang"` for the members with the right `edit` as well, `"nobody"` for neither. A line that is only this word is enough. Other scripts change every field |
| `price` | What a change costs |
| `from` | Who pays: `"gang"` for the account of the gang in raven_banking, or `"money"`, `"bank"` or `"black_money"` of the member |
| `days` | Days between two changes. Without it the hours of `Config.EditHours` count |
| `ask` | The council looks at it first, and others see it after the yes |

Out of the box the name, the tag and the colour are for the council, the badge and the logo for the gang, and nothing costs anything. A type in `config/types` and a tier in it can have `fields` of their own, where only what is different has to stand:

```lua
AddType("crew", {
    label = "Crew",
    fields = { name = "gang" },
    tiers = {
        { name = "Big", members = 20, fields = { name = { price = 100000 } } },
        { name = "Small", members = 6 },
    },
})
```

- The council never pays, never waits and never asks.
- The form has only the fields somebody may change. The server looks at every field again and refuses the whole save when one of them is not allowed.
- Several fields with a price in one save are one payment for each account. What could not be saved or paid stays as it was. When the bank can not say whether it took the money, the gang keeps the change and the bank is asked again for about 20 minutes and after the next start.
- With `ask` it is paid with the yes, by the account of the gang or by whoever asked, who has to be online, in the gang and still allowed to change it then. It costs what it cost when it was asked for, also when the gang got another tier since. How often somebody can ask in an hour is `hourly` in `config/config.logo.lua`.
- Whoever founds a gang chooses its first name and tag in any case, and the rest where members may change it for free and at once.
- A line with a mistake is named in the console, and members do not change that field until it is right. A price, days or `ask` for a field members do not change is named too.

A config from before 1.9.0 with `Config.LogoBy`, `logoFee`, `logoWait` or `logoAsk` works on for the logo until it has a line here.

## Logos

A gang without a logo has a badge of its tag, a shape and a colour. A logo stands alone, without a badge around it, in the window, on the bar and in what other resources get. There are three ways to one, each with its own switch, and all of them need `logo`:

| Way | What it needs |
| --- | --- |
| A file of the server | A picture in `html/logos` and its name in `Config.Logos` |
| A link | `logoLink` and the site in `Config.LogoHosts` |
| An upload | `logoUpload`, numbers in `config/config.logo.lua` |

Who may set one, and what it costs, is `logo` in [`config/config.fields.lua`](#who-changes-what).

An upload is a PNG with a transparent background, square, 512 x 512 and 512 KB at most. The form says so and shows the logo in every size it has in the game before it is saved. A larger picture is made smaller and one that is not square gets a transparent edge. One that is too small is refused. The server looks at the file again and gives it a name of its own.

The form opens the file window of the computer. Not every game client may show it, so keep one of the other two ways on until you have seen it work on yours.

Files are in `uploads` in this resource. Keep that folder when you update. For many players a store that speaks the S3 protocol is better, `config/functions/config.logos.server.lua` says how to write it into `server.cfg`, and the three functions there can be your own. Files no gang uses are deleted.

Players upload to this server and read from it at the address they joined with. Behind a proxy, and for other resources on the server that want the address of an uploaded logo, set `url` in `config/config.logo.lua`.

## The council

`Config.Council.jobs` says which grade of which job can do what. A grade has everything the grades below it have.

| Right | What it allows |
| --- | --- |
| `see` | The page itself, every gang and its members |
| `create` | Found gangs |
| `edit` | Everything in the form of a gang: name, tag, colour, badge, logo, tier, room and marks |
| `edit_name`, `edit_tag`, `edit_color`, `edit_shape`, `edit_logo` | Only this one field, for a grade without `edit` |
| `add`, `kick`, `rank` | Take members in and out, change ranks and leaders |
| `wait` | End the days somebody has to wait |
| `protect` | Protect a gang until a date |
| `disband`, `restore` | Disband a gang and bring it back |
| `story` | Draw up a contract, change it, start, pause, end and cancel a story |
| `score` | Set the points of a story |
| `points` | Give and take points of the ranking |
| `reset` | Set points of the ranking back to zero |
| `prize` | Set prizes and give rewards, only with a table in `Config.Prizes.council` |
| `ask` | Say yes or no to what gangs want to change, for fields with `ask = true` |
| `logo` | The same for logos alone |
| `log` | Read what the council did |

A member of the council can not change the gang they are in, found one for themselves, take themselves in, end their own wait, touch a story their gang is in, disband the gang on the other side of it, change the points of their gang, or reset the board and set the prizes of its type. `ownGang` allows it, and admins may. `at` limits the page to a place, `duty` to people on duty.

## Exports

### Server

`player` is a player id or an identifier, `gangId` the number of a gang. What changes something returns `true` or a number, or `false` and the key of a text in `config.locale.lua` that says why. These exports ask for no rights. Who joins still has to fit the rules, such as the room in the gang.

| Export | What it does |
| --- | --- |
| `isReady()` | True once all gangs were read. The event `raven_gangsystem:ready` says the same |
| `getGang(player, type)` | The gang somebody is in with their rank, or `nil`. `type` is optional |
| `getPast(player, limit)` | `now` with every gang somebody is in and `past` with the ones before: when they came and went, why, by whom. Waits for the database, `nil` until `isReady` |
| `hasRight(player, right)` | |
| `hasRightIn(player, gangId, right)` | For `Config.OnePerType`, where somebody can be in more than one |
| `areTogether(a, b)` | Whether two players are in the same gang |
| `getInfo(gangId)`, `findGang(tag)` | |
| `getGangs(type)` | All gangs, or those of one type |
| `getMembers(gangId)` | All members, the highest rank first |
| `getOnline(gangId)` | Player ids of the members who are here |
| `isProtected(gangId)`, `hasMark(gangId, mark)` | |
| `getWait(player)`, `clearWait(player, by)` | Until when somebody can not join, and ending it |
| `create({ type, tier, name, tag, color, shape, most }, leader, by)` | Gives the number of the gang |
| `addMember(gangId, player, by)` | |
| `removeMember(gangId, player, reason, days, by)` | |
| `setRank(gangId, player, rank, by)` | `rank` is a number, 2 is the one below the leader, or its name |
| `setLeader(gangId, player, by)`, `setReserve(gangId, player, on, by)` | |
| `edit(gangId, fields, by)`, `setTier(gangId, tier, by)` | `fields` is `{ name, tag, color, shape, logo, tier, most, marks }` with what changes. It is free, and also changes what is for `"nobody"` |
| `protect(gangId, till, by)` | `till` is a unix time, `nil` ends it |
| `disband(gangId, by)`, `restore(gangId, by)` | |
| `getStory(storyId)`, `getStories(gangId)` | One story, or all that are not over. `gangId` is optional |
| `getRecord(gangId)` | `won`, `lost`, `draw`, `cancelled`, `last` such as `"wwld"` and `rate` from 0.0 to 1.0, `nil` without a result |
| `addScore(storyId, points, ref, by)` | More points while a story runs. `points` is `{ [gangId] = 1 }`, for one gang or both |
| `setScores(storyId, points, ref, by)` | The points as they are now, also for a story that is over |
| `getTypes()` | Types with their tiers and ranks |
| `getCars(gangId)` | The vehicles of a gang with `plate`, `state` (`garage`, `out` or `pound`), `place`, `given`, `locked`, `with`, `since`, `last` and `by` |
| `lockCar(gangId, plate, on, by)` | Locks a given vehicle to the gang, `false` unlocks it. The gang may be a disbanded one |
| `getCarGangs(identifier)`, `mayTakeCar(gangId, identifier, plate)` | What raven_garage asks |
| `getRadio(gangId)` | The radio channel of a gang, or `nil` |
| `getTickets(gangId)` | The tickets of a gang, `nil` while `tickets` is off for it |
| `addTickets(gangId, amount, reason, by)` | Gives what the gang has then. What is over `Config.Tickets.most` is left out. `reason` stands in the history |
| `removeTickets(gangId, amount, reason, by)` | Takes all of them or none |
| `addPoints(gangId, amount, group, reason, ref, by)`, `removePoints(...)` | Points of the ranking. Answers how many counted, below 0 when they were taken, or `true, "counted"` for a `ref` that was there before. `reason`, `ref` and `by` can be left out |
| `addCitizenPoints(player, amount, group, reason, ref, by)`, `removeCitizenPoints(...)` | The same for somebody in no gang. In a gang it is `false, "in_gang"` |
| `getPoints(gangId, group, ever)`, `getCitizenPoints(player, group, ever)` | Points and place on the board as it is now, with `ever` all time. Without `group` all together |
| `getRanking(type, group, month)` | The first 100 of a board, `"*"` is the one of the citizens. `month` is like 202612, 0 is all time |
| `getVaultGangs(identifier)`, `vaultRights(gangId, identifier, vault)`, `vaultLevel(gangId, vault)`, `vaultLeft(gangId, identifier, vault, kind, name)`, `tookFromVault(gangId, identifier, vault, kind, name, amount)` | What raven_vault asks and tells |

`by` is a name for the history and can be left out.

A gang is a table with `id`, `type`, `tier`, `name`, `tag`, `color`, `shape`, `logo`, `members`, `reserves`, `leader`, `created`, `protected` and `marks`. `getGang` adds `rank`, `rankName`, `rankLabel`, `reserve`, `joined` and `isLeader`. `logo` is an address an `<img>` can use as it is, and `nil` for a gang without one. For an uploaded one the server has to know its own address, see `url` in `config/config.logo.lua`.

A story is a table with `id`, `name`, `state` (`waiting`, `running`, `paused`, `ended` or `cancelled`), `a` and `b` with `id`, `type`, `name` and `tag`, `scoreA`, `scoreB`, `winner` (the number of the gang), `fights`, `need`, `count`, `place`, `stake`, `from`, `till`, `ended` and `by`.

### For a shop of its own

raven_market and raven_economy show the shop, the items for tickets, the welfare or the rewards at places on the map. The window of the gangs then leaves that part out, until they stop. Without them everything is in the window. Another resource does the same with these, and each of them looks at the player and their rights again:

| Export | What it does |
| --- | --- |
| `takeOver(part)`, `giveBack(part)` | `part` is `shop`, `trade`, `welfare` or `rewards`. It ends by itself when the resource that asked stops |
| `marketGangs(playerId)` | The gangs of a player with their tickets, `on` for what is on and `may` for what the player may do |
| `payTickets(playerId, gangId, price, thing, ref)` | Takes the tickets, `thing` is `{ kind, name, count }` for the history. The same `ref` again takes nothing and answers `true, "counted"`, or `false, "returned"` when they were given back |
| `returnTickets(ref)` | Gives them back once, asking again answers `true, "counted"`. `false, "no_ref"` when nothing was paid, `false, "no_gang"` when the gang is gone for good, `false, "failed"` when the database did not answer or tickets are off, ask again later |
| `giveGangVehicle(playerId, gangId, model, { type, garage, plate })` | A new vehicle for the gang, answers the plate. With `plate` it gets that one, up to 8 capital letters and numbers. `false, "plate_taken"` when a vehicle has it already |
| `getWelfare(playerId, gangId)`, `signWelfare(playerId, gangId)`, `takeWelfare(playerId, gangId, kind, name, count)` | |
| `getRewards(playerId, gangId)`, `takeReward(playerId, gangId, id)` | What waits, and handing it over. Without a `gangId` it is what the player won as a citizen |

`kind` is 1 for an item, 2 for an account, 3 for a weapon and 4 for a vehicle.

### Client

| Export | What it does |
| --- | --- |
| `open(page)`, `close()`, `isOpen()` | `page` is `mine`, `board`, `rank`, `story` or `council` |
| `block(on)` | Keeps the window shut, for a cutscene. Every resource lifts only its own |
| `hideBanner(on)` | Keeps the bar with the points of a story off this screen. Every resource lifts only its own, and one that stops lifts it too. What was missed does not come later |
| `getGang(type)` | The own gang, or `nil`. For showing something, rules belong on the server. `logo` is an address for an `<img>`, or `nil` |
| `getGangs()` | All of them, for somebody in one of each type |

### Events on the server

| Event | Arguments |
| --- | --- |
| `raven_gangsystem:ready` | |
| `raven_gangsystem:created`, `disbanded`, `restored`, `removed` | gang |
| `raven_gangsystem:joined` | gang, identifier, player id or `nil` |
| `raven_gangsystem:left` | gang, identifier, player id or `nil`, `left`, `kicked` or `disbanded` |
| `raven_gangsystem:rankChanged` | gang, identifier, player id or `nil`, rank, reserve |
| `raven_gangsystem:changed` | gang, what changed |
| `raven_gangsystem:storyStarted` | story |
| `raven_gangsystem:scoreChanged` | story, the points before as `{ a, b }` |
| `raven_gangsystem:storyEnded` | story, also when it was cancelled |
| `raven_gangsystem:tickets` | gang, how many it has now, how many came or went. Not for what was bought, that has the next one |
| `raven_gangsystem:bought` | gang, `{ kind, name, count, price, to, plate }`, identifier |
| `raven_gangsystem:welfare` | gang, the level it reached |
| `raven_gangsystem:points` | gang, how many came or went, what for, reason |
| `raven_gangsystem:citizenPoints` | identifier, how many came or went, what for, reason |
| `raven_gangsystem:pointsReset` | type or `"*"`, the number of the gang or `nil` for the whole board, what for or `nil`, whether it was all time |
| `raven_gangsystem:month` | the month that is over like 202612, the winners as `{ type, id, place }` |
| `raven_gangsystem:reward` | gang or `nil` for a citizen, `{ kind, name, count }`, identifier of who took it |
| `raven_gangsystem:market` | the number of the gang, `tickets`, `welfare` or `rewards`: something changed there. For a citizen `false`, `rewards` and the player id |

On the client `raven_gangsystem:gang` comes with the own gang, or `nil`, whenever it changes.

## Your own rules

`config/functions/config.functions.server.lua` has a function for each moment. `WillJoin`, `WillLeave`, `WillCreate`, `WillName`, `WillDisband`, `WillPutCar`, `WillBuy` and `WillSign` run before it happens and can say no with a reason:

```lua
Config.Hooks.WillName = function(actor, name, tag, gang)
    if name:lower():find("police", 1, true) then
        return false, "That name is taken by the police"
    end
    return true
end
```

## How much it costs

Measured outside the game with 500 gangs, 15,000 members, 4,000 stories that are over, 150 that run and 2,000 players online:

| What | Cost |
| --- | --- |
| Reading everything at the start, without the time of the database | about 0.1 seconds |
| Memory on the server | about 14 MB |
| `hasRight`, `areTogether`, `getGang` | under 0.005 ms, they read memory only |
| Opening the window | under 0.1 ms, about 2 KB |
| The whole board with 500 gangs | under 1 ms, about 73 KB, once. After that only what changed |
| The page Stories with 150 running ones | under 1 ms, about 29 KB |
| New points while 200 players look at the stories | about 1 ms, about 50 KB for all of them together |
| A change while 200 players look at the board | about 1 ms, about 26 KB for all of them together |

Nothing runs on the client while the window is closed, unless `Config.Places` has places in it. The server sleeps until the next story, protection or disbanded gang is due, ten minutes at most.

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | The switches, key, places, colours, names, badges, marks, founding, how long things are kept, logs |
| `config/config.fields.lua` | Who changes name, tag, colour, badge and logo, what it costs, days and the yes of the council |
| `config/config.members.lua` | Invitations, days to wait, who hears about what |
| `config/config.council.lua` | Who is in the council and what they can do |
| `config/config.story.lua` | What a contract starts with, locks, the bar, the win rate |
| `config/config.ranking.lua` | What points are for, the reset, what the places win |
| `config/config.garage.lua` | Vehicles: how many fit, what happens to them after a gang, pictures |
| `config/config.vault.lua` | Vaults: lines of the history, the limit for a day, where the window opens none |
| `config/config.shop.lua` | Tickets, what they are given for, what the shop sells |
| `config/config.welfare.lua` | The round and the levels of the welfare |
| `config/config.together.lua` | The map, the radio channels and the tag |
| `config/config.logo.lua` | Uploaded logos: size, how many in an hour, where they are |
| `config/config.types.lua` | Rights, and what a type has when its file does not say it |
| `config/types/*.lua` | One type each |
| `config/config.locale.lua` | All texts |
| `config/config.events.lua` | Event names of the framework |
| `config/config.database.lua` | Tables and queries |
| `config/functions` | Framework and your own rules |

## Build the page

`html/` is ready to use. To change the page:

```
cd web
npm ci
npm run dev
npm run build
```

`npm run dev` is the window in the browser with made up data. `?page=board`, `?page=rank`, `?page=story`, `?page=council`, `?as=member`, `?as=alone`, `?wait`, `?invite`, `?banner=1`, `?view`, `?council=0`, `?council=see,edit_color`, `?admin`, `?types=1`, `?away=shop,trade`, `?logo=upload,link`, `?fields=name:gang:50000:bank:14:ask,shape:nobody`, `?asks=name,logo`, `?still=name`, `?theme=%23e5484d` and `?off=history,reserve` (features turned off) change what it shows.

## Tests

```
node tools/unit/run.js "[raven]/raven_gangsystem/tests/client_test.lua" "[raven]/raven_gangsystem/tests/domain_test.lua" "[raven]/raven_gangsystem/tests/goods_test.lua" "[raven]/raven_gangsystem/tests/logo_test.lua" "[raven]/raven_gangsystem/tests/ranking_test.lua" "[raven]/raven_gangsystem/tests/server_test.lua" "[raven]/raven_gangsystem/tests/story_test.lua"
node --test "[[]raven]/raven_gangsystem/web/tests/*.test.mjs"
```
