<script>
  import Gangs from "./Gangs.svelte";
  import Icon from "./Icon.svelte";
  import Close from "./Close.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { nextLevel, stroke, thingCount, track } from "../lib/rules.js";
  import { day, num } from "../lib/format.js";
  import { gangNow, money, say, second, send, t, things, toneNow, ui } from "../lib/ui.svelte.js";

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

  const other = $derived(second("store"));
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

<section class="all" style="--tone:{toneNow()}">
  <div class="desk">
    <div class="r-win sheet">
      <Gangs size={54} line={page.till ? say("welfare_till", day(page.till, ui.months)) : t("welfare_once")} />
      <p class="text">{t("welfare_text")}</p>

      <ol class="levels fade" use:more>
        {#each page.levels as level, i (i)}
          <li class:open={level.open} class:low={level.low && !level.open}>
            <span class="line" style="--part:{parts[i]}"></span>
            <span class="r-disc dot" class:off={!level.open} style="--size:34;--c:var(--ok-rgb)">{#if level.open}<Icon name="check" size={16} />{:else}{num(level.signs)}{/if}</span>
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

      <div class="r-tear"></div>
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
          <button type="button" class="r-go" class:done={page.mine} disabled={page.mine || !!page.why} onclick={sign}>
            {#if page.mine}<Icon name="check" />{t("signed")}{:else}{t("sign")}{/if}
          </button>
        {/if}
      </div>
    </div>

    <div class="r-win r-cap store">
      <div class="r-head">
        <i class="r-disc" style="--size:42"><Icon name="box" size={21} /></i>
        <div>
          <h2><span class="r-blue">{t("store")}</span>{#if other}&nbsp;<span>{other}</span>{/if}</h2>
          <p>{things(page.store.length)}</p>
        </div>
        <span class="shut"><Close {close} /></span>
      </div>
      <div class="boxes fade" use:more>
        {#if page.store.length}
          <div class="grid">
            <span class="mark r-card on" class:off={at < 0} style="--c:{Math.max(0, at) % 3};--r:{Math.floor(Math.max(0, at) / 3)}"></span>
            {#each page.store as thing (key(thing))}
              <button type="button" aria-pressed={picked === key(thing)} onclick={() => open(thing)}>
                <span class="cut">{thing.label ?? thing.name}</span>
                <span class="picture"><i class="r-floor"></i><Thing {thing} /></span>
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
          <p class="trouble" role="status">{storeTrouble}</p>
          <Stepper value={times} onchange={(next) => (times = next)} max={out?.count ?? 1} />
          <button type="button" class="r-go" class:done={taken} disabled={!out} onclick={take}>{#if taken}<Icon name="check" />{t("taken")}{:else}{t("take_out")}{/if}</button>
        {/if}
      </footer>
    </div>
  </div>
</section>

<style>
  .desk {
    display: grid;
    grid-template-columns: calc(600 * var(--u)) calc(390 * var(--u));
    align-items: end;
    gap: calc(18 * var(--u));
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
    --wash: rgba(var(--tone), 0.3);
    display: grid;
    grid-template-rows: auto auto fit-content(calc(352 * var(--u))) auto auto minmax(0, 1fr) auto;
    height: min(850 * var(--u), 100vh - 28 * var(--u));
    padding: calc(24 * var(--u)) 0 calc(22 * var(--u));
  }
  .sheet > :global(*:not(.r-tear)) {
    margin-left: calc(30 * var(--u));
    margin-right: calc(30 * var(--u));
  }
  .text {
    margin-top: calc(14 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }

  .levels {
    margin-top: calc(12 * var(--u));
    margin-bottom: calc(4 * var(--u));
    padding: calc(5 * var(--u));
    overflow-y: auto;
  }
  .levels li {
    position: relative;
    display: grid;
    grid-template: auto auto / calc(38 * var(--u)) auto minmax(0, 1fr);
    column-gap: calc(14 * var(--u));
    align-items: center;
    padding-bottom: calc(14 * var(--u));
  }
  .dot {
    z-index: 1;
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
  }
  /* From the level before down to this one, the first starts at the top of its own */
  .line {
    position: absolute;
    left: calc(15.5 * var(--u));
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
    box-shadow: 0 0 calc(10 * var(--u)) rgba(var(--ok-rgb), 0.6);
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
    padding: calc(4 * var(--u)) 0 calc(6 * var(--u));
  }
  .head h2 {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    white-space: nowrap;
    color: var(--text);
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
    stroke: #cfeaff;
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
    grid-template-columns: minmax(0, 1fr) calc(220 * var(--u));
    align-items: center;
    gap: calc(18 * var(--u));
    min-height: calc(64 * var(--u));
    padding-top: calc(12 * var(--u));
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
    height: calc(660 * var(--u));
    padding: calc(20 * var(--u)) calc(18 * var(--u)) calc(18 * var(--u));
  }
  .store .r-head {
    padding-left: calc(6 * var(--u));
  }
  .shut {
    margin-left: auto;
  }
  .boxes {
    margin: calc(12 * var(--u)) calc(-5 * var(--u));
    padding: calc(5 * var(--u));
    overflow-y: auto;
  }
  .grid {
    --gap: calc(9 * var(--u));
    position: relative;
    isolation: isolate;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: var(--gap);
  }
  .grid button,
  .mark {
    height: calc(130 * var(--u));
  }
  .grid button {
    position: relative;
    display: grid;
    justify-items: center;
    align-content: center;
    min-width: 0;
    padding: 0 calc(8 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: none;
    color: var(--text-2);
    font-size: calc(14 * var(--u));
    line-height: 1.45;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .grid button::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -2;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(50, 58, 76, 0.62), rgba(14, 17, 25, 0.8) 62%, rgba(7, 9, 14, 0.9));
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07),
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.13);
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
    font-size: calc(15.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .picture {
    position: relative;
    width: calc(58 * var(--u));
    height: calc(58 * var(--u));
    margin: calc(4 * var(--u)) 0 calc(7 * var(--u));
  }
  .picture .r-floor {
    bottom: calc(-7 * var(--u));
    width: calc(84 * var(--u));
    height: calc(18 * var(--u));
    opacity: 0.7;
  }
  .mark {
    position: absolute;
    top: 0;
    left: 0;
    z-index: -1;
    width: calc((100% - 2 * var(--gap)) / 3);
    transform: translate(calc(var(--c) * (100% + var(--gap))), calc(var(--r) * (100% + var(--gap))));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .mark.off {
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
    gap: calc(10 * var(--u));
    height: calc(150 * var(--u));
  }
  footer .trouble {
    min-height: calc(24 * var(--u));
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
