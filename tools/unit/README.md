# Unit tests

Pure Lua logic (no natives, no database) is tested with wasmoon, the same Lua 5.4 build the load test uses.

```sh
cd ../loadtest && npm install
node ../unit/run.js                         # every tests/*_test.lua of every resource in the repo
node ../unit/run.js "../../[core]/raven_expire/tests/ledger_test.lua"
```

Resources are found by their `fxmanifest.lua`, wherever they sit in the repo, so a resource can move to another folder without touching its tests. A resource name may only appear once.

A test file calls `test(name, fn)`, `eq(actual, expected, msg)` (deep compare) and `load_module("<resource>/<file>.lua")`, which runs a file of that resource and returns what it returns. Stub any global a module reads before loading it.
