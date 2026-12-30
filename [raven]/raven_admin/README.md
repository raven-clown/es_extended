<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_admin</h1>
<p align="center">The staff panel: players, bans, giving, reports and the live anti-cheat feed.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/admin.webp" width="860" alt="The profile of a player in the staff panel"></p>
<p align="center"><sub>The profile of a player in the staff panel. The names and numbers are samples.</sub></p>

Staff panel for raven_core. Opens with F10 or `/admin`. The server checks every action. The panel only sends requests.

The panel uses the same look as raven_inventory and raven_garage: glass panels, item pictures and themed controls. A tab is only there for staff with a right that needs it:

| Tab | What it does |
| --- | --- |
| Players | Search online and offline players, open a profile and act on it |
| Give | Fill a cart with items, weapons and money, then give it to one player, a hand-picked group or everyone online |
| Group | Bring, heal, freeze or move picked players, everyone around you or everyone online |
| Tools | Noclip, god mode, invisible, super jump and other self tools, teleport to marker, vehicles, announcements, heal or revive everyone |
| World | Weather and time for the whole server |
| Reports | What players sent with `/report`, to claim and to answer |
| Flags | What the anti-cheat of raven_core sees, as it happens |
| Audit | Every action of the staff, from raven_logs |
| Staff | Everyone with a role, with their rank, status and hours on duty |

## Features

