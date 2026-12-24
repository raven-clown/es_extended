# Contributing

Bug reports and pull requests are both welcome.

## Reporting a bug

Open an [issue](https://github.com/raven-clown/es_extended/issues/new/choose) with the bug report form. The core version, the FXServer artifact and the console log are what usually decide how fast it gets fixed. Remove webhooks, license keys and IP addresses from logs first.

Security problems do not go in a public issue. See [SECURITY.md](SECURITY.md).

## Sending a pull request

For anything bigger than a small fix, open an issue first so the approach can be agreed on.

1. Fork the repository and create a branch from `main`.
2. Write a test that fails without your change, then make it pass.
3. Run the checks below.
4. For every resource you changed, bump `version` in its `fxmanifest.lua` and add an entry to its `CHANGELOG.md` if it has one.
5. Update the docs when you add or change a config key, export or event.
6. Keep one topic per pull request.

CI runs the same checks on every pull request. On a first pull request from a fork, the run waits for a maintainer to approve it.

## Checks

You need Node.js 22. No game server or database is needed.

```shell
cd tools/loadtest
npm ci
cd ../..
node tools/unit/run.js
node tools/loadtest/compile_check.js
node tools/arch/check.js
node tools/arch/self_test.js
```

Tests live in a `tests` folder inside each resource, in files named `*_test.lua`. The runner gives them `test`, `eq`, `load_module` and `__read`. The load test and the SQL benchmarks need a throwaway MariaDB and are described in [tools/README.md](tools/README.md).

## Code

- Lua 5.4 (`lua54 'yes'`). Follow the style of the file you are editing.
- Few comments. Config options and public functions use `--@` and `---@` annotations.
- The server decides. Never trust a value, an event or a state bag that comes from a client.
- Think about 2,000 players: no per-frame loops where an event will do, and no work that grows with the player count inside an event.
- In `[raven]` resources, `client`, `server`, `lib` and root Lua files do not call ESX, xPlayer, MySQL or the core exports directly. Put those calls in the resource's config or adapter files. `shared/domain` is plain Lua: no ESX, xPlayer, MySQL, exports, `Citizen` calls or game natives. `tools/arch/check.js` enforces this.
- Each `[raven]` resource works on its own. When an optional resource is missing, the parts that need it are hidden and the rest keeps running.
- A new feature gets its own switch in the config, in `Config.Features` where the resource has it. Off means it is gone from the screen, nothing keeps running for it, and the server refuses it. New behaviour that changes how a server plays starts turned off.
- Explain every config option with `--@`, and report a mistake in the config in the console instead of failing later.
- The server sends numbers and codes. Texts, labels and values that never change stay on the client.
- Money and items are written down before they move, so a crash at any step neither loses nor doubles them. Add a test for that.
- The console is for cheats, errors, unusual events, joins and saves. Use `@raven_core/console.lua`, and send routine events to `raven_logs`.

## Interfaces

- Resources with a `web/package.json` ship a built `html` folder. After editing `web`, run `npm ci` and `npm run build` there and commit `html` with it.
- Follow the look of `raven_inventory` and `raven_garage`: same accent, fonts, glass panels and card sizes. Red is for warnings.
- Motion uses transform and opacity on `cubic-bezier(0.22, 1, 0.36, 1)` for about 250 ms, without bounce, and respects `prefers-reduced-motion`.
- Write data with `textContent`, never as HTML. FiveM's browser is based on Chrome 103, so avoid newer CSS such as `:has()` and `color-mix`.
- Add screenshots of changed screens to the pull request.

## Writing

- Issues, commits, docs and changelogs are in English, in plain sentences without emoji.
- Send only your own work or work whose license allows it, and no webhooks, keys or tokens.

## License

The project is GPL-3.0. Your contribution is released under the same license. Only send code and assets you have the right to share.
