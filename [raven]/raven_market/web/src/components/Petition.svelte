<script>
  import Close from "./Close.svelte";
  import Gangs from "./Gangs.svelte";
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { nextLevel, stroke, thingCount, track } from "../lib/rules.js";
  import { day, num } from "../lib/format.js";
  import { gangNow, money, say, send, t, toneNow, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const page = $derived(ui.page ?? { levels: [], store: [], names: [], signs: 0 });
  const gang = $derived(gangNow());
  const parts = $derived(track(page.levels, page.signs ?? 0));
  const next = $derived(nextLevel(page.levels, page.signs ?? 0));
  const count = (thing) => thingCount(thing, money, num);
  const key = (thing) => `${thing.id}:${thing.name}`;

  let trouble = $state("");
  let picked = $state(null);
  let times = $state(1);
  let storeTrouble = $state("");
  let taken = $state(false);
  let takenTimer = 0;

  const out = $derived(page.store.find((thing) => key(thing) === picked) ?? null);
  const at = $derived(page.store.findIndex((thing) => key(thing) === picked));
  const signs = (n) => (n === 1 ? t("signs_one") : say("signs", num(n)));

  $effect(() => {
    if (out && times > out.count) times = Math.max(1, out.count);
  });
  $effect(() => () => clearTimeout(takenTimer));

  async function sign() {
    trouble = "";
    const answer = await send("sign");
    if (!answer.ok) trouble = answer.text ?? "";
  }

  function open(thing) {
    picked = key(thing);
    times = 1;
    storeTrouble = "";
    taken = false;
  }

  async function take() {
    storeTrouble = "";
    const answer = await send("take", { kind: out.id, name: out.name, count: times });
    if (!answer.ok) {
      storeTrouble = answer.text ?? "";
      return;
    }
    times = 1;
    taken = true;
    clearTimeout(takenTimer);
    takenTimer = setTimeout(() => (taken = false), 1600);
  }
</script>

<div class="desk" style="--tone:{toneNow()}">
  <section class="glass sheet">
    <Gangs size={54} line={ui.title} />
    <p class="text">{t("welfare_text")} {page.till ? say("welfare_till", day(page.till, ui.months)) : t("welfare_once")}</p>

    <ol class="levels fade" use:more>
      {#each page.levels as level, i (i)}
        <li class:open={level.open} class:low={level.low && !level.open}>
          <span class="line" style="--part:{parts[i]}"></span>
          <span class="dot">{#if level.open}<Icon name="check" size={16} />{:else}{num(level.signs)}{/if}</span>
          <b>{say("welfare_level", i + 1)}</b>
          <small>{level.open ? t("welfare_open") : level.low ? (typeof level.tier === "string" ? say("welfare_low_tier", level.tier) : t("welfare_low")) : say("welfare_need", num(level.signs))}</small>
          <span class="goods">
            {#each level.goods as thing, j (j)}
              <span class="one"><span class="tiny"><Thing {thing} /></span><span class="cut">{[count(thing), thing.label ?? thing.name].filter(Boolean).join(" ")}</span></span>
            {/each}
          </span>
        </li>
      {/each}
    </ol>

    <div class="head">
      <h2><SubtleNumber value={page.signs ?? 0} format={signs} /></h2>
      <p>{next ? say("need", num(next.more), next.level) : t("need_none")}</p>
    </div>

    {#if ui.rules.names !== false}
      <ul class="names fade" use:more>
        {#each page.names as row, i (`${row.name}:${row.at}:${i}`)}
          <li in:dissolve={{ duration: 250 }}>
            <svg viewBox="0 0 120 34" aria-hidden="true"><path pathLength="1" d={stroke(row.name)} /></svg>
            <span class="cut">{row.name}</span>
          </li>
        {:else}
          <li class="who">{t("who_none")}</li>
        {/each}
      </ul>
    {:else}
      <div class="names"></div>
    {/if}

    <div class="bottom">
      {#if ui.rules.sign !== false}
        <p class="trouble" role="status">{trouble || (page.mine ? "" : (page.why ?? (page.days > 0 ? say("welfare_wait", page.days) : "")))}</p>
        <button type="button" class="act go" class:done={page.mine} disabled={page.mine || !!page.why} onclick={sign}>
          {#if page.mine}<Icon name="check" />{t("signed")}{:else}{t("sign")}{/if}
        </button>
      {/if}
    </div>
  </section>

  <section class="glass store">
    <header>
      <h2>{t("store")}</h2>
      <Close {close} />
    </header>
    <div class="boxes fade" use:more>
      {#if page.store.length}
        <div class="grid">
          <span class="mark" class:off={at < 0} style="--c:{Math.max(0, at) % 3};--r:{Math.floor(Math.max(0, at) / 3)}"></span>
          {#each page.store as thing (key(thing))}
            <button type="button" aria-pressed={picked === key(thing)} onclick={() => open(thing)}>
              <span class="picture"><Thing {thing} /></span>
              <span class="cut">{thing.label ?? thing.name}</span>
              <b class="cut">{thing.kind === "account" ? money(thing.count) : num(thing.count)}</b>
            </button>
          {/each}
        </div>
      {:else}
        <div class="none">
          <b>{t("store_empty")}</b>
          <p>{t("store_hint")}</p>
        </div>
      {/if}
    </div>
    <footer>
      {#if ui.rules.take === false || !page.store.length}
        <p></p>
      {:else if !gang.may}
        <p class="right">{t("take_right")}</p>
      {:else}
        <Stepper value={times} onchange={(next) => (times = next)} max={out?.count ?? 1} />
        <button type="button" class="act go" class:done={taken} disabled={!out} onclick={take}>{#if taken}<Icon name="check" />{t("taken")}{:else}{t("take_out")}{/if}</button>
        <p class="trouble" role="status">{storeTrouble}</p>
      {/if}
    </footer>
  </section>
</div>

<style>
  .desk {
    display: grid;
    grid-template-columns: calc(600 * var(--u)) calc(380 * var(--u));
    align-items: end;
    gap: calc(16 * var(--u));
  }
  h2,
  p,
  ol,
  ul {
    margin: 0;
    padding: 0;
    list-style: none;
  }

  .sheet {
    position: relative;
    display: grid;
    grid-template-rows: auto auto fit-content(calc(366 * var(--u))) auto minmax(0, 1fr) auto;
    height: calc(860 * var(--u));
    padding: calc(24 * var(--u)) calc(28 * var(--u)) calc(22 * var(--u));
    background: linear-gradient(180deg, rgba(var(--tone), 0.3), rgba(var(--tone), 0) 30%), rgba(14, 17, 27, 0.8);
  }
  .text {
    margin-top: calc(14 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }

  .levels {
    margin: calc(14 * var(--u)) 0 calc(8 * var(--u));
    overflow-y: auto;
  }
  .levels li {
    position: relative;
    display: grid;
    grid-template: auto auto / calc(38 * var(--u)) auto minmax(0, 1fr);
    column-gap: calc(12 * var(--u));
    align-items: center;
    padding-bottom: calc(14 * var(--u));
  }
  .dot {
    position: relative;
    z-index: 1;
    display: grid;
    place-items: center;
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    border-radius: 50%;
    background: var(--surface-3);
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    color: var(--text-2);
    transition:
      background-color var(--dur) var(--ease),
      color var(--dur) var(--ease);
  }
  .open .dot {
    background-color: #1d5a45;
    color: #a5f0cd;
  }
  /* From the level before down to this one, the first starts at the top of its own */
  .line {
    position: absolute;
    left: calc(17.5 * var(--u));
    bottom: calc(100% - 19 * var(--u));
    width: calc(3 * var(--u));
    height: 100%;
    background: var(--surface-3);
  }
  .line::after {
    content: "";
    position: absolute;
    inset: 0;
    background: var(--ok);
    transform: scaleY(var(--part));
    transform-origin: top;
    transition: transform calc(2 * var(--dur)) var(--ease);
  }
  .levels li:first-child .line {
    display: none;
  }
  .levels b {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
  }
  .levels small {
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .open small {
    font-weight: 600;
    color: var(--ok);
  }
  .goods {
    grid-column: 2 / -1;
    display: flex;
    flex-wrap: wrap;
    gap: calc(4 * var(--u)) calc(18 * var(--u));
    min-width: 0;
  }
  .low .goods {
    opacity: 0.55;
  }
  .one {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    min-width: 0;
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .tiny {
    flex-shrink: 0;
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
  }

  .head {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    padding: calc(12 * var(--u)) 0 calc(6 * var(--u));
    border-top: calc(1 * var(--u)) solid var(--line-strong);
  }
  .head h2 {
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .head p {
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .names {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    align-content: start;
    column-gap: calc(22 * var(--u));
    overflow-y: auto;
  }
  .names li {
    min-width: 0;
    padding-bottom: calc(6 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .names li span {
    display: block;
    border-top: calc(1 * var(--u)) solid var(--line-strong);
    padding-top: calc(2 * var(--u));
  }
  .names .who {
    grid-column: 1 / -1;
    padding-top: calc(10 * var(--u));
    font-size: calc(14.5 * var(--u));
  }
  .names svg {
    display: block;
    width: 100%;
    height: calc(38 * var(--u));
    margin-bottom: calc(-7 * var(--u));
  }
  .names path {
    fill: none;
    stroke: rgba(255, 255, 255, 0.8);
    stroke-width: 1.5;
    stroke-linecap: round;
    stroke-linejoin: round;
    stroke-dasharray: 1;
    animation: write 700ms var(--ease) both;
  }
  @keyframes write {
    from {
      stroke-dashoffset: 1;
    }
  }

  .bottom {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(210 * var(--u));
    align-items: center;
    gap: calc(18 * var(--u));
    min-height: calc(64 * var(--u));
    padding-top: calc(14 * var(--u));
  }
  .trouble {
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--red);
  }
  .bottom .trouble {
    color: var(--text-2);
  }

  .store {
    display: grid;
    grid-template-rows: auto minmax(0, 1fr) auto;
    height: calc(620 * var(--u));
    background: rgba(14, 17, 27, 0.8);
  }
  .store header {
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .store h2 {
    padding-left: calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
  }
  .boxes {
    margin: calc(12 * var(--u)) 0;
    overflow-y: auto;
  }
  .grid {
    position: relative;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
  .grid button,
  .mark {
    height: calc(128 * var(--u));
  }
  .grid button {
    position: relative;
    display: grid;
    justify-items: center;
    align-content: center;
    min-width: 0;
    padding: 0 calc(8 * var(--u));
    border: 0;
    background: none;
    color: var(--text-2);
    font-size: calc(14 * var(--u));
    line-height: 1.45;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .grid button:hover,
  .grid button[aria-pressed="true"] {
    color: var(--text);
  }
  .grid button .cut {
    max-width: 100%;
  }
  .grid b {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .picture {
    width: calc(58 * var(--u));
    height: calc(58 * var(--u));
    margin-bottom: calc(4 * var(--u));
  }
  .mark {
    position: absolute;
    top: 0;
    left: 0;
    width: calc(100% / 3);
    border-radius: calc(10 * var(--u));
    background: rgba(var(--accent-rgb), 0.1);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
    transform: translate(calc(var(--c) * 100%), calc(var(--r) * 100%));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0;
  }
  .none {
    display: grid;
    align-content: center;
    height: 100%;
    padding: 0 calc(24 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.55;
    text-align: center;
    color: var(--text-2);
  }
  .none b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    color: var(--text);
  }
  footer {
    display: grid;
    align-content: end;
    gap: calc(8 * var(--u));
    height: calc(150 * var(--u));
  }
  footer .trouble {
    min-height: calc(40 * var(--u));
    text-align: center;
  }
  .right {
    align-self: center;
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    text-align: center;
    color: var(--text-2);
  }
</style>
