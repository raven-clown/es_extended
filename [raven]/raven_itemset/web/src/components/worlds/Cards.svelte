<script>
  import { tick } from "svelte";
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Lock from "../Lock.svelte";
  import Loot from "../Loot.svelte";
  import Mark from "../Mark.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { isBig, t, toneOf, ui } from "../../lib/state.svelte.js";
  import { busy, goods, got, rows, secret, several } from "../../lib/game.svelte.js";
  import { weightOf } from "../../lib/rules.js";
  import { more } from "../../lib/scroll.js";

  let { set } = $props();

  const MOST = 10;
  const FAN = [-4, -3, -2, -1, 0, 1, 2, 3, 4];

  let cards = $state.raw([]);
  let open = $state([]);
  let places = $state([]);
  let deck = $state();
  let ready = $state(false);
  let going = null;

  const all = $derived(goods());
  const haul = $derived(rows());
  const cols = $derived(cards.length > 5 ? Math.ceil(cards.length / 2) : Math.max(1, cards.length));
  const size = $derived(cards.length > 5 ? 158 : cards.length > 3 ? 206 : 252);

  export async function play({ results, run, sound }) {
    going = { run, sound };
    ready = false;
    open = [];
    const top = new Set([...results].sort((a, b) => weightOf(b) - weightOf(a)).slice(0, MOST));
    cards = results.filter((row) => top.has(row));
    await tick();
    const from = deck.getBoundingClientRect();
    await Promise.all(
      places.slice(0, cards.length).map((node, i) => {
        const to = node.getBoundingClientRect();
        const x = from.left + from.width / 2 - to.left - to.width / 2;
        const y = from.top + from.height / 2 - to.top - to.height / 2;
        return run.move(node, [{ transform: `translate(${x}px, ${y}px) rotate(${(i - cards.length / 2) * 9}deg) scale(0.8)`, opacity: 0 }, { opacity: 1, offset: 0.15 }, { transform: "translate(0px, 0px) rotate(0deg) scale(1)", opacity: 1 }], { duration: 640, delay: i * 90 });
      })
    );
    ready = true;
    ui.holding = true;
    await run.hold();
    ui.holding = false;
    ready = false;
    for (let i = 0; i < cards.length; i++) {
      if (open[i]) continue;
      open[i] = true;
      sound("flip");
      await run.wait(110);
    }
    await run.wait(520);
  }

  export function reset() {
    cards = [];
    open = [];
  }

  function flip(i) {
    if (!ready || open[i]) return;
    open[i] = true;
    going.sound("flip");
    if (cards.every((_, at) => open[at])) going.run.release();
  }

  function lean(e) {
    const box = e.currentTarget.getBoundingClientRect();
    e.currentTarget.style.setProperty("--ry", `${((e.clientX - box.left) / box.width - 0.5) * 22}deg`);
    e.currentTarget.style.setProperty("--rx", `${((e.clientY - box.top) / box.height - 0.5) * -18}deg`);
  }

  function rest(e) {
    e.currentTarget.style.setProperty("--ry", "0deg");
    e.currentTarget.style.setProperty("--rx", "0deg");
  }
</script>

