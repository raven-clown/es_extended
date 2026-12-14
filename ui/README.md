# UI tokens

`tokens.css` is the one design source for every raven UI: colors (dark and light), radii, shadows, fonts and motion. Each resource keeps a copy next to its own styles, and `node tools/unit/run.js` fails when a copy drifts from this file.

Copies:

- `[core]/raven_logs/web/tokens.css`
- `[core]/raven_admin/web/src/styles/tokens.css`
- `[raven]/raven_economy/web/src/styles/tokens.css`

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
