<p align="center"><a href="../README.md"><img src="../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">UI tokens</h1>
<p align="center"><a href="../README.md">All resources</a> | <a href="../CONTRIBUTING.md">Contributing</a> | <a href="../SECURITY.md">Security</a> | <a href="../docs/tests.md">Test results</a> | <a href="../tools/README.md">Tools</a></p>

`tokens.css` is the design source for the raven web pages that run in a normal browser: colors (dark and light), radii, shadows, fonts and motion. Each of them keeps a copy next to its own styles, and `node tools/unit/run.js` fails when a copy drifts from this file.

Copies:

- `[raven]/raven_logs/web/tokens.css`

The in-game pages have their own dark glass token set in their `web/src/styles` folders: a see-through outer ring (`--frame`, `--frame-ring`), panels at about 72% (`--glass-panel`) and lightly tinted cards (`--glass-card`), with menus and dialogs kept solid. raven_inventory and raven_garage are the ones to start a new page from. They share the accent, the curve and the motion rules below.

## Motion

One curve, `--ease`, with no overshoot. Closing is faster than opening.

| Token | Use |
| --- | --- |
| `--dur-press` 150ms | button press scale |
| `--dur-fast` 180ms | text swaps, closing menus and toasts |
| `--dur` 250ms | opening menus, sliding tabs, icon swaps |
| `--dur-slow` 400ms | numbers popping in, cards resizing |

Rules:

- Animate `transform` and `opacity`. Never `transition: all`.
- Blur only small text or icons, 2px at most. At most one `backdrop-filter` layer on screen.
- Stop looping animations while the UI is hidden.
- Every duration drops to 0 under `prefers-reduced-motion`.
- Bind text with `textContent` or framework text bindings only, never HTML strings.
