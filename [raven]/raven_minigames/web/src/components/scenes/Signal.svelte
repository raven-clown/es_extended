<script>
  import { times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";
  import Progress from "../Progress.svelte";

  let { view, note, texts } = $props();
  const uid = $props.id();

  // Two waves with a crest in the middle, strands between them show how far they are apart
  const [X, Y] = [300, 176];
  const tall = (power) => 40 + power * 78;
  const long = (pitch) => 246 - pitch * 126;
  const wave = ({ pitch, power }) => (x) => Y - tall(power) * Math.cos(((x - X) / long(pitch)) * 2 * Math.PI);
  const mine = $derived(wave(view));
  const goal = $derived(wave(view.goal));
  const XS = times(156).map((i) => -10 + i * 4);
  const line = (of) => XS.map((x, i) => `${i ? "L" : "M"}${x} ${of(x).toFixed(1)}`).join("");
  const between = $derived(`${line(mine)}${XS.map((_, i) => XS[XS.length - 1 - i]).map((x) => `L${x} ${goal(x).toFixed(1)}`).join("")}Z`);
  const strands = $derived(times(104).map((i) => -8 + i * 6).map((x) => `M${x} ${mine(x).toFixed(1)}V${goal(x).toFixed(1)}`).join(""));
  const crest = $derived(Y - tall(view.power));
  const half = $derived(long(view.pitch) / 2);
  const locked = $derived(view.inside && view.phase !== "ready");
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <mask id="{uid}-ends" maskUnits="userSpaceOnUse" x="-10" y="0" width="620" height="400"><rect x="-10" width="620" height="400" fill="url(#g-ends)" /></mask>
  <g mask="url(#{uid}-ends)">
    <path class="between" d={between} /><path class="strands" d={strands} />
    <Line d={line(goal)} w={3} kind="lit" />
    <Line d={line(mine)} w={4} kind="k" />
  </g>
  <Line d="M{X - half} {Y + tall(view.power) + 10}V300M{X + half} {Y + tall(view.power) + 10}V300" w={1.6} dash="3 6" />
  <Line d="M{X - half + 26} 318H{X + half - 26}M{X - half + 34} 311l-8 7 8 7M{X + half - 34} 311l8 7 -8 7" w={2.4} kind="k" />
  <circle class="knob" class:locked cx={X} cy={crest} r="8" />
  <text class="t out" x={X} y="350" font-size="15">{texts.frequency ?? ""}</text>
  <text class="t out left" x={X + 26} y={crest - 31} font-size="15">{texts.strength ?? ""}</text>
</svg>
<Key x={X - half} y={318} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
<Key x={X + half} y={318} key={note.keys[1]} down={view.held.includes(note.keys[1])} now />
<Key x={X} y={crest - 36} key={note.keys[2]} down={view.held.includes(note.keys[2])} now />
<Key x={X} y={crest + 36} key={note.keys[3]} down={view.held.includes(note.keys[3])} now />
<Progress x={572} y={294} value={view.reason === "won" ? 1 : view.done} text="{Math.round((view.reason === 'won' ? 1 : view.match) * 100)}%" />
