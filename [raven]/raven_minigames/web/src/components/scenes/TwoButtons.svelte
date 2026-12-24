<script>
  import { box } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";
  import Progress from "../Progress.svelte";

  let { view, note } = $props();

  // The car of the garage on a jack, or a fish on a line
  const BODY = "M18 52C18 46 21 43 27 41L45 35L59 24C63 21 67 20 72 20H98C104 20 109 22 113 26L125 37L141 40C148 41 152 45 152 52V58C152 60 150 62 148 62H140A14 14 0 0 0 112 62H64A14 14 0 0 0 36 62H22C20 62 18 60 18 58Z";
  const GLASS = "M60 35L71 26C74 24 77 23 80 23H91V35ZM97 23H101C105 23 109 25 112 28L119 35H97Z";
  const FLOOR = 326;
  const ARM = 62;

  const jack = $derived.by(() => {
    const top = 292 - 84 * view.fill;
    const half = (300 - top) / 2;
    const wide = Math.sqrt(ARM * ARM - half * half);
    return { top, y: top + 10 + half - 5, wide };
  });
  // Up to the surface, and the last bit out of it
  const fish = $derived({ x: 96 + 250 * view.fill, y: 296 - 52 * view.fill });
  const bend = $derived(view.held.length ? 12 : 0);
  let presses = 0;
  let key = "";
  const turns = $derived.by(() => {
    if (view.key !== key) {
      key = view.key;
      presses += 1;
    }
    return presses;
  });
  // Beside the words while there is room, below them otherwise
  const caps = $derived(note.keys.length < 3 ? [300, 364] : note.keys.length < 4 ? [329, 364] : [240, 426]);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  {#if note.object === "reel"}
    <Line d="M20 250Q60 242 100 250T180 250T260 250T340 250T420 250" w={2.6} kind="k" />
    <Line d="M60 276Q90 270 120 276T180 276M210 300Q240 294 270 300" w={2} />
    <Line d="M338 {46 + bend}L{fish.x + 34} {fish.y - 4}" w={1.6} kind="lit" />
    <g transform="translate({fish.x} {fish.y}) rotate(-22)">
      <path class="b" d="M36 0C20 -24 -14 -26 -36 -6L-58 -20Q-52 0 -58 20L-36 6C-14 26 20 24 36 0Z" />
      <path class="l" d="M12 -12Q4 0 12 12" /><circle class="fill-l" cx="22" cy="-4" r="3" />
    </g>
    <Line d="M338 {46 + bend}Q430 {54 + bend} 500 210" w={5} />
    <path class="b" d="M490 196L506 188L562 306Q564 318 554 322T538 318Z" />
    <circle class="b" cx="474" cy="250" r="42" /><circle class="d" cx="474" cy="250" r="29" />
    <g class="handle" style="transform:rotate({turns * 90}deg)">
      <path class="l lit" d="M474 250H512" style:stroke-width="5" /><circle class="z" cx="514" cy="250" r="9" />
    </g>
    <circle class="nut" cx="474" cy="250" r="8" />
  {:else}
    <ellipse class="floor" cx="300" cy="330" rx="300" ry="38" />
    <Line d="M20 {FLOOR}H580" />
    <path class="b" d={box(214, 313, 108, 12, 4)} />
    <Line d="M268 {jack.top + 10}L{268 + jack.wide} {jack.y}L268 312L{268 - jack.wide} {jack.y}Z" w={7} />
    <Line d="M{250 - jack.wide} {jack.y}H{286 + jack.wide}" w={5} kind="k" />
    <circle class="joint" cx={268 - jack.wide} cy={jack.y} r="7.500" /><circle class="joint" cx={268 + jack.wide} cy={jack.y} r="7.500" />
    <path class="b" d={box(244, jack.top, 48, 11, 4)} />
    <g transform="translate(0 {-74 * view.fill}) rotate({-4 * -view.fill} 419 {FLOOR}) translate(22 100) scale(3.150)">
      <path class="b thin" d={BODY} /><path class="g" d={GLASS} />
      {#each [50, 126] as x (x)}<circle class="wheel" cx={x} cy="62" r="10" /><circle class="fill-l" cx={x} cy="62" r="3.200" />{/each}
    </g>
  {/if}
</svg>
{#each note.keys as key, i (key)}
  <Key x={caps[0] + (i - (note.keys.length - 1) / 2) * 50} y={caps[1]} {key} now={view.key === key && view.phase === "play"} down={view.held.includes(key)} />
{/each}
<Progress x={572} y={note.object === "reel" ? 40 : 64} value={view.fill} text="{Math.round(view.fill * 100)}%" />
