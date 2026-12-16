# Credits

Where each part of raven_garage came from. If something of yours is used here and is missing or wrong, open an issue and it will be fixed.

## Origin

| Project | Authors | What it gave |
| --- | --- | --- |
| raven_garage (private server version) | Ekdanai Kummee | Garage, pound and store points, the card layout with fuel and engine bars, the VIP pound discount, event vehicles and the old exports. Rewritten for this core and moved from jQuery to Svelte |

## Projects used as references

Studied for layout. No code was copied.

| Project | Authors | What it shaped |
| --- | --- | --- |
| NC Garage | NC | Garage, impound and store point definitions in separate files, per garage options and prices, transfer between garages, vehicle naming |
| [ESX Legacy](https://github.com/esx-framework/esx_core) | ESX Framework | `owned_vehicles`, vehicle properties and OneSync vehicle spawning in the core |
| [Cfx.re documentation](https://docs.fivem.net) | Cfx.re | Server-side vehicle creation, entity ownership, NUI messages and callbacks |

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
