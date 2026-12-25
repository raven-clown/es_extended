<script>
  import Badge from "../Badge.svelte";
  import Pips from "./Pips.svelte";
  import Word from "../Word.svelte";
  import { app, time } from "../../lib/store.svelte.js";
  import { facing, left, scoreOf } from "../../lib/match.js";
  import { dissolve } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  let { match, tones, L } = $props();

  const order = $derived(facing(match));
  const word = $derived(match.deciding ? L.final_intro : fill(L.round_intro, match.round));
  const seconds = $derived(Math.max(1, Math.ceil(left(match, time.now))));
  const arena = $derived(app.config.arenas[match.arena - 1]?.name);
</script>

<div class="round" in:dissolve={{ duration: 200 }} out:dissolve={{ duration: 250 }}>
  <div class="dark"></div>
  <div class="canvas">
    {#each order as number, i (number)}
      {@const side = match.sides[number - 1]}
      <div class="gang" class:right={i === 1} style="--tone:{tones[number].main};--low:{tones[number].low};--high:{tones[number].high}">
        <i></i>
        <Badge {side} size={176} tone={tones[number].main} />
        <div><b class:long={[...side.name].length > 12}>{side.name}</b><Pips need={match.need} score={scoreOf(match, number)} tone={tones[number].high} mirror={i === 1} /></div>
      </div>
    {/each}
    <div class="word"><Word text={word} size={250} y={700} /></div>
    <div class="under"><b>{arena}</b><span>{L.fight_in}</span>{#key seconds}<strong>{seconds}</strong>{/key}</div>
  </div>
</div>

<style>
  .round,
  .dark,
  .word {
    position: absolute;
    inset: 0;
  }
  .dark {
    background: radial-gradient(80% 90% at 50% 55%, rgba(5, 7, 12, 0.5), rgba(5, 7, 12, 0.86));
  }
  .gang {
    position: absolute;
    left: 0;
    top: calc(130 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(28 * var(--u));
    width: calc(840 * var(--u));
    height: calc(250 * var(--u));
    padding-left: calc(110 * var(--u));
    animation: come-left 500ms var(--ease) both;
  }
  .right {
    left: auto;
    right: 0;
    flex-direction: row-reverse;
    padding: 0 calc(110 * var(--u)) 0 0;
    text-align: right;
    animation-name: come-right;
  }
  .gang i {
    position: absolute;
    top: 0;
    bottom: 0;
    left: -100vw;
    right: 0;
    background: linear-gradient(90deg, var(--low) 62%, var(--tone) 90%, var(--high) 108%);
    clip-path: polygon(0 0, 100% 0, calc(100% - 160 * var(--u)) 100%, 0 100%);
    opacity: 0.94;
  }
  .right i {
    left: 0;
    right: -100vw;
    background: linear-gradient(270deg, var(--low) 62%, var(--tone) 90%, var(--high) 108%);
    clip-path: polygon(calc(160 * var(--u)) 0, 100% 0, 100% 100%, 0 100%);
  }
  .gang div {
    position: relative;
    display: grid;
    justify-items: start;
    gap: calc(14 * var(--u));
    min-width: 0;
  }
  .right div {
    justify-items: end;
  }
  .gang b {
    max-width: calc(440 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(58 * var(--u)) / 1.3 var(--font-head);
  }
  .gang .long {
    font-size: calc(40 * var(--u));
  }
  .word {
    animation: land 450ms var(--ease) 120ms both;
  }
  .under {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(800 * var(--u));
    display: grid;
    justify-items: center;
    font: 400 calc(24 * var(--u)) / 1.5 var(--font-body);
    color: #dfe3ea;
    animation: rise 400ms var(--ease) 250ms both;
  }
  .under b {
    font: 600 calc(38 * var(--u)) / 1.5 var(--font-head);
    color: #fff;
  }
  .under strong {
    font: 600 calc(76 * var(--u)) / 1.15 var(--font-head);
    color: #fff;
    animation: tick 300ms var(--ease) both;
  }
  @keyframes come-left {
    from {
      transform: translateX(-100%);
    }
  }
  @keyframes come-right {
    from {
      transform: translateX(100%);
    }
  }
  @keyframes land {
    from {
      transform: scale(1.14);
      opacity: 0;
    }
  }
  @keyframes rise {
    from {
      transform: translateY(calc(16 * var(--u)));
      opacity: 0;
    }
  }
  @keyframes tick {
    from {
      transform: scale(1.18);
      opacity: 0.2;
    }
  }
</style>
