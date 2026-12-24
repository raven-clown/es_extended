<script>
  import { times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note, texts } = $props();
  const uid = $props.id();

  // Steel plates behind each other, seen from the side. The bit comes from the left
  const [Y, HIGH, R, PITCH] = [176, 112, 21, 46];
  const count = $derived(view.plates);
  const gap = $derived(count > 1 ? 312 / (count - 1) : 0);
  const at = $derived(times(count).map((i) => (count > 1 ? 196 + i * gap : 352)));
  const wide = $derived(count > 1 ? Math.min(46, gap * 0.42) : 46);

  // A fifth of the way to a plate goes through the air
  const part = $derived(view.depth >= 1 ? 1 : view.depth * count - view.plate);
  const tip = $derived.by(() => {
    const from = view.plate ? at[view.plate - 1] + 14 : at[0] - 74;
    return part < 0.2 ? from + (at[view.plate] - from) * (part / 0.2) : at[view.plate] + ((part - 0.2) / 0.8) * 14 + (view.depth >= 1 ? 40 : 0);
  });
  const biting = $derived(view.drilling && view.phase === "play" && part >= 0.2);
  const through = (i) => i < view.plate || view.depth >= 1;

  const n = (value) => value.toFixed(1);
  const place = (x, a, b) => [x + wide * a, Y - 0.609 * wide * a + HIGH * b];
  function plate(x) {
    const corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
    const near = (from, to) => place(x, from[0] + (to[0] - from[0]) * (from[0] === to[0] ? 0 : 0.17), from[1] + (to[1] - from[1]) * (from[1] === to[1] ? 0 : 0.07));
    return `${corners
      .map((corner, i) => {
        const [before, after] = [near(corner, corners[(i + 3) % 4]), near(corner, corners[(i + 1) % 4])];
        return `${i ? "L" : "M"}${before.map(n).join(" ")}Q${place(x, ...corner).map(n).join(" ")} ${after.map(n).join(" ")}`;
      })
      .join("")}Z`;
  }
  const hole = (x, r, a = 0, b = 0) => `${times(32).map((i) => {
    const t = (i / 16) * Math.PI;
    return `${i ? "L" : "M"}${place(x, a + (Math.cos(t) * r) / HIGH, b + (Math.sin(t) * r) / HIGH).map(n).join(" ")}`;
  }).join("")}Z`;
  const BOLTS = [[-0.68, -0.76], [0.68, -0.76], [0.68, 0.76], [-0.68, 0.76]];
  const SPARKS = [-158, -136, -114, 114, 136, 158].map((degrees, i) => {
    const [x, y, k] = [Math.cos((degrees * Math.PI) / 180), Math.sin((degrees * Math.PI) / 180), [30, 38, 32][i % 3]];
    return `M${n(22 * x)} ${n(26 * y)}L${n((22 + k * 0.7) * x)} ${n((26 + k) * y)}`;
  });

  const body = $derived(`M-20 ${Y - R}H${n(tip - 20)}L${n(tip)} ${Y}L${n(tip - 20)} ${Y + R}H-20Z`);
  const spin = $derived((view.depth * note.hold * 0.11) % PITCH);
  const groove = (x) => `M${n(x)} ${Y + R}C${n(x + 18)} ${Y + R} ${n(x + 16)} ${Y - R} ${n(x + 44)} ${Y - R}H${n(x + 62)}C${n(x + 36)} ${Y - R} ${n(x + 38)} ${Y + R} ${n(x + 20)} ${Y + R}Z`;
  const hot = $derived(view.heat > 0.78 ? "var(--red)" : "var(--warn)");
  const spot = $derived(196 + view.depth * 312);
  const heated = $derived(view.heat > 0.78 ? "high" : view.heat > 0.45 ? "warm" : "");
</script>

{#snippet sheet(x, i)}
  {@const now = i === view.plate && !through(i)}
  {@const open = through(i) ? hole(x, 31) : ""}
  <path class="sheet back" class:now fill-rule="evenodd" d="{plate(x + 11)}{through(i) ? hole(x + 11, 31) : ''}" />
  <path class="sheet" class:now fill-rule="evenodd" d="{plate(x)}{open}" />
  {#each BOLTS as [a, b], k (k)}<path class="d" d={hole(x, 9, a, b)} />{/each}
  {#if now && part >= 0.2}<path class="pit" d={hole(x, 31)} />{/if}
{/snippet}

{#snippet bit(from, to, key)}
  <clipPath id="{uid}-{key}"><rect x={from} y="0" width={Math.max(0, to - from)} height="400" /></clipPath>
  <g clip-path="url(#{uid}-{key})">
    <path fill="url(#g-steel)" d={body} />
    <g clip-path="url(#{uid}-bit)">
      {#each times(Math.ceil((tip + 80) / PITCH)) as i (i)}
        {@const x = i * PITCH - 60 + spin}
        <path class="groove" d={groove(x)} />
        <path d={groove(x)} fill={hot} fill-opacity={Math.max(0, view.heat * 1.25 - Math.max(0, tip - x - 60) / 300)} />
      {/each}
    </g>
    <path class="l pale" d={body} />
  </g>
{/snippet}

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <mask id="{uid}-in" maskUnits="userSpaceOnUse" x="-20" y="0" width="640" height="400"><rect x="-20" width="640" height="400" fill="url(#g-shank)" /></mask>
  <clipPath id="{uid}-bit"><path d={body} /></clipPath>
  <ellipse class="floor" cx="352" cy="318" rx="230" ry="30" />
  {@render bit(at[count - 1], 640, "end")}
  {#each [...at].reverse() as x, k (k)}
    {@const i = count - 1 - k}
    {@render sheet(x, i)}
    {#if i === view.plate && !through(i)}
      <g class="sparks" class:hot={biting} transform="translate({tip} {Y})"><circle class="lamp" r="92" />{#each SPARKS as d, s (s)}<path class="spark" {d} />{/each}</g>
    {/if}
    {#if i > 0}{@render bit(at[i - 1], x, i)}{:else}<g mask="url(#{uid}-in)">{@render bit(-20, x, 0)}</g>{/if}
  {/each}
  <Line d="M196 344H508" w={4} kind="l dim" />
  <Line d="M196 344H{spot}" w={4} kind="k" />
  <Line d="M196 336V352" kind="k" /><Line d="M508 336V352" />
  <circle class="knob" cx={spot} cy="344" r="7" />
  <text class="t out" x={spot} y="384" font-size="26">{Math.round(view.depth * 100)}%</text>
</svg>
<div class="at heat {heated}" style="left:calc(20 * var(--u));top:calc(216 * var(--u))">{texts.heat ?? ""} {Math.round(view.heat * 100)}%</div>
<Key x={38} y={264} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
