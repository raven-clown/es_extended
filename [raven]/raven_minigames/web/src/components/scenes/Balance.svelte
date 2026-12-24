<script>
  import { arc, box, ray, times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Progress from "../Progress.svelte";

  let { view, note, texts } = $props();
  const uid = $props.id();

  // A flask that tips over. What is in it stays level
  const WIDE = 26;
  const [X, Y] = [300, 344];
  const FLASK = "M278 100V178Q204 208 204 274A96 96 0 0 0 396 274Q396 208 322 178V100Z";
  const lean = $derived(view.at * WIDE);
  const seconds = $derived((((1 - view.done) * note.hold) / 1000).toFixed(1));
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx={X} cy="376" rx="190" ry="24" />
  <path class="l" style:stroke-width="25" d={arc(X, Y, 290, -WIDE, WIDE)} /><path class="l" style:stroke="var(--hole)" style:stroke-width="20" d={arc(X, Y, 290, -WIDE, WIDE)} />
  <path class="flat kind half" class:hot={view.inside} style:stroke-width="20" d={arc(X, Y, 290, -WIDE * view.zone, WIDE * view.zone)} />
  {#each times(14) as i (i)}<path class="l" style:stroke-width="2" d={ray(X, Y, 286, 294, -WIDE + i * 4)} />{/each}
  <g transform="rotate({lean} {X} {Y})">
    <clipPath id="{uid}-in"><path d={FLASK} /></clipPath>
    <path class="b" d={FLASK} />
    <g clip-path="url(#{uid}-in)">
      <g transform="rotate({-lean * 1.35} {X} 262)"><path class="g" d="M100 250Q200 242 300 250T500 250V480H100Z" /><path class="k" d="M100 250Q200 242 300 250T500 250" style:stroke-width="3" /></g>
    </g>
    <path class="l" d={FLASK} /><path class="shine" d="M228 262A74 74 0 0 1 256 222" />
    <path class="b" d={box(268, 86, 64, 16, 6)} /><path class="hand" d="M300 76V56" />
  </g>
</svg>
<Key x={130} y={250} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
<Key x={470} y={250} key={note.keys[1]} down={view.held.includes(note.keys[1])} now />
<Progress x={572} y={150} value={view.done} text="{seconds} {texts.seconds ?? "s"}" />
