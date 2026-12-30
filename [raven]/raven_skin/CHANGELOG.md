# Changelog

All notable changes to raven_skin. Versions follow [semantic versioning](https://semver.org).

## [1.2.2] - 2026-12-30

### Changed
- An item with a number of uses is counted with all its pieces. Needs raven_core 3.22.0 or newer. In a config you already changed, copy the counting function from the new `config.framework.client.lua`

## [1.2.1] - 2026-12-29

### Changed
- An open panel takes [raven_hud](../raven_hud/README.md) off the screen while it runs. In a config you already changed, copy `Config.Hooks.Opened` and `Config.Hooks.Closed` from the new `config.functions.client.lua`

## [1.2.0] - 2026-12-29

### Changed
- A deeper look for the shops, the wardrobe, the character creator and the clothes of the staff: two edges and light from the corners, round buttons, tabs and fields, lit tiles
- The camera buttons and the offer of an outfit let the game show through
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working. The margin to the edge of the screen is `--away` there now, it was `--edge`

## [1.1.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.0] - 2026-12-27

In a config you already changed, copy `Config.FrameworkMakeRoom` from `config/functions/config.framework.client.lua`. Without it an open inventory stays open behind a panel

### Added
- `openCreation(player, again)`: with `again = true` the hooks `Creating` and `Created` and the event `raven_skin:created` say that the character was finished before, so a starter outfit is given only once. raven_useitems 2.6.0 uses it for `card_reskin`

### Changed
- raven_logs 1.21.0 has the category `clothes`, it does not have to be added by hand any more

### Fixed
- An open inventory is closed before a panel opens

## [1.0.0] - 2026-12-26

### Added
- A creator for new characters in the place of the slider menu of raven_core, which still opens when this one is turned off or does not run
- Shops for clothes, hair, masks, hats, glasses, jewellery and faces, with a price for each part, prices for each shop, payment in cash or from the bank, and who may use them
- Turning, zoom, a camera for each part of the body, a light, hiding other players nearby, and a search by number or name
- A wardrobe: name, keep, wear and delete outfits, buy more slots, and send an outfit to somebody nearby who has to accept it
- Locks on pieces or single colours for a job and grade, a gang, a rank or an item
- A staff menu for locking pieces while trying them on, a list of all locks, and copying the outfit of a player, with a right for each button
- Exports, events and hooks on the client and the server
