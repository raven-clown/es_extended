<p align="center"><a href="README.md"><img src="docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Security policy</h1>
<p align="center"><a href="README.md">All resources</a> | <a href="CONTRIBUTING.md">Contributing</a> | <a href="docs/tests.md">Test results</a> | <a href="tools/README.md">Tools</a> | <a href="ui/README.md">UI tokens</a></p>

## Reporting a vulnerability

Do not open a public issue for a vulnerability. Exploits for a game server framework get used against live servers within hours.

Report it privately through GitHub: open the repository's **Security** tab and choose **Report a vulnerability**. Include:

- what an attacker can do (for example duplicate money, teleport other players, crash the server),
- the steps or a minimal client script that reproduces it,
- the core version from `fxmanifest.lua`.

You will get an answer within 7 days. Please wait for a fix to be released before publishing details.

## Scope

In scope: anything in this resource, including client events the server accepts, state bags it trusts, callbacks, commands and the database queries it runs.

Out of scope: other resources, FXServer itself, and cheats that only change what the cheater sees on their own screen.

## Running it safely

- Keep Discord webhooks in `server.cfg` convars set with `set`, never in files and never with `setr`.
- Keep anti-cheat checks on `log` until you have read real flags, then move trusted checks to `kick`. See [Anti-cheat](%5Bcore%5D/raven_core/docs/anticheat.md).
- Do not give the `admin` group to anyone who should not be able to change money, items and jobs.
