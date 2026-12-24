<script>
  import { times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";
  import Progress from "../Progress.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // The drum of a compass behind a window. The needle stays, the drum turns
  const NAMES = { 0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW" };
  const WINDOW = "M28 168Q300 138 572 168V244Q300 274 28 244Z";
  const X = (degrees) => 300 + 280 * Math.sin((Math.max(-90, Math.min(90, degrees)) * Math.PI) / 180);
  const near = (degrees) => ((((degrees % 360) + 540) % 360) - 180);
  const marks = $derived(times(72).map((i) => ({ at: i * 5, off: near(i * 5 - view.at) })).filter(({ off }) => Math.abs(off) < 74));
  const goal = $derived(near(view.goal - view.at));
  const away = $derived(Math.abs(goal) - view.half > 66 ? Math.sign(goal) : 0);
  const shade = (off) => (Math.cos((off * Math.PI) / 180) ** 0.8).toFixed(2);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="296" rx="290" ry="38" />
  <path class="b" d="M14 164Q14 156 22 154Q300 122 578 154Q586 156 586 164V248Q586 256 578 258Q300 290 22 258Q14 256 14 248Z" />
  <path class="d" d={WINDOW} />
  <clipPath id="{uid}-window"><path d={WINDOW} /></clipPath>
  <g clip-path="url(#{uid}-window)">
    {#if !away}<rect class="z" x={X(goal - view.half)} y="130" width={X(goal + view.half) - X(goal - view.half)} height="150" />{/if}
    {#each marks as { at, off } (at)}
      <path class="l" class:lit={at % 15 === 0} opacity={shade(off)} d="M{X(off)} 176v{at % 15 ? 11 : 22}" style:stroke-width={at % 15 ? 2 : 2.8} />
      {#if at % 15 === 0 && Math.abs(off) < 66}<text class="t" class:soft={!NAMES[at]} opacity={shade(off)} x={X(off)} y={NAMES[at] ? 236 : 232} font-size={NAMES[at] ? 28 : 15}>{NAMES[at] ?? at}</text>{/if}
    {/each}
  </g>
  <path class="hand" d="M300 150V212" /><path class="tip" d="M300 156l-11 -20h22z" />
  {#if away}<g transform="translate({300 + away * 74} 50) scale({away} 1)"><Line d="M-8 -14L6 0L-8 14M8 -14L22 0L8 14" w={4} kind="k" /></g>{/if}
</svg>
<Key x={46} y={318} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
<Key x={92} y={318} key={note.keys[1]} down={view.held.includes(note.keys[1])} now />
<Progress x={300} y={64} w={100} side="center" value={view.done} text={String(Math.round((view.at + 360) % 360) % 360).padStart(3, "0")} />
