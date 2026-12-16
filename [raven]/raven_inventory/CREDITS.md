# Credits

Where each part of raven_inventory came from. If something of yours is used here and is missing or wrong, open an issue and it will be fixed.

## Origin

| Project | Authors | What it gave |
| --- | --- | --- |
| raven_inventory (private server version) | Ekdanai Kummee | The look (`web/src/styles/raven.css`, `img/assets`), the hotbar, the drop countdown, favorites and the search feature. The Lua was rewritten for this core and the UI was moved from jQuery to Svelte |

## Projects used as references

Studied for layout. No code was copied.

| Project | Authors | What it shaped |
| --- | --- | --- |
| NC Inventory | NC | Config split into `config/` with one file per topic, hook functions in `config/functions/`, filter tabs with Iconify icons, separate game and UI locale tables |
| [ESX Legacy](https://github.com/esx-framework/esx_core) | ESX Framework | The give, drop and use events this UI calls, and the player data it reads |
| [Cfx.re documentation](https://docs.fivem.net) | Cfx.re | NUI messages and callbacks, key mappings, resource KVP, state bags |

## UI packages

Bundled into `html/` by the build.

| Project | Authors | License | Use |
| --- | --- | --- | --- |
| [Svelte](https://github.com/sveltejs/svelte) | Rich Harris and the Svelte contributors | MIT | UI components |
| [iconify-icon](https://github.com/iconify/iconify) | Vjacheslav Trushkin | MIT | Icons. Icon data is loaded from the Iconify API when the UI first shows an icon |

## Build tools

Used to build `web/` into `html/`, not shipped.

| Project | Authors | License |
| --- | --- | --- |
| [Vite](https://github.com/vitejs/vite) | Evan You and the Vite contributors | MIT |
| [@sveltejs/vite-plugin-svelte](https://github.com/sveltejs/vite-plugin-svelte) | dominikg and the Svelte contributors | MIT |

## Fonts

Loaded from Google Fonts at runtime.

| Font | Authors | License |
| --- | --- | --- |
| [Bai Jamjuree](https://fonts.google.com/specimen/Bai+Jamjuree) | Cadson Demak | OFL-1.1 |
| [Noto Sans Thai](https://fonts.google.com/noto/specimen/Noto+Sans+Thai) | Google | OFL-1.1 |