- Roles with a rank and a list of permissions. Staff can only act on people ranked below them and only give roles below their own
- The first owner comes from an ACE line in server.cfg. Everyone else is added from the panel
- Bans that hold:
  - every identifier the player has used (license, license2, steam, discord, fivem, xbl, live) and every hardware ID (the tokens from `GetPlayerTokens`) seen on their account
  - checked once per connection, before the player loads
  - a banned player who comes back on a new account with an old identifier is blocked, and the new identifiers and hardware IDs are added to the same ban
  - a machine with enough matching hardware IDs is blocked, whatever account it uses
  - temporary or permanent, online or offline, lifted with a reason
  - raven_core can ban through the `autoBan` export when an anti-cheat check or a secured event is set to `'ban'`, see [Automatic bans](#automatic-bans)
- Search by name, character name, server id, license, Steam, Discord, FiveM id, plate or ban number (`#31`)
- Player profile:
  - Steam or Discord profile picture
  - every identifier, each copied with one click, and the number of hardware IDs on record
  - all characters, play time, first and last seen, ping
  - money, job, items and weapons with pictures, vehicles of any character
  - edit money, job, items and weapons of any character, in game or not. Items can be put in, taken out or set to an amount; a weapon can be given with ammo, have its ammo set, or be taken away. A player in game sees the change at once, a character not in game gets it when they join
  - warnings, notes and ban history
  - one row of actions: go to, bring, send back, watch, freeze, move dimension, heal, revive, screenshot, give, warn, note, kick, kill, ban
  - for a player who is not online, bring becomes place: their next login puts them where you stand, or at the default spawn
  - the dimension (routing bucket) a player is in, when it is not the main one
- Storage, online or offline (needs raven_vault and raven_trunk):
  - every personal vault of a character and the trunk of each of their vehicles
  - click anything inside, then put in, take out or set the amount to an exact number; the panel shows the amount before and after
- Garage (needs raven_garage):
  - each vehicle shows if it is parked, out or impounded, and how many days a timed one has left
  - return picked vehicles to the garage, return every lost one at once, or delete picked vehicles
  - one button returns every lost vehicle on the server, for after a quick restart when players did not park in time. A vehicle counts as lost when it is marked out, not impounded and not in the world
  - send picked vehicles to the impound
  - move picked vehicles to another owner, found by server ID or character identifier. The panel shows who will get them before the hold
  - clear abandoned vehicles within a radius around you, in your dimension: owned ones go back to their own garage, the rest are deleted. Vehicles with someone inside, anything attached to a vehicle, and vehicles within 12 metres of an occupied one (a hitched trailer, a car on a flatbed) are left alone. Count first, then hold
- City on the profile: what the other scripts know about a character. A part whose script does not run is left out, and `Config.City` turns single parts or the whole tab off:
  - phone number, gang and rank, hours on duty in the last 7 days, shop points, bank accounts with balances, open bills, police record
  - what holds them right now: down, handcuffs, jail, warrant, community service, a battle room, carrying or being carried
  - with `city.free`: take off handcuffs, let out of jail, end community service, take out of a match, end carrying. With `city.bills`: cancel one bill (what was paid goes back) or clear all open ones. Each is held to confirm and written to the audit list. Jail, service and bills of their own character need somebody else
- Clothes (needs [raven_skin](../raven_skin/README.md) 1.0.0): the button on a profile opens its staff menu on the outfit of that player, the one on the Tools tab opens it to try pieces on and lock them
- History on the profile: every name the player has joined with and every character name, with first and last seen, and linked accounts that share an identifier or hardware ID, marked banned or online. IP only counts with the `ip` permission
- Player reports:
  - players send `/report <text>`, with a cooldown, a minimum length and a cap on open reports per player
  - staff with `reports` get a notice and a count on the Reports tab, claim a report, go to or bring the player, then close it with an answer the player sees
- Duty clock: staff switch on and off duty in the panel header. Staff managers see the time each staff member spent on duty over the last day, week or month
- Audit: every staff action from raven_logs in one list, searchable by text and by staff or player, with the details of each action
- Scheduled restarts at fixed times from config, or planned from the panel in minutes. Players get warnings at the times in `Config.Restarts.Warn`, everyone is saved, then the server shuts down for your restarter to bring it back. A planned restart can be cancelled
- Live anticheat feed: flags from raven_core appear in the Flags tab as they happen, with repeats of the same flag folded into one row. From each row, open the profile, watch, warn, kick or ban, or mark it handled for the other staff
- Saved screenshots: earlier screenshots of a player, kept by raven_logs, can be opened again from the profile
- Cart giving:
  - items, weapons with ammo, money and vehicles in one go, up to 25 lines
  - vehicles are permanent or for a number of days, with up to 5 copies per player, each with its own plate
  - to one player, up to 64 picked players, everyone within a radius of you, or everyone online
  - players who are not online can be found and picked too; they get it saved and receive it when they join
  - into the inventory or into each player's personal vault (needs raven_vault). What the vault does not accept or has no room for, such as bank money, goes to the player instead. Vehicles always go to the garage
  - a reason is required and written to the logs
  - hold to confirm. Giving to everyone or a large amount takes a longer hold and shows a warning
- Group actions on picked players, everyone within a radius (with a live list of who is in range) or everyone online: bring in a ring around you, send back, heal, revive, freeze, unfreeze, move to a dimension. Players at or above your rank are skipped, except for heal and revive
- Self tools: noclip (with its own key, HOME by default), god mode, invisible, super jump, fast run, fast swim, endless stamina, names over heads. Active tools show at the top right of the screen. The anticheat in raven_core is told about each tool, so staff are not flagged
- Teleport to the map marker, copy coordinates as `vector4`
- Vehicles: spawn by model name, repair, max tune, clean, delete
- Announcements shown at the top of every screen
- Heal or revive everyone online
- Remove one item or weapon from everyone: players online and offline, every vault and every trunk. Count first, then hold to remove. A name that is no longer in the item or weapon lists can be typed into the search, so weapons taken out of `config/weapons.lua` but still saved on players can be removed too. Players who are logging in or leaving at that moment are skipped and counted, so a second run catches them
- Vaults and trunks that are open on someone's screen update at once when the panel changes them
- Weather (15 types, blended in), time, frozen time and blackout, kept across restarts
- Set a player's job and grade
- Screenshot of a player on demand through raven_logs
- Every action is written to raven_logs under the `admin` category with the staff member and the target
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- oxmysql
- raven_logs (optional): logs and screenshots. Without it the panel works and actions are only in the server console
- [raven_notify](../raven_notify/README.md) (optional): announcements and the clock before a restart. Without it announcements show on the panel's own banner and there is no clock
- raven_inventory (optional): item pictures. Without it items show a plain icon

## Install

1. Put `raven_admin` in your resources and start it after raven_core, raven_lib and raven_logs:

   ```
   ensure raven_lib
   ensure raven_logs
   ensure raven_admin
   ```

2. Add yourself as owner in server.cfg (your license is in the `players` console command):

   ```
   add_ace identifier.license:xxxxxxxxxxxxxxxx raven_admin.owner allow
   ```

3. Optional: send admin logs to a Discord channel of their own:

   ```
   set raven_logs_admin "https://discord.com/api/webhooks/..."
   ```

4. Optional: profile pictures. Use `set`, never `setr`, so the keys stay on the server:

   ```
   set raven_admin_steam_key "your Steam Web API key"
   set raven_admin_discord_token "your Discord bot token"
   ```

   Without a Steam key the panel reads public Steam profiles one at a time. Without a Discord token Discord pictures are skipped.

5. If another resource already syncs weather and time, set `Config.World.Enabled = false`.

Tables are created on start.

## Upgrading from an older admin setup

`Config.StaffGroups` lists the raven_core groups only staff may hold (`admin` and `superadmin` by default). A player who holds one of these groups without a role that gives it is set back to `user` when they load. Before you start raven_admin, give every current admin a role in the panel, or set `Config.StaffGroups = {}` and manage groups yourself.

## Configuration

`config/config.general.lua`

| Setting | Default | What it does |
| --- | --- | --- |
| `Command`, `Key` | `admin`, `F10` | Command and default key |
| `NoClipKey` | `HOME` | Key for noclip. `""` leaves it unbound |
| `Roles` | owner, head, admin, mod, helper | Rank, permissions and optional raven_core group per role |
| `OwnerAce` | `raven_admin.owner` | ACE that makes someone owner without a database row |
| `StaffGroups` | admin, superadmin | Groups that only staff may hold |
| `Bans.TokenMatch` | 2 | Hardware IDs that must match one ban to block the machine |
| `Bans.Ip` | false | Also ban by IP. Off because net cafes and mobile data share addresses |
| `Bans.Link` | true | Add the new identifiers of a player caught by an old identifier to the same ban |
| `Bans.MaxDays` | 30 | Longest ban without `ban.permanent` |
| `Bans.Wait` | 10 | Seconds somebody who joins waits for the database when the server has just started |
| `Bans.LetIn` | true | When bans can not be read after that, let them in and check them as soon as it works. `false` turns them away with `Bans.Closed` |
| `Bans.Message` | | Text the banned player sees, with `{id}`, `{reason}`, `{until}`, `{by}` |
| `AutoBan.Enabled` | true | Take bans the core asks for. `false` makes the core kick and log instead |
| `AutoBan.Hours` | 0 | Length of an automatic ban, 0 = permanent |
| `AutoBan.By` | `Anticheat` | Shown as who gave the ban and at the start of its reason |
| `AutoBan.Resources` | `raven_core` | Resources allowed to call `autoBan` |
| `AutoBan.KickMessage` | | Shown when the ban can not be written and the player is kicked instead |
| `Reasons` | six common reasons | One-click reasons in the ban and kick forms |
| `Limits.Items`, `Limits.Ammo`, `Limits.Money` | 1000, 250, 10000000 | Most of one item, ammo or money in one line |
| `Limits.Players` | 64 | Most players picked by hand for one give or group action |
| `Limits.Radius` | 250 | Widest radius in metres for "everyone near me" |
| `Limits.Vehicles`, `Limits.VehicleDays` | 5, 365 | Most copies of one vehicle per give, longest timed vehicle |
| `Limits.Burst`, `Limits.Refill` | 20, 500 | Actions per staff member before they are slowed down |
| `World` | on, sunny, 12:00 | Starting weather and time, game minute length, blend time, weather list |
| `VehicleKeyHours` | 6 | Hours the key of a vehicle staff spawn works |
| `SpectateStopControl` | 177 | Control that ends watching a player while the panel is closed |
| `FrozenControls` | look, chat, talk | Controls a frozen player keeps |
| `Tools` | | Noclip speeds, distance and colours of names, how see-through invisible staff look, run and swim speed |
| `ItemImages` | raven_inventory's folder | Where item and weapon pictures come from. The convar `raven_item_images` overrides it with a `nui://` or `https://` path |
| `Avatars.Days` | 3 | Days before a profile picture is fetched again |
| `VehiclePlate` | `STF` | 3 or 4 letters at the start of plates on vehicles staff spawn. raven_core's `generatePlate` adds the digits (`STF 123`, `STF 1234`), so each spawn gets a plate nothing else uses |
| `GiveGarage` | `main` for every type | raven_garage garage per vehicle type for given vehicles and returned ones with no last garage |
| `AnnounceSeconds` | 10 | Seconds an announcement stays on screen |
| `AnnounceCooldown` | 5 | Seconds between two announcements of one staff member |
| `Limits.SweepRadius` | 300 | Widest radius in metres for clearing abandoned vehicles |
| `Reports` | on, `report`, 60 s | Command, cooldown, open reports per player, shortest and longest text |
| `Restarts.Times` | none | Daily restart times as `"HH:MM"` in server time, for example `{"06:00", "18:00"}` |
| `Restarts.Warn` | 30, 15, 10, 5, 1 | Minutes before a restart when players are warned |
| `Restarts.Countdown` | 5 | Minutes before a restart when a clock starts on every screen, `false` for none |
| `Feed.Keep`, `Feed.Window` | 200, 60 | Flags kept in memory, seconds in which repeats fold into one row |
| `Feed.Notify` | `duty` | In-game notice for new flags: `duty` (only staff on duty), `all` or `false` |
| `Logs` | all on | Log titles set to `false` are not written |
| `Notify` | 5 seconds | How long messages show, their title, or `false` to hide one |
| `Look` | | Size and colours of the panel |

The other files in `config`:

| File | What it sets |
| --- | --- |
| `config.database.lua` | Every query of the character and vehicle tables |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, jobs, messages and logs are reached in the framework |
| `functions/config.resources.server.lua` | How the panel talks to the garage, vault, trunk and clothes resources, and gives a vehicle key |
| `functions/config.city.server.lua` | What the City tab reads from the phone, gang, agency, shop, bank, billing, police, council, medic, battle and carry scripts, and what staff can do there. Put the exports of another script in here to use that one |
| `functions/config.functions.client.lua` | Hooks: messages, announcements, can the panel open, opened, closed, tools, heal, revive, vehicles |
| `functions/config.functions.server.lua` | Hooks: before and after every action of the panel, how a revive is done, bans, reports, duty, restarts |

To use another notification script, change `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

`config/config.locale.lua` holds the notification text and `Locale.UI`, which replaces any panel text listed in `web/src/lib/i18n.js`.

### Permissions

| Permission | Allows |
| --- | --- |
| `panel` | Open the panel, search and view players |
| `players.offline` | View players who are not online |
| `items.give`, `weapons.give` | Give items, give weapons |
| `items.remove` | Remove items and weapons |
| `money.edit` | Give, remove or set money |
| `purge` | Take one item or weapon away from every player, online and offline, and out of every vault and trunk |
| `everyone` | Give to, heal or revive everyone online at once |
| `kick`, `warn`, `note` | Kick, warn, add a note |
| `ban`, `ban.permanent`, `unban` | Temporary bans, permanent bans, lifting bans |
| `teleport` | Go to, bring, send back, teleport to the map marker, move the saved spot of an offline character |
| `heal`, `freeze`, `kill` | Heal and revive, freeze in place, kill |
| `spectate` | Watch a player |
| `job.set` | Change a player's job |
| `bucket` | Move players to another dimension |
| `storage`, `storage.edit` | Look inside vaults and trunks; put in, take out or set an amount |
| `self.tools` | Noclip and the other self tools |
| `vehicle` | Spawn, repair, tune and delete vehicles for yourself |
| `vehicle.give` | Give owned vehicles, permanent or timed |
| `vehicle.store` | Return a player's vehicles to the garage. With `everyone`, return every lost vehicle on the server |
| `vehicle.remove` | Delete a player's owned vehicles |
| `world`, `announce` | Weather and time, announcements |
| `staff.manage` | Add, remove or change staff below your rank |
| `screenshot` | Take a screenshot of a player and open saved ones |
| `vehicle.impound` | Send a player's vehicles to the impound |
| `vehicle.owner` | Move a player's vehicles to another owner |
| `vehicle.sweep` | Clear abandoned vehicles around you |
| `players.history` | Name history and linked accounts |
| `city` | The City tab of a player |
| `city.free` | Take off handcuffs, let out of jail, end community service, take out of a match, end carrying |
| `city.bills` | Cancel a bill, or clear all open ones |
| `clothes` | Open the clothes menu and try every piece on |
| `clothes.lock` | Lock pieces and colours there, choose who may wear them, unlock |
| `clothes.copy` | Look at the outfit of a player, wear it, keep it, take it as a text |
| `clothes.give` | Put a copied outfit on another player |
| `reports` | Read, claim and close player reports |
| `anticheat` | The live anticheat feed |
| `audit` | The audit list of staff actions |
| `restart` | Plan or cancel a server restart |
| `ip` | See IP addresses |

Group actions use the permission of the single action. Doing them to everyone online also needs `everyone`.

Money, job, items, weapons and the saved spot work on characters that are not in game as well, with `players.offline` and the permission of the action. While the change is written, raven_core holds the character (`holdCharacter`), so a login at that moment waits until the save is done and never loads old data over it. If the hold runs out before the write, nothing is written and the panel says the character is busy. A player who is leaving the server is treated the same way until their last save is done. Offline edits keep the same caps as the game: item counts and ammo (`Config.MaxAmmo`) never go past them, and taking money away never raises a balance or clears a debt.

## How a ban matches

On every connection the server reads the player's identifiers and hardware IDs and asks the database once for any live ban that holds one of them.

- One matching identifier blocks the player. The new account's identifiers and hardware IDs are added to that ban, and a `ban_linked` log is written. Other online accounts that hold the newly added identifiers are dropped
- `TokenMatch` matching hardware IDs block the machine. They do not add the new account to the ban, so a shared PC in a net cafe does not spread the ban to everyone who sits at it
- IP matches only when `Bans.Ip` is on, and never adds anything to the ban
- Owners, and staff ranked at or above the rank the banning staff member had when they gave the ban, are let in and a `ban_skipped` log is written. The rank is stored on the ban, so removing or demoting the staff member later does not free anyone they banned. Lifting a ban also needs a rank above that stored rank, unless you gave it yourself

The ban message shows the ban number for appeals.

If the database is not ready or does not answer while a player connects, they are let in rather than locking the whole server out. Their license is kept on a list and checked again every 15 seconds once the database answers; a banned player is then dropped and a `ban_late` log is written.

The hardware IDs are recorded every time a player joins. A player who has never joined since raven_admin was installed has none on record, and the profile says so. Banning them still bans the account, and their hardware IDs are added the first time they try to join.

### Automatic bans

raven_core calls `exports.raven_admin:autoBan(playerId, reason, detail)` when one of its anti-cheat checks, or a secured event of another resource, is set to `'ban'`. The ban is written like a panel ban, with every identifier and hardware ID, `AutoBan.By` as who gave it and a reason such as `Anticheat: explosion (type 4 scale 1.0, too many of this type)`, then the player is dropped and an `autoban` log is written. Only resources in `AutoBan.Resources` may call it.

Each player is acted on once until they leave. Staff are never banned this way, an `autoban_skipped` log is written instead. When the database is not ready or the ban can not be written, the player is kicked with `AutoBan.KickMessage` and an `autoban_failed` log is written. Automatic bans carry no staff rank, so any staff member with the `unban` permission can lift them (`ban.permanent` too for permanent ones).

### Rights in other scripts

`exports.raven_admin:can(playerId, permission, target)` on the server says whether a player has a permission of the panel, `true` or `false`. A script can use names of its own, add them to the roles in `Config.Roles`. With `target`, a server ID, it is only `true` for somebody ranked below the player, or for the player themself.

| Export | Side | |
| --- | --- | --- |
| `isOnDuty(playerId)` | server | Whether somebody of the staff has switched on duty |
| `setWeather(name)`, `setTime(hour, minute)` | server | For the whole server, `true` when it was done. With raven_weather running it does the work |
| `getWorld()` | server | `{ weather, hour, minute, freeze, blackout, types }`. This one and the two above are only there while `Config.World.Enabled` is on |
| `pauseWorld(on)` | client | `true` keeps this player out of the weather and the time of the server, for example inside a scene, until it gets `false` |

## Tables

| Table | Holds |
| --- | --- |
| `raven_admin_staff` | Staff roles by license |
| `raven_admin_players` | Identifiers, name, play time and first and last seen per license |
| `raven_admin_chars` | Characters per license, for search and profiles |
| `raven_admin_tokens` | Hardware IDs per license |
| `raven_admin_bans` | Bans with reason, staff, end time and how they were lifted |
| `raven_admin_ban_ids` | Every identifier and hardware ID on each ban |
| `raven_admin_notes` | Warnings and notes |
| `raven_admin_avatars` | Profile picture links per license |
| `raven_admin_names` | Player and character names per license with first and last seen |
| `raven_admin_reports` | Player reports, who claimed them and the answer |
| `raven_admin_duty` | Duty shifts per staff member |

## Performance

Measured on MariaDB with 300,000 players, 1,500,000 hardware IDs and 20,000 bans:

| Query | Median |
| --- | --- |
| Ban check on connect | 0.45 ms |
| Search by name prefix | 0.31 ms |
| Search by Discord id | 0.08 ms |
| Search by plate | 0.08 ms |
| Bans of a player | 0.22 ms |

Nothing on the server runs on a timer. Giving to everyone yields every 50 players. On the client, the self tools loop only runs while a tool is on, and the world sync checks once a second.

## Security

- Every request is checked on the server for the permission, the rank of the target and the shape of each value, and is rate limited per staff member
- A cart is checked line by line against the live item, weapon and account lists and the limits before anything is given
- The panel shows player text with text bindings only. Names and notes cannot run code or add markup
- Fonts and icons are bundled. The only outside pictures are profile pictures, and the server only accepts links on the Steam and Discord picture hosts
- Steam and Discord keys stay on the server
- Logs name the staff member and the target, so every change can be traced

## Building the panel

```
cd web
npm install
npm run build
```

`npm run dev` opens the panel in a browser with sample data.

## License

GPL-3.0, see the repository's LICENSE.
