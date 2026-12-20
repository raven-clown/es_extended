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
- The admin panel UI is built. After editing `[raven]/raven_admin/web`, run `npm ci` and `npm run build` there and commit the `html` folder.

## License

The project is GPL-3.0. Your contribution is released under the same license. Only send code and assets you have the right to share.
