# Unit tests

Pure Lua logic (no natives, no database) is tested with wasmoon, the same Lua 5.4 build the load test uses.

```sh
cd ../loadtest && npm install
node ../unit/run.js                         # every tests/*_test.lua of every resource in the repo
node ../unit/run.js "../../[raven]/raven_expire/tests/ledger_test.lua"
```

Resources are found by their `fxmanifest.lua`, so a resource can move to another category folder such as `[jobs]` without touching its tests. The scan skips `tools`, `web`, `html`, `node_modules`, dot folders and nested git checkouts, and does not look for a resource inside another resource. A resource name may only appear once. A path whose first part is not a resource, such as `ui/tokens.css`, is read from the repo root.

A test file calls `test(name, fn)`, `eq(actual, expected, msg)` (deep compare) and `load_module("<resource>/<file>.lua")`, which runs a file of that resource and returns what it returns. `__list("<resource>/<folder>")` returns the names of the `.lua` files in a folder, sorted, one per line. Stub any global a module reads before loading it.
