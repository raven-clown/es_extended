<script>
  import { untrack } from "svelte";
  import Play from "./Play.svelte";
  import Result from "./Result.svelte";
  import Round from "./Round.svelte";
  import Summary from "./Summary.svelte";
  import Victory from "./Victory.svelte";
  import Winner from "./Winner.svelte";
  import { app, shades } from "../../lib/store.svelte.js";
  import { line } from "../../lib/match.js";
  import { fetchNui } from "../../lib/nui.js";

  // The big moments cover the whole screen, one after the other. The client learns which one is up, it moves the camera and hides the rest
  let { match, name } = $props();

  const L = $derived(app.config.locale);
  const tones = $derived(shades(match));
  const people = $derived(match.final ? line(match.final, app.config.finale.most) : []);

  $effect(() => {
    const up = name;
    untrack(() => fetchNui("stage", { name: up || false, places: up === "victory" ? people.map((row) => row.place) : undefined }));
  });
  $effect(() => () => fetchNui("stage", { name: false }));
</script>

<div class="big">
  {#if name === "round"}<Round {match} {tones} {L} />{/if}
  {#if name === "result"}<Result {match} {tones} {L} />{/if}
  {#if name === "winner"}<Winner {match} {tones} {L} />{/if}
  {#if name === "victory"}<Victory {match} {tones} {people} {L} />{/if}
  {#if name === "play"}<Play {match} {tones} {L} />{/if}
  {#if name === "summary"}<Summary {match} {tones} {L} />{/if}
</div>

<style>
  .big {
    --u: min(calc(100vw / 1920), calc(100vh / 1080));
    position: absolute;
    inset: 0;
    overflow: hidden;
    pointer-events: none;
  }
  /* The middle of the screen in the shape everything is laid out for */
  .big :global(.canvas) {
    position: absolute;
    left: calc(50% - 960 * var(--u));
    top: calc(50% - 540 * var(--u));
    width: calc(1920 * var(--u));
    height: calc(1080 * var(--u));
  }
</style>
