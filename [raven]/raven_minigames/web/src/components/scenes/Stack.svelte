<script>
  import { times } from "../../lib/draw.js";
  import Count from "../Count.svelte";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // A crane sets containers on each other. What hangs over falls off
  const H = 38;
  const FLOOR = 356;
  const FIT = 5;
  const X = (at) => 40 + at * 460;
  const down = $derived(Math.max(0, view.tower.length - FIT));
  const load = $derived({ x: X(view.at), w: view.wide * 460 });
  const y = (level) => FLOOR - 1 - level * H;
  const middle = $derived(load.x + load.w / 2);
  const ribs = (w) => times((w - 12) / 16).map((i) => `M${(w - times((w - 12) / 16).length * 16) / 2 + 8 + i * 16} 9v${H - 18}`).join("");
</script>

{#snippet container(x, y, w, kind)}
  <g class="container {kind}" transform="translate({x.toFixed(2)} {y})">
    <rect width={Math.max(1, w)} height={H} rx={Math.min(4, w / 3)} />
    <path d={ribs(w)} />
  </g>
{/snippet}

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="290" cy="362" rx="270" ry="34" />
  <Line w={2} kind="l dim" d={times(8).map((i) => `M548 ${54 + i * 38}l26 38M574 ${54 + i * 38}l-26 38`).join("")} />
  <Line d="M548 30V356M574 30V356" />
  <Line w={2} kind="l dim" d={times(12).map((i) => `M${76 + i * 38} 50l19 -20l19 20`).join("")} />
  <Line d="M36 30H596M66 50H574M36 30L66 50" />
  <Line d="M16 {FLOOR}H596" />
  <clipPath id="{uid}-air"><rect x="0" y="-40" width="600" height={FLOOR + 38} /></clipPath>
  <g clip-path="url(#{uid}-air)">
    <g class="tower" style="transform:translateY({down * H}px)">
      {#each view.tower as one, i (i)}
        <g class:landed={i > 0} style="--fall:{98 - y(i + 1) + down * -H}px">{@render container(X(one.from), y(i + 1), one.size * 460, i === 0 ? "base" : one.exact ? "exact" : "")}</g>
      {/each}
      {#if view.cut}
        {#key view.cut.id}
          <g class="falling" class:left={view.cut.left} style="--fall:{98 - y(view.cut.level) + down * -H}px">{@render container(X(view.cut.from), y(view.cut.level), view.cut.size * 460, "loose")}</g>
        {/key}
      {/if}
    </g>
  </g>
  {#if view.phase !== "over"}
    {#if view.phase !== "pause"}
      <Line w={2.2} d="M{middle - 26} 58L{load.x + Math.min(20, load.w / 4)} 98M{middle + 26} 58L{load.x + load.w - Math.min(20, load.w / 4)} 98" />
      {@render container(load.x, 98, load.w, "now")}
    {/if}
    <rect class="b" x={middle - 30} y="44" width="60" height="16" rx="5" />
  {/if}
</svg>
<Key x={300} y={382} key={note.keys[0]} down={view.held.length > 0} now />
<Count x={534} y={190} now={view.tower.length - 1} all={view.length} />
