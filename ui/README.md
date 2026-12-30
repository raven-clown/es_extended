<p align="center"><a href="../README.md"><img src="../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">UI tokens</h1>
<p align="center"><a href="../README.md">All resources</a> | <a href="../CONTRIBUTING.md">Contributing</a> | <a href="../SECURITY.md">Security</a> | <a href="../docs/tests.md">Test results</a> | <a href="../tools/README.md">Tools</a></p>

`tokens.css` is the design source for the raven web pages that run in a normal browser: colors (dark and light), radii, shadows, fonts and motion. Each of them keeps a copy next to its own styles, and `node tools/unit/run.js` fails when a copy drifts from this file.

Copies:

- `[raven]/raven_logs/web/tokens.css`

## In the game

`depth.css` is the look of the windows in the game: the window with two edges and light from its corners (`.r-win`, with `.r-lit` or `.r-cap` for the bars of light), the sunken part inside (`.r-well`), cards (`.r-card`), discs, pills, tabs, bars and the button that does it (`.r-go`). A page loads it before its own styles and keeps a copy that a test compares with this file. raven_garage and raven_market are the ones to start a new page from.

Copies:

- `[raven]/raven_admin/web/src/styles/depth.css`
- `[raven]/raven_agency/web/src/styles/depth.css`
- `[raven]/raven_alljob/web/src/styles/depth.css`
- `[raven]/raven_ambulance/web/src/styles/depth.css`
- `[raven]/raven_banking/web/src/styles/depth.css`
- `[raven]/raven_battleworld/web/src/styles/depth.css`
- `[raven]/raven_billing/web/src/styles/depth.css`
- `[raven]/raven_crafting/web/src/styles/depth.css`
- `[raven]/raven_economy/web/src/styles/depth.css`
- `[raven]/raven_gameshop/web/src/styles/depth.css`
- `[raven]/raven_gangsystem/web/src/styles/depth.css`
- `[raven]/raven_garage/web/src/styles/depth.css`
- `[raven]/raven_garden/web/src/styles/depth.css`
- `[raven]/raven_hub/web/src/styles/depth.css`
- `[raven]/raven_hud/web/src/styles/depth.css`
- `[raven]/raven_inventory/web/src/styles/depth.css`
- `[raven]/raven_market/web/src/styles/depth.css`
- `[raven]/raven_menu/web/src/depth.css`
- `[raven]/raven_minigames/web/src/styles/depth.css`
- `[raven]/raven_notify/web/src/styles/depth.css`
- `[raven]/raven_police/web/src/styles/depth.css`
- `[raven]/raven_process/web/src/styles/depth.css`
- `[raven]/raven_radiolist/web/src/depth.css`
- `[raven]/raven_rewards/web/src/styles/depth.css`
- `[raven]/raven_travel/web/src/styles/depth.css`
- `[raven]/raven_skin/web/src/styles/depth.css`
- `[raven]/raven_voice/web/src/styles/depth.css`

Pages without the copy have their own dark glass tokens in `web/src/styles`: a see-through outer ring (`--frame`, `--frame-ring`), panels at about 72% (`--glass-panel`) and lightly tinted cards (`--glass-card`), with menus and dialogs kept solid. All of them share the accent, the curve and the motion rules below.

## Items with a number of uses

The bar with what is left in an item is the same on every page. `uses.js` asks the core for the list, `UsesBar.svelte` draws the bar and `pieces.svelte.js` keeps the list for every part of a page. A page puts `UsesBar` with `over` into the component that draws the picture of an item, takes the picture from `picturesOf`, and its manifest loads `@raven_core/lib/itempieces.lua`. Copies are in `web/src/lib` and `web/src/components`, and a test compares them with these files:

- `raven_admin`
- `raven_crafting`
- `raven_economy`
- `raven_gameshop`
- `raven_gangsystem`
- `raven_inventory`, without `pieces.svelte.js`
- `raven_market`

## Motion

One curve, `--ease`, with no overshoot. Closing is faster than opening.

| Token | Use |
| --- | --- |
| `--dur-press` 150ms | button press scale |
| `--dur-fast` 180ms | text swaps, closing menus and toasts |
| `--dur` 250ms | opening menus, sliding tabs, icon swaps |
| `--dur-slow` 400ms | numbers popping in, cards resizing |

Rules:

- Animate `transform` and `opacity`. Never `transition: all`.
- Blur only small text or icons, 2px at most. At most one `backdrop-filter` layer on screen.
- Stop looping animations while the UI is hidden.
- Every duration drops to 0 under `prefers-reduced-motion`.
- Bind text with `textContent` or framework text bindings only, never HTML strings.
