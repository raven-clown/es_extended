<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_skin</h1>
<p align="center">A creator, clothes, hair and faces, a wardrobe, and pieces only for some people.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/skin.webp" width="460" alt="A shop for clothes"></p>
<p align="center"><sub>A shop for clothes. The names and numbers are samples.</sub></p>

Everything a character wears, on raven_core: a creator for new characters, shops, a wardrobe, pieces only for some people, and a staff menu that locks a piece while you look at it. A panel at the side of the screen shows the parts, the character stays in full view.

It takes the place of clothing menus, barber shops and wardrobe scripts. Stop those first. raven_core keeps owning the skin, so everything that reads `users.skin` works as before.

## Features

- A creator for new characters: body, parents, face, hair and first clothes
- Shops for clothes, hair, masks, hats, glasses, jewellery and faces. More are a few lines in the config, with their own parts, prices, place and people who may use them
- The price is always on the screen. Every changed part can be taken back on its own, or all of them at once
- Drag to turn the character, the wheel comes closer, buttons go to the head, the body, the legs and the feet. A light, and other players nearby can be hidden while you look
- Pieces are found by number or by a name you give them. Pictures of your own can stand in for the numbers
- A wardrobe with names, a limit of slots, more slots for money, and sending an outfit to somebody nearby who has to accept it
- Pieces or single colours only for a job and grade, a gang, a rank or an item
- A staff menu: try every piece on, lock it right there, a searchable list of all locks, and copying the outfit of a player
- Every part can be turned off on its own
- Exports, events and hooks for other scripts, and logs

## The server decides

- The game of a player only shows what is tried on. What is bought is checked again on the server: the shop, the distance, who may use it, the piece, the locks, the price and the money
- Taking the money and writing down what it was for is one step in the database. When something fails before that, nothing is taken. When it fails after it, the clothes are written later, also after a crash, and nobody pays twice
- An outfit out of the wardrobe or from somebody else goes through the locks again when it is put on
- Whoever leaves, dies or runs out of time in the middle of a shop keeps the old clothes and gets the camera, the controls and the other players back. The same when the resource stops, and when a script for handcuffs calls the client export `block(true)`
- A piece somebody already wears stays when it is locked later. It can not be put on again after it was taken off

## Requirements

- raven_core 3.19.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_admin](../raven_admin/README.md) 1.13.0 | Rights for the staff menu by role and rank, and buttons that open it. Without it the groups in `config.staff.lua` count |
| [raven_gangsystem](../raven_gangsystem/README.md) | Locks and shops for a gang. Without it nobody is in one |
| [raven_notify](../raven_notify/README.md) | Messages and the text at a shop |
| [raven_logs](../raven_logs/README.md) | Logs, from 1.21.0 in a category `clothes` of their own. Without it they go to the Discord logs of the core |
| [raven_useitems](../raven_useitems/README.md) 2.6.0 | The item `card_reskin` opens the creator again |

## Install

1. Stop every other script for clothes, barbers and wardrobes.
2. Add it to `server.cfg` after the resources it uses:

   ```
   ensure raven_lib
   ensure raven_core
   ensure raven_skin
   ```

3. Look at the places and prices in `config/config.shops.lua` and `config/config.prices.lua`.
4. In raven_core, turn off the ways old clothing scripts use, when none of yours needs them: `ClientOutfits = 'deny'` and an empty `Edit.Zones` in `config/skin.lua`, `LegacySkinSave = false` in `config/compat.lua`. They know nothing of prices.

The tables are made on the first start, or run `sql/raven_skin.sql` yourself.

`Edit.NewCharacter` in raven_core has to stay `true` for the creator. While raven_skin does not run, or with `creation = false`, the slider menu of raven_core opens for a new character as before.

