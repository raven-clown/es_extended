<script>
  import { box } from "../../lib/draw.js";
  import Key from "../Key.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // Wheels on a barrel. The digit to stop at is above each one
  const count = $derived(view.target.length);
  const gap = $derived(Math.min(100, 440 / count));
  const size = $derived(gap / 100);
  const x = (i) => 300 + (i - (count - 1) / 2) * gap;
  const won = $derived(view.reason === "won");
  // Rolls in quickly and then stands, so it is clear which digit counts
  const roll = $derived((1 - Math.min(1, view.shown / 0.4)) ** 2);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="312" rx="290" ry="38" />
  <path class="b" d={box(60, 180, 480, 40, 4)} />
  {#each [20, 540] as left (left)}
    <path class="b" d={box(left, 136, 40, 128, 9)} />
    {#each [158, 179, 200, 221, 242] as y (y)}<path class="l dim" d="M{left + 9} {y}h22" />{/each}
  {/each}
  <clipPath id="{uid}-window"><path d={box(-35, 112, 70, 176, 9)} /></clipPath>
  {#each view.target as digit, i (i)}
    {@const done = won || i < view.at}
    {@const now = !done && i === view.at}
    {@const shown = done ? digit : now ? view.digit : 0}
    <g class="wheel" class:done class:now class:bad={now && view.mark === "miss"} transform="translate({x(i)} 200) scale({size}) translate(0 -200)">
      <text class="t out want" y="92" font-size="34">{digit}</text>
      <path class="b" d={box(-39, 108, 78, 184, 12)} />
      <g clip-path="url(#{uid}-window)">
        {#each [-2, -1, 0, 1, 2] as step (step)}
          <g transform="translate(0 {step * 64 + (now ? roll * 64 : 0)})">
            <path class="face" d={box(-32, 174, 64, 52, 6)} />
            <text class="t" class:faint={step !== 0} y={step ? 209 : 217} font-size={step ? 26 : 46}>{(shown + step + 10) % 10}</text>
          </g>
        {/each}
      </g>
      <path class="window" d={box(-39, 169, 78, 62, 6)} />
    </g>
  {/each}
</svg>
<Key x={300} y={336} key={note.keys[0]} down={view.held.length > 0} now />