{#snippet back(mark)}
  <span class="back"><span class="ring"><Mark icon={set.icon ?? "cards"} size={mark} /></span></span>
{/snippet}

<div class="cards" class:dealt={cards.length > 0} style="--size:{size}">
  <div class="fan" bind:this={deck}>
    {#each FAN as i (i)}<span class="leaf" style="--i:{i}">{@render back(44)}</span>{/each}
  </div>

  {#if cards.length > 0}
    <div class="spread" style="--cols:{cols}">
      {#each cards as row, i (i)}
        {@const g = got(row)}
        <button type="button" class="place" class:open={open[i]} class:ready bind:this={places[i]} onclick={() => flip(i)} onpointermove={lean} onpointerleave={rest} style="--tone:{toneOf(row.prize)}" aria-label={open[i] ? row.prize.label : t("flip_one")}>
          <span class="halo" class:big={isBig(row.prize)}></span>
          <span class="turn">
            <span class="side">{@render back(size * 0.2)}</span>
            <span class="side face">
              {#if open[i]}
                <span class="shine"></span>
                <Art prize={row.prize} size={size * 0.56} />
                <b>{g.title}</b><span class:money={row.prize.kind === "account"}>{g.amount}</span><small>{g.rank}</small>
              {/if}
            </span>
          </span>
        </button>
      {/each}
    </div>
  {/if}

  <div class="book air">
    <Head {set} />
    <Tabs />
    {#if several() && ui.results.length > MOST}
      <div class="more scroll" use:more>{#each haul as row, i (i)}<Loot {row} size={92} />{/each}</div>
    {:else if !secret()}
      <ul class="scroll" use:more>
        {#each all as g (g.id)}<li class:gone={g.gone} style="--own:{g.tone}"><Art prize={g.prize} size={40} /><span><b>{g.prize.label} {g.amount}</b><small>{g.gone ? g.note : [g.note, g.chance].filter(Boolean).join(" ")}</small></span><Lock {g} /></li>{/each}
      </ul>
    {/if}
    <Pledge />
  </div>
  <div class="deal air">
    <Say />
    {#if ready}<span>{t("flip_one")}</span>{/if}
    <div>{#if !busy()}<Cost /><Count />{/if}<Go size={54} wide={230} /></div>
  </div>
  <div class="esc"><Close /></div>
</div>

<style>
  .cards {
    background: linear-gradient(90deg, rgba(5, 7, 12, 0.86), rgba(5, 7, 12, 0.55) 34%);
  }
  .fan {
    position: absolute;
    left: calc(50% - 125 * var(--u));
    top: calc(50% - 250 * var(--u));
    width: calc(250 * var(--u));
    height: calc(368 * var(--u));
    transition:
      transform 640ms var(--ease),
      opacity 400ms var(--ease);
  }
  .dealt .fan {
    transform: translateY(-86%) scale(0.7);
    opacity: 0;
  }
  .leaf {
    position: absolute;
    inset: 0;
    transform: rotate(calc(var(--i) * 9deg)) translateY(calc(var(--i) * 0px));
    transform-origin: 50% 190%;
    transition: transform 520ms var(--ease);
    animation: fan 760ms var(--ease) both;
  }
  .fan:hover .leaf {
    transform: rotate(calc(var(--i) * 10.5deg));
  }
  @keyframes fan {
    from {
      transform: rotate(0deg) translateY(18%);
      opacity: 0;
    }
  }
  .back {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    border-radius: calc(14 * var(--u));
    background:
      repeating-linear-gradient(45deg, rgba(var(--accent-rgb), 0.1) 0 1px, transparent 0 calc(12 * var(--u))),
      repeating-linear-gradient(-45deg, rgba(var(--accent-rgb), 0.1) 0 1px, transparent 0 calc(12 * var(--u))),
      linear-gradient(160deg, #1d2538, #0b0e16 70%);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.2),
      inset 0 0 0 calc(9 * var(--u)) #0f131d,
      inset 0 0 0 calc(10 * var(--u)) rgba(var(--accent-rgb), 0.45),
      calc(-8 * var(--u)) calc(6 * var(--u)) calc(22 * var(--u)) rgba(0, 0, 0, 0.45);
    color: var(--accent);
  }
  .ring {
    width: 40%;
    aspect-ratio: 1;
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: #0c1018;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.6);
  }
  .spread {
    position: absolute;
    left: 50%;
    top: calc(50% - 40 * var(--u));
    display: grid;
    grid-template-columns: repeat(var(--cols), auto);
    gap: calc(20 * var(--u));
    transform: translate(-50%, -50%);
  }
  .place {
    --rx: 0deg;
    --ry: 0deg;
    position: relative;
    width: calc(var(--size) * var(--u));
    height: calc(var(--size) * 1.47 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    color: inherit;
    font: inherit;
    perspective: calc(1100 * var(--u));
  }
  .ready:not(.open) {
    cursor: pointer;
  }
  .turn {
    position: absolute;
    inset: 0;
    transform-style: preserve-3d;
    transform: rotateX(var(--rx)) rotateY(var(--ry));
    transition: transform 640ms var(--ease);
  }
  .open .turn {
    transform: rotateX(var(--rx)) rotateY(calc(180deg + var(--ry)));
  }
  .side {
    position: absolute;
    inset: 0;
    backface-visibility: hidden;
    -webkit-backface-visibility: hidden;
  }
  .face {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(4 * var(--u));
    overflow: hidden;
    border-radius: calc(14 * var(--u));
    background: radial-gradient(90% 60% at 50% 108%, var(--tone), transparent), linear-gradient(180deg, #1a2132, #0b0e16);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--tone),
      inset 0 0 0 calc(9 * var(--u)) rgba(8, 10, 16, 0.5);
    transform: rotateY(180deg);
    line-height: 1.3;
  }
  .face b {
    margin-top: calc(10 * var(--u));
    font-family: var(--font-head);
    font-size: calc(var(--size) * 0.085 * var(--u));
    font-weight: 600;
  }
  .face > span:not(.thing):not(.shine) {
    font-size: calc(var(--size) * 0.075 * var(--u));
  }
  .money {
    color: #8fe6bb;
  }
  .face small {
    font-size: calc(var(--size) * 0.06 * var(--u));
    color: #fff;
  }
  .shine {
    position: absolute;
    inset: -40%;
    background: linear-gradient(115deg, transparent 42%, rgba(255, 255, 255, 0.28) 50%, transparent 58%);
    animation: shine 1100ms var(--ease) 260ms both;
  }
  @keyframes shine {
    from {
      transform: translateX(-70%);
    }
    to {
      transform: translateX(70%);
    }
  }
  .halo {
    position: absolute;
    inset: -42%;
    background: radial-gradient(closest-side, var(--tone), transparent);
    opacity: 0;
    transition: opacity 640ms var(--ease);
    pointer-events: none;
  }
  .open .halo {
    opacity: 0.2;
  }
  .open .halo.big {
    opacity: 0.75;
  }
  .book {
    position: absolute;
    left: calc(64 * var(--u));
    top: 50%;
    width: calc(290 * var(--u));
    max-height: 80%;
    display: flex;
    flex-direction: column;
    gap: calc(18 * var(--u));
    transform: translateY(-50%);
    transition: opacity 400ms var(--ease);
  }
  .more {
    display: flex;
    flex-wrap: wrap;
    gap: calc(8 * var(--u));
  }
  ul {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    margin: 0;
    padding: 0;
    list-style: none;
  }
  li {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    font-size: calc(16 * var(--u));
    line-height: 1.3;
  }
  li span {
    flex: 1;
  }
  li b {
    display: block;
    font-weight: 500;
  }
  li small {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .gone {
    opacity: 0.4;
  }
  .deal {
    position: absolute;
    left: 50%;
    bottom: calc(80 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
    font-size: calc(14 * var(--u));
  }
  .deal > div {
    display: flex;
    align-items: center;
    gap: calc(26 * var(--u));
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
</style>
