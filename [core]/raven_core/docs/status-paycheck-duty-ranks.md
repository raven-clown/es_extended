# Status, paycheck, duty and ranks

## Status

Configured in `config/status.lua`. Replaces `esx_status` and `esx_basicneeds`.

Values live on the server and are saved on the character with health and armour. Clients estimate between updates for a smooth HUD, and the server overwrites the estimate every `ResyncMinutes`.

```lua
List = {
    hunger = {
        label = 'Hunger',
        default = 100, max = 100, rate = -0.6,
        effects = {
            { below = 20, notify = 'You are hungry' },
            { below = 1, damage = 2, interval = 5, noSprint = true },
        },
    },
}
```

`rate` is units per minute. `when` adds rate based on another status. `effects` apply health loss, speed, sprint and jump limits, screen effects, camera shake, walk styles and ragdolls when a condition is met.

Consumables are listed in `Items`:

```lua
Items = {
    bread = { add = { hunger = 25 }, anim = 'eat', prop = 'prop_cs_burger_01' },
    medicine = { clear = { 'sick' }, needs = { status = 'sick', above = 1 }, anim = 'pill' },
}
```

`LegacyClientEvents = false` refuses the old client events `esx_status:set`, `add` and `remove`, so cheaters cannot refill their own needs. Move scripts that still call them to the server exports (`exports.raven_core:addStatus(playerId, 'hunger', 25)`).

`Config.MaxHealth` (200) is applied to male and female characters alike on every spawn and model change.

### Playtime and logins

`xPlayer.getStats()` returns playtime, first login, previous login and login count. `exports.raven_core:getOfflinePlayerStats(identifier, cb)` reads the same for an offline player. Players see their own with `/playtime`.

## Paycheck

Configured in `config/server/paycheck.lua`. The server counts play time per player and pays when it reaches `interval` minutes. There is no client event to ask for money, and the accumulated time survives relogging, so relogging pays nothing extra.

- `Afk`: no time counts while the player stays within `MinDistance` meters for `Minutes`.
- `OffDutyRate`: how fast time counts off duty, for jobs listed in `Config.Duty.Jobs`.
- `Rules`: per job and grade rewards (money and items), payment hours, and weekday or hour bonuses.
- `OthersPay`: `false` does not let another resource pay, see below.

### Paid by another resource

The core makes the money of a paycheck from nothing. A resource that wants it to come from somewhere takes over with `setPaycheckPayer`. raven_banking does that with `Config.Features.salary`. Items always come from the core.

```lua
exports.raven_core:setPaycheckPayer(function(paycheck)
    if paycheck.job ~= "police" then
        return nil
    end
    queue[#queue + 1] = paycheck
    return true
end, { gone = "pay" })
```

`paycheck` is `{ ticket, playerId, identifier, job, grade, amount, account, since, again }`. What the function returns decides:

| Returns | |
| --- | --- |
| `true` | Your resource pays. Give the money yourself, then call `finishPaycheck(playerId, ticket, amount)` with what the player got, `0` for nothing. The notification and `esx:onPaycheck` come then |
| `false` | Nobody pays this one |
| `nil` | The core pays as before |

- The function is called for everybody who is paid in that round, one after the other. Write it down and pay later, do not wait inside of it.
- `identifier` and `since` together are the reference of one paycheck. A paycheck that got no answer is asked for again with the same `since` and `again = true`: after five minutes, after a restart of your resource, and after a crash of the server. Look up whether you paid it already before you pay, also when `again` is `false`: a crash can forget that you were asked. `since` is `0` for time that was counted before 3.9.0.
- Never return `nil` or `false` for one you already paid.
- The next paycheck of that player waits until the one before is answered.
- `gone` is what happens while your resource is stopped: `"pay"` has the core pay, `"skip"` has nobody pay. One that you took and did not answer waits for you in both cases.
- One resource at a time. `setPaycheckPayer(nil)` gives it back to the core.

## Duty

Configured in `config/server/duty.lua`. Only jobs listed in `Jobs` use duty, every other job is always on duty. The state is `xPlayer.job.onDuty` on the server and `ESX.PlayerData.job.onDuty` on the client.

- `true` allows clocking in anywhere.
- `{ zones = { vector3(...) }, radius = 15.0 }` requires being near one of the points, checked on the server. `leaveDistance` clocks the player out when they move away.

`/duty` toggles it, limited by `Cooldown`. Other resources call `xPlayer.setDuty(true|false)`.

## Ranks

Configured in `config/server/ranks.lua`. Ranks are privileges not tied to jobs, such as VIP or the right to wear a sold outfit. They are stored on the character with a level and an optional expiry.

```lua
xPlayer.setRank('vip', 2, 30 * 86400)   -- level 2 for 30 days
xPlayer.hasRank('vip', 2)
xPlayer.removeRank('vip')
```

Use them anywhere that takes a `require` or `access` table: `{ ranks = { vip = 2 } }`. `Items` turns items into rank cards, and `/setrank [id] [rank] [level] [days]` sets one by hand.
