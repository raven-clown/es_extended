# Changelog

All notable changes to raven_economy. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-14

### Added

- Shops configured per point as lists of offers: any mix of items and accounts given for any mix of items and accounts, with `sell` and `buy` short forms
- Normal shops, exchanges, daily missions and rotating missions from one config shape, replacing `r5x_economy` and `r5x_economyfish`
- Per player limits and shared stock that reset daily, weekly or never at a set time, stored in SQL (`raven_economy_usage`, created on start)
- Requirements per shop and per offer in the core format (jobs, grades, duty, groups, ranks, items), plus `level` through a hook
- Server checks on every trade: offer, amount, distance, requirement, limit, stock, inputs held and room for outputs; rate limit and one trade at a time per player
- Trades move everything or nothing: each step is checked by its result and undone on failure
- Trade logs to raven_logs (`economy`) or `ESX.DiscordLog`, and the core item ledger place `economy:<shop>`
- Price guide with waypoints to shops and gathering spots
- New Svelte 5 UI in the raven glass style shared with raven_inventory and raven_garage: tabs, search, offer cards, detail pane, amount stepper, skeleton loading and browser mock data
- `getRemaining` and `resetUsage` exports, `economy_reset` command
