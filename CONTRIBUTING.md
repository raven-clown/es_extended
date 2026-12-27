<p align="center"><a href="README.md"><img src="docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Contributing</h1>
<p align="center"><a href="README.md">All resources</a> | <a href="SECURITY.md">Security</a> | <a href="docs/tests.md">Test results</a> | <a href="tools/README.md">Tools</a> | <a href="ui/README.md">UI tokens</a></p>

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
5. Update the docs when you add or change a config key, export or event. `tools/arch/docs.js` finds links that lead nowhere, and settings, files and exports a document names that do not exist.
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
node tools/arch/notes.js
node tools/arch/docs.js
node tools/arch/self_test.js
node --test '[[]raven]/*/web/tests/*.test.mjs'
```

`node tools/release/tests.js` runs all of it side by side and writes [docs/tests.md](docs/tests.md).

Tests live in a `tests` folder inside each resource, in files named `*_test.lua`. The runner gives them `test`, `eq`, `load_module` and `__read`. The load test and the SQL benchmarks need a throwaway MariaDB and are described in [tools/README.md](tools/README.md).

## Code

- Lua 5.4 (`lua54 'yes'`). Follow the style of the file you are editing.
- Few comments. Config options and public functions use `--@` and `---@` annotations.
- The server decides. Never trust a value, an event or a state bag that comes from a client.
- Think about 2,000 players: no per-frame loops where an event will do, and no work that grows with the player count inside an event.
- In `[raven]` resources, `client`, `server`, `lib` and root Lua files do not call ESX, xPlayer, MySQL or the core exports directly. Put those calls in the resource's config or adapter files. `shared/domain` is plain Lua: no ESX, xPlayer, MySQL, exports, `Citizen` calls or game natives. `tools/arch/check.js` enforces this.
- Each `[raven]` resource works on its own, apart from the dependencies in its manifest. When an optional resource is missing, the parts that need it are hidden and the rest keeps running.
- A new feature gets its own switch in the config, in `Config.Features` where the resource has it. Off means it is gone from the screen, nothing keeps running for it, and the server refuses it. New behaviour that changes how a server plays starts turned off.
- Every function in `config/functions` has a `---@param` line for each value it gets and a `---@return` line for what is waited for, with the values that are possible. Owners edit these files. `tools/arch/notes.js` enforces this.
- Explain every config option with `--@`, and report a mistake in the config in the console instead of failing later.
- The server sends numbers and codes. Texts, labels and values that never change stay on the client.
- Money and items are written down before they move, so a crash at any step neither loses nor doubles them. Add a test for that.
- Print to the console through `@raven_core/console.lua` with the categories in [console.md](%5Bcore%5D/raven_core/docs/console.md). Routine events are not printed, they go to `raven_logs` when it is running. A resource that also runs without raven_core has its own small `server/console.lua` for the start report, the same file in each of them.

## Interfaces

- Resources with a `web/package.json` ship a built `html` folder. After editing `web`, run `npm ci` and `npm run build` there and commit `html` with it. CI only rebuilds the admin panel, so check the others yourself.
- In-game screens follow the look of `raven_inventory` and `raven_garage`: same accent, fonts, glass panels and card sizes. Red is for errors, limits and destructive actions. [ui/README.md](ui/README.md) has the tokens and the motion rules.
- Switching pages or tabs does not look like a reload. The frame keeps its size and place, pages stay mounted, the content changes with a transition, and loading keeps the old content or shows a skeleton of the same size.
- Motion uses transform and opacity on `cubic-bezier(0.22, 1, 0.36, 1)` for about 250 ms, without bounce, and respects `prefers-reduced-motion`.
- Bind data as text (`textContent` or the framework's text bindings), never as HTML. The builds target Chrome 103, the browser of the game, so do not add newer CSS such as `:has()` and `color-mix`.
- Add screenshots of changed screens to the pull request.

## Writing

- Issues, commits, docs and changelogs are in English, in plain sentences without emoji.
- No webhooks, keys or tokens in code, logs or screenshots.

## License

The project is GPL-3.0. Your contribution is released under the same license. Only send code and assets you have the right to share.
