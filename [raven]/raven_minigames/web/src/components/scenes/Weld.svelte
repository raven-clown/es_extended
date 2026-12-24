<script>
  import { box, through, times, ray } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Progress from "../Progress.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // Two plates run past the torch, which stands at a fifth of the way
  const PLATE = "M44 124L548 108Q558 108 559 118L570 262Q571 270 564 276L512 326Q506 332 498 332L62 338Q48 338 46 326L34 136Q33 125 44 124Z";
  const X = (i) => 32 + (i / 32) * 536;
  const Y = (at) => 126 + at * 196;
  const torch = X(6.4);
  const points = $derived(view.line.map((y, i) => [X(i), Y(y)]));
  const seam = $derived(through(points));
  const joined = $derived(through([...points.slice(0, 7), [torch, Y(view.line[6] + (view.line[7] - view.line[6]) * 0.4)]]));
  const band = $derived(`${through([...points.map(([x, y]) => [x, y - view.half * 196]), ...points.map(([x, y]) => [x, y + view.half * 196]).reverse()])}Z`);
  const hot = $derived(view.inside && view.phase === "play");
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="346" rx="290" ry="36" />
  <path class="b" d={PLATE} />
  <clipPath id="{uid}-plate"><path d={PLATE} /></clipPath>
  <g clip-path="url(#{uid}-plate)">
    <path class="band" d={band} />
    <path class="l gap" style:stroke-width="4" d={seam} />
    <path class="l bead" style:stroke-width="11" stroke-dasharray="1 9" stroke-dashoffset={view.way * 178.7} d={joined} />
  </g>
  <g transform="translate({torch} {Y(view.at)})">
    <g class="sparks" class:hot>
      <circle class="lamp" r="112" /><circle r="44" fill="url(#g-white)" />
      {#each times(9) as i (i)}<path class="spark" d={ray(0, 0, 28 + ((i * 17) % 22), 42 + ((i * 17) % 22), 100 + i * 32)} />{/each}
    </g>
    <g transform="rotate(38)">
      <path class="d" d="M-5 -8H5L10 -50H-10Z" /><path class="b" d={box(-16, -112, 32, 64, 6)} /><path class="b" d={box(-20, -206, 40, 96, 9)} /><path class="g" d={box(-10, -194, 20, 44, 5)} />
    </g>
    <circle r="6" fill="#fff" />
  </g>
</svg>
<Key x={468} y={58} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
<Key x={510} y={58} key={note.keys[1]} down={view.held.includes(note.keys[1])} now />
<Progress x={420} y={40} value={view.done} text="{Math.round(view.done * 100)}%" />
