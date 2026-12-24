<script>
  import { box, through, times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note } = $props();

  // A lock cut open. Where the two halves of a pin meet has to come to the line
  const [LINE, REST, TRAVEL] = [192, 290, 80];
  const count = $derived(view.row.length);
  const gap = $derived(count > 1 ? Math.min(66, 316 / (count - 1)) : 0);
  const x = (i) => 310 + (i - (count - 1) / 2) * gap;
  const thin = $derived(count > 1 ? Math.min(1, gap / 54) : 1);
  const long = (pin) => REST - LINE - pin.need * TRAVEL;
  const foot = (pin, i) => (pin.set ? LINE + long(pin) : REST - (i === view.at && (view.lifting || view.broken) ? view.lift * TRAVEL : 0));
  const spring = `M-10 0${times(6).map((k) => `L10 ${5 + k * 10}L-10 ${10 + k * 10}`).join("")}`;
  const tip = $derived([x(view.at), foot(view.row[view.at], view.at) + 4]);
  const pick = $derived(`M-10 322L${Math.min(110, tip[0] - 64)} ${tip[1] + 29}H${tip[0] - 21}Q${tip[0] - 7} ${tip[1] + 29} ${tip[0]} ${tip[1]}`);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="306" cy="326" rx="280" ry="34" />
  <g transform="translate(0 -24)">
    <path class="b" d={box(80, 50, 456, 282, 14)} />
    <path fill="#1c202b" d="M81.300 192H534.700V318Q534.700 330.700 522 330.700H94Q81.300 330.700 81.300 318Z" />
    <path class="d" d="M82 260H522V304H82Z" />
    {#each view.row as pin, i (i)}
      {@const bottom = foot(pin, i)}
      {@const now = i === view.at && !pin.set}
      <g class="pin-way" class:now class:set={pin.set} class:moving={now && view.lifting} transform="translate({x(i)} 0) scale({thin} 1)">
        <path class="d" d="M-18 72H18V262H-18Z" /><path class="hole" d="M-17 260H17V265H-17Z" />
        <path class="l springy" d={spring} style="transform:translateY(76px) scaleY({(bottom - long(pin) - 126) / 60})" />
        <g class="driver" style="transform:translateY({bottom - long(pin)}px)"><path class="nut" d={box(-13, -50, 26, 48, 4)} /></g>
        <g class="driver" style="transform:translateY({bottom}px)"><path class="key-pin" d="M-13 {3 - long(pin)}Q-13 {-long(pin)} -10 {-long(pin)}H10Q13 {-long(pin)} 13 {3 - long(pin)}V-12L0 0L-13 -12Z" /></g>
      </g>
      {#if pin.set}<path class="answer" d={through([[x(i) - 9, 31], [x(i) - 2, 38], [x(i) + 10, 24]])} />{/if}
    {/each}
    <path class="k" stroke-dasharray="7 7" d="M82 192H534" />
    <Line d="M18 350H98V318H150" w={8} />
    <Line d={pick} w={5} kind={view.broken ? "l bad" : "lit"} />
  </g>
</svg>
<Key x={272} y={356} key={note.keys[0]} down={view.held.includes(note.keys[0])} />
<Key x={314} y={356} key={note.keys[1]} down={view.held.includes(note.keys[1])} />
<Key x={364} y={356} key={note.keys[2]} down={view.lifting} now />
