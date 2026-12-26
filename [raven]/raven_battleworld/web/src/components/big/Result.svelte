<script>
  import Badge from "../Badge.svelte";
  import Pips from "./Pips.svelte";
  import Word from "../Word.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { HOW, facing, scoreOf } from "../../lib/match.js";
  import { dissolve } from "../../lib/motion.js";
  import { clock, fill } from "../../lib/text.js";

  let { match, tones, L } = $props();

  const own = $derived(match.last === match.side);
  // Whoever watches from outside has no side that wins or loses
  const kind = $derived(match.last === 0 ? "draw" : match.place === 0 ? "won" : own ? "win" : "lose");
  const best = $derived(match.last > 0 ? match.last : 1);
  const order = $derived(facing(match));
  const closer = $derived(match.how === HOW.out ? match.people[match.closer]?.name : null);
  const why = $derived.by(() => {
    if (kind === "lose" && match.how === HOW.gave) return L.gave_own;
    if (kind === "lose" && match.how === HOW.left) return L.gone_own;
    return L[`how_${match.how}`] ?? "";
  });
</script>

<div class="result {kind}" style="--one:{tones[best].main};--low:{tones[best].low};--deep:{tones[best].deep}" in:dissolve={{ duration: 180 }} out:dissolve={{ duration: 250 }}>
  <div class="ground"></div>
  <div class="canvas">
    {#if kind === "win"}<svg class="rays" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><path d="M-200 250H790L670 310H-200zM190 130H1100L1080 140H170zM1160 180H2200V206H1108zM-200 420H700L664 438H-200zM1310 690H2200V746H1196zM-200 760H860L800 790H-200zM1030 858H2200V870H1008z" /></svg>{/if}
    {#if kind === "win"}
      <div class="word"><Word text={L.win} size={520} y={620} from="#fff" middle="#dff4ff" to="#4dbdff" back="#073a5e" /></div>
    {:else if kind === "lose"}
      <div class="half upper"><Word text={L.lose} size={460} y={600} from="#e4e8ef" middle="#aab1bf" to="#5d6677" back="#07090d" /></div>
      <div class="half lower"><Word text={L.lose} size={460} y={600} from="#c9ced8" middle="#8a92a2" to="#4c5464" back="#07090d" /></div>
      <svg class="cut" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid meet" aria-hidden="true"><path d="M-900 620 2820 385" /></svg>
    {:else if kind === "won"}
      <div class="side"><Badge side={match.sides[best - 1]} size={330} tone={tones[best].main} /><b class:long={match.sides[best - 1].name.length > 16}>{match.sides[best - 1].name}</b><span>{L.round_won}</span></div>
    {:else}
      <div class="word"><Word text={L.draw} size={460} y={600} from="#fff" middle="#d9e0ec" to="#8794ab" back="#0d121d" /></div>
    {/if}
    <div class="band">
      {#each order as number, i (number)}
        {@const side = match.sides[number - 1]}
        <div class="team" class:right={i === 1}><Badge {side} size={88} tone={tones[number].main} /><div><b>{side.name}</b><Pips need={match.need} score={scoreOf(match, number)} tone={tones[number].main} mirror={i === 1} size={15} /></div></div>
        {#if i === 0}<strong><SubtleNumber value={scoreOf(match, order[0])} /> : <SubtleNumber value={scoreOf(match, order[1])} /></strong>{/if}
      {/each}
    </div>
    <p><span>{fill(L.round_over, match.round, clock(match.took))}</span><span>{closer ? fill(L.closed_by, closer) : why}</span></p>
  </div>
</div>

<style>
  .result,
  .ground,
  .word,
  .half {
    position: absolute;
    inset: 0;
  }
  .win .ground {
    background: radial-gradient(70% 80% at 50% 42%, rgba(24, 120, 184, 0.9), rgba(7, 34, 56, 0.93) 60%, rgba(4, 12, 21, 0.96));
  }
  .lose .ground {
    background: radial-gradient(46% 90% at 100% 60%, rgba(150, 74, 26, 0.5), transparent), rgba(10, 12, 18, 0.9);
  }
  .draw .ground {
    background: radial-gradient(70% 80% at 50% 42%, rgba(66, 78, 102, 0.9), rgba(15, 19, 29, 0.95) 70%);
  }
  .won .ground {
    background: radial-gradient(64% 78% at 50% 34%, var(--one), var(--low) 52%, var(--deep));
    opacity: 0.93;
  }
  .side {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(112 * var(--u));
    display: grid;
    justify-items: center;
    text-align: center;
    animation: land 420ms var(--ease) both;
  }
  .side b {
    max-width: calc(1700 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    margin-top: calc(22 * var(--u));
    font: 600 calc(118 * var(--u)) / 1.35 var(--font-head);
  }
  .side .long {
    font-size: calc(76 * var(--u));
  }
  .side span {
    font: 600 calc(36 * var(--u)) / 1.4 var(--font-head);
  }
  .rays {
    position: absolute;
    left: calc(50% - 50vw);
    top: calc(50% - 50vh);
    width: 100vw;
    height: 100vh;
    overflow: visible;
    fill: #7fd0ff;
    opacity: 0.17;
    animation: pass 3s linear both;
  }
  .word {
    animation: land 420ms var(--ease) both;
  }
  .upper {
    clip-path: polygon(-50% -50%, 150% -50%, 150% 34.6%, -50% 57.1%);
    animation: up 700ms var(--ease) 120ms both;
  }
  .lower {
    clip-path: polygon(-50% 57.1%, 150% 34.6%, 150% 150%, -50% 150%);
    transform: translate(calc(-30 * var(--u)), calc(16 * var(--u)));
    animation: down 700ms var(--ease) 120ms both;
  }
  .cut {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    overflow: visible;
    fill: none;
    stroke: #f6b26b;
    stroke-width: 5;
    animation: draw 420ms var(--ease) both;
  }
  .band {
    position: absolute;
    left: -100vw;
    right: -100vw;
    top: calc(748 * var(--u));
    height: calc(132 * var(--u));
    display: grid;
    grid-template-columns: calc(560 * var(--u)) calc(300 * var(--u)) calc(560 * var(--u));
    justify-content: center;
    align-items: center;
    background: rgba(5, 8, 14, 0.8);
    animation: rise 400ms var(--ease) 150ms both;
  }
  .team {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: calc(22 * var(--u));
    min-width: 0;
  }
  .team div {
    min-width: 0;
    display: grid;
    gap: calc(6 * var(--u));
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .team b {
    max-width: 100%;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(32 * var(--u)) / 1.4 var(--font-head);
  }
  .right div {
    justify-items: end;
  }
  strong {
    display: flex;
    justify-content: center;
    gap: calc(20 * var(--u));
    font: 600 calc(76 * var(--u)) / 1 var(--font-head);
  }
  p {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(904 * var(--u));
    margin: 0;
    display: flex;
    justify-content: center;
    gap: calc(28 * var(--u));
    font: 400 calc(25 * var(--u)) / 1.5 var(--font-body);
    color: #dfe5ee;
    animation: rise 400ms var(--ease) 250ms both;
  }
  @keyframes land {
    from {
      transform: scale(1.16);
      opacity: 0;
    }
  }
  @keyframes rise {
    from {
      transform: translateY(calc(18 * var(--u)));
      opacity: 0;
    }
  }
  @keyframes up {
    from {
      transform: translate(calc(-15 * var(--u)), calc(8 * var(--u)));
      opacity: 0;
    }
  }
  @keyframes down {
    from {
      transform: translate(calc(-15 * var(--u)), calc(8 * var(--u)));
      opacity: 0;
    }
  }
  @keyframes draw {
    from {
      transform: scaleX(0);
      opacity: 0;
    }
  }
  @keyframes pass {
    from {
      transform: translateX(calc(-70 * var(--u)));
    }
    to {
      transform: translateX(calc(40 * var(--u)));
    }
  }
</style>
