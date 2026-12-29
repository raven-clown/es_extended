# Changelog

All notable changes to raven_breakdown. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-29

### Added
- A crash goes into the engine: the largest loss of engine, body and tank counts, times its own number and the number of the vehicle class
- Every class of the game has a value. A class that is missing takes a default, and one can be left to the game with `false`
- A bad engine pulls less, in steps, and a dead one stands until it is repaired. A crash does not set it on fire while somebody drives it
- One crash that would kill a good engine leaves it running for a moment
- How much dents and bullets do to a car, put back as it was when the driver gets out, changes the car or the resource stops
- Every repair counts, full or partial, whichever script does it
- Once the engine is dead and the car stands, everyone gets out, and the driver is told once
- A soft top speed for each car model and one for all the others
- Off until somebody turns them on: crawling instead of dying, an engine that keeps getting worse, cars that stay on their roof, flat tyres, softer pedals for controllers
- Exports `isBroken`, `pause` and `isPaused` on both sides, hooks `WillDamage`, `WillLeave`, `BrokeDown` and `Repaired`
