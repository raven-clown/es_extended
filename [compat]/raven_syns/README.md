# raven_syns

Keeps scripts that call `exports.raven_syns:weatherUpdate(name)` or depend on `raven_syns` working. It passes the call to [raven_weather](../../[raven]/raven_weather/README.md), which has all the weather and time features.

## Install

1. Remove the old `raven_syns` resource.
2. Put this folder in its place. The folder name has to be `raven_syns`.
3. Add it to `server.cfg` after raven_weather:

   ```
   ensure raven_weather
   ensure raven_syns
   ```
