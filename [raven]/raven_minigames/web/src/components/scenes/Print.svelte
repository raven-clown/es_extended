<script>
  import { times } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // A fingerprint cut into slices. The lowest one stands still
  const [X, Y, TOP, HIGH, WIDE] = [200, 188, 12, 352, 80];
  const count = $derived(view.slices.length + 1);
  const high = $derived(HIGH / count);
  const oval = `M${X - 138} ${Y}A138 174 0 1 1 ${X + 138} ${Y}A138 174 0 1 1 ${X - 138} ${Y}Z`;
  const ridges = times(11).map((i) => {
    const r = 14 + i * 14;
    const [cx, y] = [X, Y - 8];
    return [`M${cx - r} 392V${y + 38 + i * 9}C${cx - r - 4} ${y - i * 3} ${(cx - r * 0.9).toFixed(1)} ${(y + 16 - r * 1.3).toFixed(1)} ${cx} ${(y + 16 - r * 1.28).toFixed(1)}S${cx + r + 4} ${y - i * 3} ${cx + r} ${y + 38 + i * 9}V392`, ["2000", "190 12 140 12", "250 12"][i % 3]];
  });
  const away = (i) => (view.slices[i] ?? 0) * WIDE;
  const now = $derived(view.at < view.slices.length ? view.at : -1);
  const middle = $derived(TOP + (now + 0.5) * high - 2);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <defs>
    <clipPath id="{uid}-oval"><path d={oval} /></clipPath>
    <g id="{uid}-print" clip-path="url(#{uid}-oval)">{#each ridges as [d, dash], i (i)}<path {d} fill="none" stroke="currentColor" stroke-width="4.500" stroke-dasharray={dash} />{/each}<path d="M{X} {Y + 30}V392" stroke="currentColor" stroke-width="4.500" /></g>
  </defs>
  <ellipse class="floor" cx={X} cy="378" rx="180" ry="24" />
  {#each times(count) as i (i)}
    <clipPath id="{uid}-{i}"><rect x={X - 142} y={TOP + i * high} width="284" height={high - 4} /></clipPath>
    <g class="slice" class:now={i === now} class:off={i > now && now >= 0 && i < count - 1} transform="translate({away(i)} 0)">
      <g clip-path="url(#{uid}-{i})"><path class="face" d={oval} /><use href="#{uid}-print" /><path class="rim" d={oval} /></g>
    </g>
  {/each}
  {#if now >= 0}
    <g class="aims" style="transform:translateY({middle}px)"><path class="mark" d="M{X - 164 + away(now)} 0l16 -12v24z" /><path class="mark" d="M{X + 164 + away(now)} 0l-16 -12v24z" /></g>
  {/if}
</svg>
<Key x={X - 22} y={390} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
<Key x={X + 22} y={390} key={note.keys[1]} down={view.held.includes(note.keys[1])} now />
