<script>
  import { ICONS } from "../Icon.svelte";
  import Key from "../Key.svelte";

  let { view, note, click } = $props();

  // A cable that was cut. The signs say what belongs together, no colour does
  const SIGNS = ["bolt", "star", "heart", "water", "flag", "key", "bell", "gift"];
  const JACKET = "M8 146H76Q92 146 92 162V230Q92 246 76 246H8Q0 246 0 238V154Q0 146 8 146Z";
  const count = $derived(view.left.length);
  const gap = $derived(Math.min(56, 288 / count));
  // Many wires move up, away from the words
  const y = (i) => 196 - Math.max(0, count - 6) * 9 + (i - (count - 1) / 2) * gap;
  const root = (i) => 196 + (i - (count - 1) / 2) * Math.min(13, 72 / count);
  const small = $derived(Math.min(1, gap / 40));
  const now = (kind) => view.at === kind && !view.joined.has(kind);
  const left = (i, reach) => `M88 ${root(i)}C${88 + reach * 0.4} ${root(i)} ${88 + reach * 0.3} ${y(i)} ${88 + reach} ${y(i)}`;
</script>

{#snippet wire(d, kind)}<path class="edge" {d} style:stroke-width="14" /><path class="flat wire {kind}" {d} style:stroke-width="8.500" />{/snippet}
{#snippet sign(x, y, kind, state, side)}
  <!-- svelte-ignore a11y_no_static_element_interactions -->
  <g class="sign {state}" transform="translate({x} {y}) scale({small})" onpointerdown={() => click({ side, kind })}>
    <circle r="24" class="hit" /><circle r="16" /><path d={ICONS[SIGNS[kind]]} transform="translate(-9 -9) scale(.75)" />
  </g>
{/snippet}

<svg class="art" class:touch={note.mouse} viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="372" rx="290" ry="34" />
  {#each view.left as kind, i (kind)}
    {#if !view.joined.has(kind)}{@render wire(left(i, now(kind) ? 142 : 88), now(kind) ? "now" : "")}{/if}
  {/each}
  {#each view.right as kind, i (kind)}
    {#if !view.joined.has(kind)}{@render wire(`M512 ${root(i)}C470 ${root(i)} 480 ${y(i)} 428 ${y(i)}`, "")}{/if}
  {/each}
  {#each view.left as kind, i (kind)}
    {#if view.joined.has(kind)}
      {@const end = view.right.indexOf(kind)}
      {@render wire(`M88 ${root(i)}C150 ${root(i)} 150 ${y(i)} 220 ${y(i)}S370 ${y(end)} 430 ${y(end)}S470 ${root(end)} 512 ${root(end)}`, "done")}
    {/if}
  {/each}
  {#each view.left as kind, i (kind)}
    {@const done = view.joined.has(kind)}
    {@render sign(done ? 220 : now(kind) ? 244 : 190, y(i), kind, done ? "done" : now(kind) ? "now" : "", "left")}
  {/each}
  {#each view.right as kind, i (kind)}{@render sign(414, y(i), kind, view.joined.has(kind) ? "done" : "", "right")}{/each}
  <g><path class="b" d={JACKET} /><path class="l dim" d="M62 160V232M74 160V232" /></g>
  <g transform="matrix(-1 0 0 1 600 0)"><path class="b" d={JACKET} /><path class="l dim" d="M62 160V232M74 160V232" /></g>
</svg>
{#each view.right as kind, i (kind)}
  {#if !view.joined.has(kind)}<Key x={368} y={y(i)} key={view.keys[i]} small={gap < 42} />{/if}
{/each}