When an identity or multicharacter script asks a new player something first, set `Edit.NewCharacter = false` in raven_core and let that script call the export `openCreation` when it is done. Otherwise both open at the same time.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Key, side and size of the panel, camera, light, times, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.shops.lua` | The shops: parts, places, who may use them, blips, markers, prices of their own |
| `config.prices.lua` | What a changed part costs everywhere |
| `config.wardrobe.lua` | Slots, their price, sending, wardrobes outside of shops |
| `config.locks.lua` | Locks that are part of the config |
| `config.staff.lua` | The command of the staff menu and who may use which button |
| `config.pieces.lua` | Names of pieces |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, and how the framework, the gangs and the staff rights are asked |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colours and sizes.

### Another shop

```lua
Config.Shops.clothes_vip = {
    like = "clothes",
    label = "Tailor",
    points = vector3(-1450.7, -236.6, 49.8),
    prices = { torso = 900, pants = 700 },
    pay = { "bank" },
    who = { ranks = { vip = 1 } },
}
```

`like` takes everything of another shop except its places. A shop without `points` is only opened by a script.

### Pictures

`Config.Pictures = { path = "nui://my_clothes/", ext = ".png" }` shows `male/torso/12.png` for the twelfth jacket. A piece without a picture keeps its number.

## Locks

`who` is written the same way everywhere, for shops, locks and wardrobes:

```lua
who = { jobs = { police = 2 }, gangs = { "HWK" }, ranks = { vip = 1 }, items = { "gold_card" } }
```

One of them is enough, with `all = true` every one has to be right. An item has to be carried, it is not taken.

- A lock counts for a whole piece or for some of its colours. When several locks are on the same piece and colour, somebody has to pass all of them
- Locks in `config.locks.lua` can only be changed there. Locks staff make are in the database and count at once, also for whoever has a panel open
- The numbers of pieces move when you add or remove clothing packs. Look at your locks again after that
- Uniforms and outfits raven_core puts on top have rules of their own and are not looked at. When an old script puts single locked pieces on for a while, `locks.guard` takes them off again

## Staff menu

`/clothes`, or the buttons in raven_admin.

| Page | What it does |
| --- | --- |
| Try and lock | Every piece of every part. Lock the piece or only its colour, choose who may wear it, unlock |
| Locks | All of them, with a search. Look at one, change who it is for, unlock it. Those out of `config.locks.lua` say so and can only be looked at |
| Copy | The outfit of a player: wear it, give it to somebody, keep it in your wardrobe, or take it as a text for a config |

Each button has a right of its own in `config.staff.lua`. With raven_admin nobody copies or changes a player who is ranked as high as they are or higher. What staff put on themself or give to others does not ask for locks and costs nothing, and an outfit is only given to somebody with the same body. What was given can be taken back while the menu is open. Everything is written to the logs with who did it to whom.

## Exports

On the server. What changes something answers `true`, or `false` and a key of `config.locale.lua` that says why. Call them in a thread, most of them wait for the database.

| Export | |
| --- | --- |
| `open(player, shop)` | Opens a shop from anywhere. Who may use it still counts |
| `openWardrobe(player)` | Only the outfits, for houses and clothing racks |
| `openCreation(player, again)` | The character creator. `again = true` for a character that was finished before, the hooks and `raven_skin:created` pass it on |
| `openStaff(player, target)` | The staff menu, with the outfit of `target` first. Rights count |
| `close(player)` | Not the character creator |
| `isOpen(player)` | The name of the shop, `"wardrobe"`, `"creation"`, `"staff"` or `false` |
| `getShops()` | `{ name, label, parts, points, prices }` of each |
| `mayUse(player, shop)` | Without the distance |
| `buy(player, shop, changes, pay)` | Buys from anywhere, `changes` such as `{ torso_1 = 5, torso_2 = 0 }`, `pay` `"cash"` or `"bank"`. Price and locks count |
| `getOutfits(player)` | `{ id, name, sex, clothes }` of each |
| `saveOutfit(player, name)` | Keeps what the player wears. The second value is its id |
| `giveOutfit(player, name, clothes, sex)` | Puts an outfit into a wardrobe, for example one a script sells |
| `renameOutfit(player, id, name)`, `deleteOutfit(player, id)` | |
| `wearOutfit(player, id)` | Locks count |
| `sendOutfit(player, id, target)` | Asks somebody nearby |
| `getSlots(player)`, `addSlots(player, count)` | More slots without paying, below zero takes them away |
| `mayWear(player, part, piece, colour)` | `true` for a piece without a lock |
| `getLocks()` | `{ id, sex, part, piece, colour, who }` of each lock staff or scripts made, colour `-1` is all of them |
| `lock(sex, part, piece, colour, who)` | Locks a piece, or gives a locked one another rule. `sex` is `"male"` or `"female"`, `colour` `nil` for all. A list of grades, `duty` and `all` only work in the config, with them it answers `bad_lock`. The second value is its id |
| `unlock(id)` | |

```lua
exports.raven_skin:lock("male", "torso", 55, nil, { jobs = { police = 0 } })
exports.raven_skin:giveOutfit(source, "Race day", { torso_1 = 4, torso_2 = 1, pants_1 = 10, shoes_1 = 7 })
```

On the client: `open(shop)` for a shop the player stands at, `close()`, `isOpen()`, `getShops()` with those the player can use now, and `block(true)`, which keeps the panels closed until the same script calls `block(false)` or stops.

The events of the server are listed in `config/config.events.lua`, the hooks in `config/functions/`. A `Will` hook stops something before it happens, the others run after it.

## Performance

No loop runs while no panel is open, apart from the points of raven_lib near a shop. The lists of pieces are counted in the game of the player and are not sent. Locks travel when a panel opens and when the job of the player changes, after that only the one lock that changed. The server only sends numbers and codes, the texts are in the client.

## Building the panel

```
cd web
npm ci
npx vite build
```

`npx vite` shows it in a browser with made up data. Your own `custom.css` belongs in `web/public` then, a build writes the one in `html` again.
