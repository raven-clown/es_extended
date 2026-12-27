<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">es_extended</h1>
<p align="center">Keeps scripts written for es_extended working on raven_core.</p>
<p align="center"><a href="#install">Install</a> | <a href="../../README.md">All resources</a></p>

A small resource that keeps scripts written for es_extended working on raven_core. It has no code of its own.

## What still works

| Old script does | What happens |
| --- | --- |
| `exports.es_extended:getSharedObject()` | raven_core answers it directly, so the core sees the real calling resource |
| `shared_script '@es_extended/imports.lua'` | loads raven_core's `core.lua` |
| `shared_script '@es_extended/locale.lua'` | loads raven_core's `locale.lua` |
| `client_script '@es_extended/client/modules/wrapper.lua'` | loads raven_core's NUI chunk wrapper |
| `nui://es_extended/html/js/wrapper.js` and `nui://es_extended/locale.js` in a NUI page | served from copies of raven_core's files, kept identical by a unit test |
| `dependency 'es_extended'` | satisfied by this resource |
| `TriggerEvent('esx:getSharedObject', cb)` | raven_core answers it, this resource is not involved |

Other `exports.es_extended:*` calls are not forwarded. Scripts that need them should call `exports.raven_core` instead. Exports that decide ownership by the calling resource (item rules, farms, the item ledger, callbacks) would see every old script as one caller through a forwarder, so they are left out on purpose.

## Install

```cfg
ensure raven_core
ensure es_extended
# scripts written for es_extended after this line
```

Restarting raven_core stops es_extended and every script that depends on either of them, and they do not start again on their own. Ensure them again once the core is back, or restart the server.
