# Unit tests

Pure Lua logic (no natives, no database) is tested with wasmoon, the same Lua 5.4 build the load test uses.

```sh
cd ../loadtest && npm install
node ../unit/run.js                         # every [core]/*/tests/*_test.lua and [raven]/*/tests/*_test.lua
node ../unit/run.js "../../[core]/raven_expire/tests/ledger_test.lua"
```

A test file calls `test(name, fn)`, `eq(actual, expected, msg)` (deep compare) and `load_module("[core]/<resource>/<file>.lua")` (or `[raven]/...`), which runs a repo file and returns what it returns. Stub any global a module reads before loading it.
