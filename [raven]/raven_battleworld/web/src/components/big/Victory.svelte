<script>
  import Badge from "../Badge.svelte";
  import Word from "../Word.svelte";
  import { app, here } from "../../lib/store.svelte.js";
  import Points from "./Points.svelte";
  import { dissolve } from "../../lib/motion.js";
  import { spots } from "../../lib/match.js";
  import { fill, num } from "../../lib/text.js";

  // people is the line, best one first. Their characters stand in the game behind the page
  let { match, tones, people, L } = $props();

  const final = $derived(match.final);
  const first = $derived(final.winner || match.side);
  const side = $derived(match.sides[first - 1]);
  const other = $derived(match.sides[2 - first]);
  const kind = $derived(final.winner === 0 ? "drawn" : final.winner === match.side ? "victory" : "defeat");
  const usual = $derived(spots(people.length));
  const placed = $derived(people.map((row, i) => ({ row, x: here.line?.find((spot) => spot.place === row.place)?.x || usual[i] })));
  const LOOK = { victory: ["#fff", "#d9f1ff", "#7accff", "#06304f"], defeat: ["#e9edf4", "#b9c0cd", "#6b7485", "#0a0d14"], drawn: ["#fff", "#dbe2ee", "#8c99b0", "#0d121d"] };

  const award = (row) => (row.award ? app.config.awards[row.award - 1] : null);
</script>

<div class="victory {kind}" in:dissolve={{ duration: 400 }} out:dissolve={{ duration: 300 }}>
  <div class="ground"></div>
  <div class="canvas">
    <div class="word"><Word text={L[kind]} size={150} y={162} from={LOOK[kind][0]} middle={LOOK[kind][1]} to={LOOK[kind][2]} back={LOOK[kind][3]} /></div>
    <div class="who"><Badge {side} size={88} tone={tones[first].main} /><b>{side.name}</b></div>
    <div class="score"><strong>{first === 1 ? final.a : final.b} : {first === 1 ? final.b : final.a}</strong><span>{L.vs} {other.name}</span></div>
  </div>
  <div class="points"><Points {match} {L} /></div>
  {#each placed as { row, x }, i (row.place)}
    {@const got = award(row)}
    <div class="plate" class:best={i === 0} style="--x:{x};--n:{i}">
      <em class:gold={row.mvp}>{row.mvp ? L.mvp : got ? L[`award_${got}`] : " "}</em>
      <b>{row.name}</b>
      <span>{got && !row.mvp ? fill(L[`award_value_${got}`], num(row.value)) : `${row.kills} / ${row.deaths} / ${row.assists}`}</span>
    </div>
  {/each}
</div>

<style>
  .victory,
  .ground,
  .word {
    position: absolute;
    inset: 0;
  }
  .ground {
    background: linear-gradient(0deg, rgba(4, 8, 15, 0.95) 8%, rgba(4, 8, 15, 0.6) 24%, transparent 42%), radial-gradient(60% 74% at 50% 56%, transparent 30%, var(--edge)), linear-gradient(180deg, var(--edge), transparent 46%);
  }
  .victory {
    --edge: rgba(5, 42, 74, 0.82);
  }
  .defeat,
  .drawn {
    --edge: rgba(12, 16, 25, 0.86);
  }
  /* Above the heads. The best one in the middle is what this screen is for */
  .word {
    transform-origin: 50% 11%;
    animation: land 500ms var(--ease) both;
  }
  .who {
    position: absolute;
    left: calc(150 * var(--u));
    top: calc(48 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    max-width: calc(480 * var(--u));
    font: 600 calc(34 * var(--u)) / 1.4 var(--font-head);
  }
  .who b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .score {
    position: absolute;
    right: calc(150 * var(--u));
    top: calc(44 * var(--u));
    display: grid;
    text-align: right;
    font: 400 calc(20 * var(--u)) / 1.5 var(--font-body);
    color: #dbe2ec;
  }
  .score strong {
    font: 600 calc(54 * var(--u)) / 1.15 var(--font-head);
    color: #fff;
  }
  .plate {
    position: absolute;
    left: calc(var(--x) * 100%);
    bottom: calc(96 * var(--u));
    width: calc(280 * var(--u));
    margin-left: calc(-140 * var(--u));
    display: grid;
    justify-items: center;
    text-align: center;
    font: 400 calc(19 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
    animation: rise 400ms var(--ease) calc(150ms + var(--n) * 70ms) both;
  }
  .plate b {
    max-width: 100%;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(29 * var(--u)) / 1.4 var(--font-head);
    color: #fff;
  }
  .plate em {
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
    color: #8fd6ff;
    white-space: pre;
  }
  .plate .gold {
    font-size: calc(27 * var(--u));
    color: #ffd76a;
  }
  .best b {
    font-size: calc(48 * var(--u));
  }
  .best {
    width: calc(380 * var(--u));
    margin-left: calc(-190 * var(--u));
    font-size: calc(22 * var(--u));
  }
  .points {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(40 * var(--u));
    display: flex;
    justify-content: center;
    animation: rise 400ms var(--ease) 550ms both;
  }
  @keyframes land {
    from {
      transform: scale(1.3);
      opacity: 0;
    }
  }
  @keyframes rise {
    from {
      transform: translateY(calc(18 * var(--u)));
      opacity: 0;
    }
  }
</style>
