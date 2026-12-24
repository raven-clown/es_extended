<script>
  import { arc, box, polar } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note, aim } = $props();

  // A door handle. The pick follows the mouse around the keyhole, the wrench turns the lock
  const [X, Y] = [232, 240];
  let art;

  function point(event) {
    const at = art.getBoundingClientRect();
    const x = event.clientX - at.left - (X / 600) * at.width;
    const y = event.clientY - at.top - (Y / 400) * at.height;
    // Below the lock it stays on the side the hand is on
    aim(y > 0 ? Math.sign(x) * 90 : (Math.atan2(x, -y) * 180) / Math.PI);
  }

  const turned = $derived(view.reason === "won" ? 90 : view.turn * 90);
  const [tipX, tipY] = polar(X, Y, 206, 90);
</script>

<svelte:window onpointermove={point} />

<svg class="art" bind:this={art} viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx={X} cy="386" rx="170" ry="24" />
  <path class="b" d={box(148, 18, 168, 362, 26)} />
  <circle class="d" cx={X} cy="46" r="7" /><circle class="d" cx={X} cy="354" r="7" />
  <g class="lever" class:open={view.reason === "won"}><path class="b" d="M214 92H498Q520 92 520 112T498 132H214Z" /></g>
  <circle class="b" cx={X} cy="112" r="34" /><circle class="d" cx={X} cy="112" r="14" />
  <circle class="b" cx={X} cy={Y} r="74" /><circle class="d" cx={X} cy={Y} r="58" />
  <path class="flat l dim" style:stroke-width="6" d={arc(X, Y, 90, 0, 90)} />
  {#if turned > 1}<path class="flat k" style:stroke-width="6" d={arc(X, Y, 90, 0, turned)} />{/if}
  <g transform="rotate({turned} {X} {Y})">
    <g class:shake={view.stuck}>
      <circle class="b" cx={X} cy={Y} r="48" />
      <path class="d" d="M{X - 9} {Y - 22}a10 10 0 1 1 18 0L{X + 6} {Y - 8}L{X + 8} {Y + 30}H{X - 8}L{X - 6} {Y - 8}Z" />
      <path class="b" d={box(X - 5, Y + 18, 10, 100, 3)} /><path class="b" d={box(X - 13, Y + 110, 26, 74, 8)} /><path class="g" d={box(X - 6, Y + 122, 12, 50, 4)} />
    </g>
  </g>
  <Line d="{arc(X, Y, 206, -90, 90)}M{tipX} {tipY}" dash="2 10" />
  <g transform="rotate({view.aim} {X} {Y})">
    <g class:shake={view.stuck}><Line d="M{X} {Y - 4}V{Y - 180}q0 -13 10 -13t10 13V{Y - 60}" w={5} kind={view.strain > 0.55 ? "l bad" : "lit"} /></g>
  </g>
  <g transform="translate(362 196)"><path class="b" d={box(-11, -16, 22, 32, 11)} /><path class="k" d="M0 -9V-3" /></g>
</svg>
<Key x={404} y={196} key={note.keys[0]} down={view.held.includes(note.keys[0])} now />
