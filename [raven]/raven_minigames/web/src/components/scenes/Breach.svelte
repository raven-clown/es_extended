<script>
  import { box, through } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note, texts, click } = $props();

  // Codes on a board. The lit line changes between a row and a column, the way that was taken stays visible
  const size = $derived(view.size);
  const [wide, high] = $derived([Math.min(76, 280 / (size - 1)), Math.min(62, 236 / (size - 1))]);
  const r = $derived(Math.min(26, high * 0.43));
  const x = (place) => 202 + ((place % size) - (size - 1) / 2) * wide;
  const y = (place) => 170 + (Math.floor(place / size) - (size - 1) / 2) * high;
  const last = $derived(view.path.at(-1) ?? 0);
  const done = $derived(view.reason === "won" || view.path.length === view.wanted.length);
  const band = $derived(
    view.column
      ? box(x(last) - r - 6, y(0) - r - 6, 2 * r + 12, (size - 1) * high + 2 * r + 12, 14)
      : box(x(0) - r - 6, y(last) - r - 6, (size - 1) * wide + 2 * r + 12, 2 * r + 12, 14),
  );
  const step = $derived(Math.min(40, 232 / view.wanted.length));
</script>

<svg class="art" class:touch={note.mouse} viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="202" cy="322" rx="200" ry="26" />
  {#if !done}{#key band}<path class="z band-line come" d={band} />{/key}{/if}
  {#if view.path.length > 1}<Line d={through(view.path.map((place) => [x(place), y(place)]))} w={3} kind="k" />{/if}
  {#each view.codes as code, i (i)}
    {@const taken = view.path.includes(i)}
    {@const open = !done && view.line.includes(i)}
    <!-- svelte-ignore a11y_no_static_element_interactions -->
    <g class="code" class:taken class:open class:at={open && i === view.at} onpointerdown={() => click(i)}>
      <circle cx={x(i)} cy={y(i)} {r} />
      <text class="t" x={x(i)} y={y(i) + r * 0.28} font-size={r * 0.8}>{code}</text>
    </g>
  {/each}
  <text class="t out left soft" x="430" y="50" font-size="15">{texts.wanted ?? ""}</text>
  {#each view.wanted as code, i (i)}
    {@const line = 84 + i * step}
    <text class="t out left want" class:sure={i < view.path.length} class:next={i === view.path.length} x="430" y={line} font-size={Math.min(30, step * 0.78)}>{code}</text>
    {#if i < view.path.length}<path class="answer come" d="M500 {line - 10}l5 5 9 -11" />{/if}
  {/each}
  {#if !done}<g class="next-mark" style="transform:translateY({84 + view.path.length * step - 10}px)"><path class="mark" d="M512 -8v16l-13 -8z" /></g>{/if}
</svg>
{#if !note.mouse}<Key x={300} y={362} key={note.keys[4]} down={view.held.includes(note.keys[4])} now />{/if}
