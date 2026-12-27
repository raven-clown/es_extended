# Changelog

All notable changes to raven_vault. Versions follow [semantic versioning](https://semver.org).

## [2.14.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [2.14.0] - 2026-12-25

A config from before works. In one you already changed, copy `WillMove` from the new `config.functions.server.lua` when raven_billing runs on your server.

### Added
- With raven_billing, cash a player needs for their open bills goes into no vault, from another vault neither. Items, black money and taking out stay free. `Config.Features.guard` of raven_billing turns it off, and without raven_billing nothing changes

## [2.13.0] - 2026-12-25

A config from before works. For the vaults of gangs copy `config/functions/config.groups.server.lua` and the entries `gang` and `gang_boss` of the new `config.vaults.lua`.

### Added
- Vaults of a group, `group = true` in `config.vaults.lua`: one for each gang of raven_gangsystem 1.5.0, or of your own script. The group says who opens it, what each member may do, how big it is and how much one of them may take out in a day
- `config/functions/config.groups.server.lua` with the hooks `GroupsOf`, `GroupRights`, `GroupLevel`, `LeftInGroup` and `TookFromGroup`
- Exports `groupKinds`, `groupVaults` and `dropGroup`, and the event `raven_vault:group` when something was moved in one
- The vaults `gang` and `gang_boss`, in the list of the bank
- `getHistory` gives the number of lines of a full page as a second value

## [2.12.0] - 2026-12-23

A config from before works. In one you already changed, copy `Config.FrameworkDead` from the new `config.framework.server.lua`, without it only the game of the player checks that they are alive.

### Added
- Logs say who did it, to whom and with which vault, so raven_logs 1.9.0 shows them in the history of the player and of the owner, and on the page of the vault
- Log `Vault open` when somebody opens a shared vault or one of somebody else, kept by raven_logs only, and `Vault wipe`. `Config.Logs` turns them off
- `Config.SharedListed`: the most vaults of other people in the list of one place
- `Config.FrameworkDead`: the server checks that a player is alive before a vault opens

### Changed
- Needs raven_lib 1.10.0

## [2.11.0] - 2026-12-23

A config from before works as it is, with the same vaults, ids and exports. Everything below is optional per vault.

### Added
- `create`: players get more vaults of a kind for a price, with conditions and a limit per player, or none
- `automatic = false`: a kind of vault nobody has until it is created
- `share`: the owner lets others in and picks what each may do: put in, take out, use at crafting tables, read the history, manage. Taking someone out closes the vault for them at once
- The `craft` right: a member can use what is in the vault at a crafting table without being able to take it out, or the other way round. `craft` on a vault switches that off or sets a grade per job, left out it follows `take`
- `levels`: upgrades with more capacity and slots, each with its own price. A vault without `levels` has none
- `perPlayer` and `share.joins`: how many vaults of a kind one player can have or be in, for example one family vault, their own or the one they joined
- `users`: how many can use a vault at the same time. A craft that takes from it counts, and `idle` closes it for someone who does nothing with it. The list says which vaults are in use
- Someone who is let into a vault accepts first: `Config.Invite`, `Config.Hooks.Invited`, and `ask = false` in `share` to leave it out
- `Config.Features`: creating, sharing, levels, names, crafting, deleting and the limit of users can each be turned off for all vaults. What is off is gone from the screen
- Names for vaults, with `Config.Names` for the length and blocked words
- History in the vault: who put in or took what and when, by person and by kind. What a crafting table used or gave back stands apart. `Config.History` sets how long it is kept
- `Config.Points`: places that open several kinds of vaults or only some, and `vaults` on a location for the same. The player picks from a list
- Two vaults open next to each other with `Config.Two`, and moving things straight from one into the other
- Moving everything at once and moving what fits of a stack, with a message about what stayed (`Config.MoveAll`)
- `manage` and `history` by job and grade for shared vaults
- `icon` per vault
- Hooks `WillCreate`, `OnCreated`, `WillUpgrade`, `OnUpgraded`, `WillShare`, `OnShared`, `WillDelete` and `OnDeleted`
- Exports `createVault`, `vaultInfo`, `vaultsOf`, `setLevel`, `addMember`, `removeMember` and `getHistory`, and a third argument for `openVault` with the id of one vault
- Export `usableVaults(playerId, vaultName)`: every vault of a kind the player may use at a crafting table. `takeFor` and `returnFor` work with each of them
- Exports `holdVault` and `releaseVault`: a script that uses a vault for a while counts as somebody using it
- Export `moveOwner(oldIdentifier, newIdentifier)`: created vaults and memberships follow a player to a new identifier
- Logs `Vault create`, `Vault upgrade`, `Vault share`, `Vault rename`, `Vault delete` and `Vault move`

### Changed
- `canTake` and `takeFor` ask for the `craft` right. A config without `craft` gives the same answers as before
- The message says what is in the way: the weight or the slots of the vault, the weight of the bag or the limit of the item. A `config.locale.lua` from before keeps the old two messages
- Three new tables, `raven_vault_owned`, `raven_vault_members` and `raven_vault_history`, are created on start. The `raven_vault` table did not change
- Without the new parts in `config.database.lua` the vault runs as before and says once which options stay off
- The new screens need the new `config.inventory.client.lua`. An older copy opens one vault at a time
- Needs raven_lib 1.8.0 and raven_inventory 1.15.0

## [2.10.1] - 2026-12-23

### Changed
- The text of a point tells raven_notify where the point is, so it can float over it: `Config.Prompt.place = "world"` in raven_notify 1.2.0

## [2.10.0] - 2026-12-23

### Added
- Export `canTake(playerId, vaultName)`: the storage id when the player may take from that vault right now. raven_crafting uses it to take ingredients from vaults
- Exports `takeFor` and `returnFor`: take something out for a player and put it back, with the rules, hooks and log of the vault
- `getVault(id, vaultName)` with the name of a vault leaves out what may not be stored there

## [2.9.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of vaults
- A failed save is printed with the reason
- Needs raven_core 3.7.0

## [2.8.0] - 2026-12-22

### Changed
- `ShowText`, `HideText` and `Progress` use `raven_notify` while it runs, before `esx_textui` and `esx_progressbar`. To get this in a config you already changed, copy the three hooks from the new `config.functions.client.lua`

## [2.7.0] - 2026-12-22

### Added
- `config.database.lua`: the table and every query of the vaults
- `Config.Hooks.Notify`, `ShowText` and `HideText` are written out in `config.functions.client.lua`, so another notification or text UI script goes in one place. `EnteredPoint` and `ExitedPoint` run when a player steps into or out of a point
- Hooks `Opened`, `Closed`, `WillMove`, `Progress`, `PropSpawned` and `PropRemoved` on the client, `OnOpened`, `OnClosed` and `WillMove` on the server
- Vaults take a `cost` (an item used up to open it), an `openTime`, a `title` over the point and a `ped`
- `Config.AdminGroup` and `Config.UseWhileDead`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Logs`: turn one kind of log off

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0
- Copy the new config files together with the code: `config.database.lua` and the new `functions/*.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

## [2.6.0] - 2026-12-20

### Fixed
- The admin command to open a player's personal vault always answered that you have no access. An admin can take anything out of it and can only put in what that vault's lists allow
- The count on an open personal vault now updates when another script changes its contents
- With two people looking at one vault, a move no longer changes the other one's header

### Changed
- Every framework and inventory call moved into `config`: `config.events.lua` and `config/functions/config.framework.*.lua`, `config.inventory.client.lua`. Copy these new files together with the code; your own config files need no change
- Vault rules moved to `shared/domain/vault.lua`, with tests for them and for the server and client behaviour

## [2.5.0] - 2026-12-20

### Changed
- Needs raven_core 3.1.0, the version the storage library relies on
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.0.0. The storage and points libraries now load from `@raven_lib/` instead of `@raven_inventory/lib/`, and the manifest depends on raven_lib. The SQL, the `raven_vault` table and the stored data are the same, nothing to migrate. Start raven_lib before raven_vault

## [2.4.1] - 2026-12-18

### Changed
- Credits and notes no longer name outside projects

## [2.4.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name, and raven_inventory 1.9.0, whose shared storage library calls the core by that name. The core export and the manifest dependency now use `raven_core`

## [2.3.1] - 2026-12-13

### Fixed
- After a cold start the vault showed `0 / 500` and weighed every item as 0, and the "needs an item" message showed the raw item name, because the item list was read before the core loaded it. Items now come from the shared storage library, which refreshes them on `esx:ready`. Needs raven_inventory 1.7.0 and es_extended 2.9.0
- In `count` mode stored weapons did not count toward capacity: a vault holding only weapons showed `0 / 500` and took any number of them. Each stored weapon now counts as 1 and a full vault refuses more. Vaults already over capacity keep what they hold but take nothing new until they drop below it. In `weight` mode weapons still weigh nothing
- Stored weapons show one card each with their own ammo, and players pick which one to take (raven_inventory 1.7.0)

## [2.3.0] - 2026-12-13

### Changed
- Opening a vault sends counts only and every move sends only the entries that changed (raven_inventory 1.6.0). With 200 item kinds: 11.23 KB to 3.52 KB per open, 11.25 KB to 0.04 KB per move. Needs raven_inventory 1.6.0 and es_extended 2.8.0

## [2.2.0] - 2026-12-13

### Added
- `purge(kind, name, dry?)` takes one item or weapon out of every vault, saved or loaded, and returns `{ stores, total }`. With `dry` it only counts. Anyone who has a vault open sees the change at once.

## [2.1.1] - 2026-12-13

### Changed
- The once a second access check and every item move fetch only the player fields they use from es_extended instead of the whole player.

## [2.1.0] - 2026-12-13

### Added

- `personalIds` and `fits` exports
- Personal vaults take bound items whose rule allows it, shared vaults never do

## [2.0.0] - 2026-12-13

Rewritten for this core. Vaults now show in raven_inventory.

### Added

- Any number of personal and shared vaults in `config/config.vaults.lua`
- Grade needed to take things out of shared vaults
- Capacity by count or weight, and slot limits
- Several copies of the same weapon, with tint kept
- Admin command to open a player's personal vault
- Hooks in `config/functions/`
- Migration script from the old tables

### Changed

- One table, `raven_vault`, keyed by a readable id (`player:<identifier>`, `society:police`)
- Changed vaults are saved together every few seconds in one query instead of one query per move
- Unused vaults leave memory after ten minutes instead of every vault loading at start
- Markers are drawn only near a vault, props are streamed by distance

### Removed

- Random vault serials and the owner table
- Server-specific code: the fightclub key, raven_core search calls, old notification calls, the old Discord log calls
- The client `actionItems` and `closevault` exports

### Security

- The server picks the vault and its id. The client only says which location it stands at
- Allowed lists are enforced on the server
- Distance, job and item are checked on every move and every second
- Amounts must be whole numbers from 1 to 2,147,483,647
- Each vault no longer starts its own save thread
