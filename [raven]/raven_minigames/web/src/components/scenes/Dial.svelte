<script>
  import { arc, polar, ray, through, times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note } = $props();
  const uid = $props.id();

  // The dial of a safe behind the edge of the picture, and a trace that jumps where the number is
  const [X, Y] = [300, 430];
  const WIDE = 11;
  const spin = $derived(-view.at * 3.6);
  const loud = $derived(view.phase === "play" ? view.near(view.at) : 0);

  // Always the same small noise on the same place of the dial
  const noise = (place) => (Math.sin(place * 12.9898) * 43758.5453) % 1;
  const trace = $derived.by(() => {
    const first = Math.ceil((view.at - 9) * 2);
    const points = times(37).map((i) => {
      const place = (first + i) / 2;
      const jump = view.near(place) ** 2 * 46 * ((first + i) % 2 ? 1 : -0.8);
      return [X + (place - view.at) * WIDE, 62 + jump + noise((((first + i) % 200) + 200) % 200) * 3];
    });
    return through(points);
  });

  const row = $derived(times(view.length).map((i) => view.found[i] ?? "?"));
  const apart = $derived(Math.min(44, 150 / Math.max(1, view.length - 1)));
  const mirror = $derived(view.way > 0 ? "" : `translate(${2 * X} 0) scale(-1 1)`);
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <clipPath id="{uid}-door"><rect x="-10" y="-40" width="620" height="398" /></clipPath>
  <mask id="{uid}-ends" maskUnits="userSpaceOnUse" x="196" y="0" width="208" height="130"><rect x="196" y="0" width="208" height="130" fill="url(#g-ends)" /></mask>
  <g clip-path="url(#{uid}-door)">
    <circle class="b" cx={X} cy={Y} r="290" /><circle class="d" cx={X} cy={Y} r="266" />
    <g transform="rotate({spin} {X} {Y})">
      {#each times(50) as i (i)}
        {@const big = i % 5 === 0}
        <path class={big ? "lit" : "l"} style:stroke-width={big ? 3.4 : 2.2} d={ray(X, Y, big ? 234 : 246, 258, i * 7.2)} />
        {#if big}<text class="t" transform="rotate({i * 7.2} {X} {Y}) translate({X} {Y - 197})" font-size="27">{i * 2}</text>{/if}
      {/each}
      <circle class="b" cx={X} cy={Y} r="178" />
      {#each times(40) as i (i)}<path class="l dim" d={ray(X, Y, 160, 170, i * 9)} />{/each}
    </g>
    <circle class="core" cx={X} cy={Y} r="146" />
  </g>
  <Line d="M12 358H588" />
  <g transform={mirror}>
    <Line d={arc(X, Y, 308, 3, 25)} w={4} kind="k" />
    <path class="mark" d="M{polar(X, Y, 320, 27).join(' ')}L{polar(X, Y, 308, 31).join(' ')}L{polar(X, Y, 297, 26.5).join(' ')}Z" />
  </g>
  <path class="mark" d="M{X} 176l-14 -32h28z" />
  <circle class="lamp" cx={X} cy="62" r="66" style:opacity={loud} />
  <g mask="url(#{uid}-ends)"><Line d={trace} w={3} kind="lit" /></g>
  <path class="k" style:opacity="0.55" stroke-dasharray="3 6" d="M{X} 108V136" />
  {#each row as number, i (i)}
    <text class="t out later" class:sure={i < view.found.length} class:asked={i === view.found.length} x={562 - (row.length - 1 - i) * apart} y="52" font-size={Math.min(26, apart * 0.7)}>{number}</text>
  {/each}
</svg>
<Key x={252} y={322} key={note.keys[0]} down={view.held.includes(note.keys[0])} now={view.key === note.keys[0]} />
<Key x={348} y={322} key={note.keys[1]} down={view.held.includes(note.keys[1])} now={view.key === note.keys[1]} />
