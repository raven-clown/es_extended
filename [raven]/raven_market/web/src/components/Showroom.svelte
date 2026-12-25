<script>
  import Choice from "./Choice.svelte";
  import Close from "./Close.svelte";
  import Gangs from "./Gangs.svelte";
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { pass } from "../lib/motion.js";
  import { sideways } from "../lib/scroll.js";
  import { ladder, missing, most } from "../lib/rules.js";
  import { num } from "../lib/format.js";
  import { fetchNui } from "../lib/nui.js";
  import { amountText, gangNow, say, send, t, tickets, toneNow, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const gang = $derived(gangNow());
  const tone = $derived(toneNow());
  const levels = $derived(ladder(ui.goods));
  const row = $derived(levels.flatMap((level) => level.goods));

  // The best thing the gang can reach is the one to look at
  let picked = $state(ladder(ui.goods).flatMap((level) => level.goods).filter((good) => (good.level ?? 0) <= (gangNow().level ?? 0)).at(-1)?.n ?? ui.goods[0]?.n ?? null);
  let side = $state(1);
  let times = $state(1);
  let to = $state(null);
  let trouble = $state("");
  let done = $state(false);
  let strip = $state();
  let mark = $state({ x: 0, w: 0 });
  let doneTimer = 0;

  const good = $derived(row.find((one) => one.n === picked) ?? null);
  const limit = $derived(most(good, ui.rules.amount !== false));
  const price = $derived((good?.price ?? 0) * times);
  const short = $derived(missing(gang.tickets, price));
  const low = $derived((good?.level ?? 0) > (gang.level ?? 0));
  const stop = $derived(!good ? t("nothing_here") : !gang.may ? t("no_right") : low ? say("level_need", good.level) : short ? say("few", num(short)) : good.to === "both" && !to ? t("to") : "");
  const owners = $derived([
    { name: "gang", label: t("to_gang") },
    { name: "buyer", label: t("to_buyer") },
  ]);
  const owner = $derived(good?.kind !== "vehicle" ? null : good.to === "both" ? to : (good.to ?? "gang"));

  function pick(n, node) {
    if (n === picked) return;
    side = row.findIndex((one) => one.n === n) > row.findIndex((one) => one.n === picked) ? 1 : -1;
    picked = n;
    times = 1;
    to = null;
    trouble = "";
    done = false;
    node?.scrollIntoView({ behavior: "smooth", inline: "nearest", block: "nearest" });
  }

  $effect(() => {
    void row.length;
    const node = strip?.querySelector(`[data-n="${picked}"]`);
    if (!node) return;
    const place = () => (mark = { x: node.offsetLeft, w: node.offsetWidth });
    place();
    const sizes = new ResizeObserver(place);
    sizes.observe(strip);
    return () => sizes.disconnect();
  });

  $effect(() => {
    void times;
    void to;
    trouble = "";
  });

  $effect(() => () => clearTimeout(doneTimer));

  function onkey(e) {
    if ((e.key !== "ArrowRight" && e.key !== "ArrowLeft") || e.target.tagName === "INPUT") return;
    const next = row[row.findIndex((one) => one.n === picked) + (e.key === "ArrowRight" ? 1 : -1)];
    if (next) pick(next.n, strip?.querySelector(`[data-n="${next.n}"]`));
  }

  async function buy() {
    if (stop || ui.busy) return;
    const n = picked;
    const name = good.label ?? good.name;
    const answer = await send("gangbuy", { n, times, to: owner ?? undefined });
    if (n !== picked) {
      const text = answer.ok ? t("got_it") : answer.text;
      if (text) fetchNui("tell", { text: `${name}: ${text}`, ok: answer.ok });
      return;
    }
    if (!answer.ok) {
      trouble = answer.text ?? "";
      return;
    }
    times = 1;
    done = true;
    clearTimeout(doneTimer);
    doneTimer = setTimeout(() => (done = false), 1800);
  }
</script>

<svelte:window onkeydown={onkey} />

<section class="glass room" style="--tone:{tone}">
  <header>
    <Gangs size={58} line={ui.title} />
    <span class="gap"></span>
    <span class="purse"><Icon name="ticket" size={24} /><b><SubtleNumber value={gang.tickets ?? 0} format={tickets} /></b></span>
    <Close {close} />
  </header>

  <div class="floor" class:bare={!good}>
    {#if good}
      {#key good.n}
        <div class="show" in:pass={{ way: side }} out:pass={{ way: -side, duration: 150 }}>
          <div class="words">
            <p>{t(`kind_${good.kind}`)}</p>
            <h2 class:long={String(good.label ?? good.name).length > 16}>{good.label ?? good.name}</h2>
            <p>{amountText(good)}</p>
          </div>
          <div class="piece" class:car={good.kind === "vehicle"} class:low><Thing thing={good} /></div>
        </div>
      {/key}
    {:else}
      <p class="none">{t("nothing_here")}</p>
    {/if}
  </div>

  {#if good}
    <aside>
      <p class="cost" class:poor={short > 0 && !done}><SubtleNumber value={price} format={tickets} /></p>
      <p class="left" class:off={short > 0}>{t("after")} <b><SubtleNumber value={Math.max(0, (gang.tickets ?? 0) - price)} format={num} /></b></p>
      <div class="way">
        {#if good.kind === "vehicle"}
          {#if good.to === "both"}<Choice items={owners} value={to} onchange={(name) => (to = name)} label={t("to")} />{/if}
          <p>{owner ? t(`to_${owner}_hint`) : ""}</p>
        {:else if limit > 1}
          <Stepper value={times} onchange={(next) => (times = next)} max={limit} reach={Math.max(1, Math.floor((gang.tickets ?? 0) / good.price))} />
        {:else}
          <p>{t("once")}</p>
        {/if}
      </div>
      <p class="trouble" role="status">{trouble}</p>
      <button type="button" class="act go" class:done disabled={!!stop || done} onclick={buy}>
        {#if done}<Icon name="check" />{t("got_it")}{:else}{#if low}<Icon name="lock" />{/if}{stop || t("take_it")}{/if}
      </button>
    </aside>
  {/if}

  <div class="well strip" bind:this={strip} use:sideways>
    <span class="mark" class:off={!good} style="transform:translateX({mark.x}px);width:{mark.w}px"></span>
    {#each levels as level (level.level)}
      <div class="level" class:far={level.level > (gang.level ?? 0)}>
        <h3>{#if level.level > (gang.level ?? 0)}<Icon name="lock" size={15} />{/if}{level.level ? say("level", level.level) : t("level_all")}</h3>
        <div class="things">
          {#each level.goods as one (one.n)}
            <button type="button" data-n={one.n} aria-pressed={one.n === picked} title={one.label ?? one.name} onclick={(e) => pick(one.n, e.currentTarget)}>
              <span class="small"><Thing thing={one} /></span>
              <span class="tag"><Icon name="ticket" size={15} />{num(one.price)}</span>
            </button>
          {/each}
        </div>
      </div>
    {/each}
  </div>
</section>

<style>
  .room {
    position: relative;
    display: grid;
    grid-template: auto calc(368 * var(--u)) auto / minmax(0, 1fr) calc(330 * var(--u));
    grid-template-areas: "head head" "floor buy" "strip strip";
    width: min(calc(1560 * var(--u)), calc(100vw - 32px));
    border-radius: calc(16 * var(--u));
    overflow: hidden;
    background:
      radial-gradient(28% 11% at 51% 63%, rgba(var(--tone), 0.4), rgba(var(--tone), 0) 100%),
      radial-gradient(40% 56% at 51% 54%, rgba(var(--tone), 0.15), rgba(var(--tone), 0) 100%),
      rgba(14, 17, 27, 0.8);
  }
  header {
    grid-area: head;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    min-width: 0;
    padding: calc(2 * var(--u)) calc(4 * var(--u)) 0;
  }
  .gap {
    flex: 1 1 0;
  }
  .purse {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    white-space: nowrap;
    color: var(--ticket);
  }
  .purse b {
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
  }

  .floor {
    overflow: hidden;
    grid-area: floor;
    position: relative;
    min-width: 0;
  }
  .bare {
    grid-column: 1 / -1;
  }
  .show {
    position: absolute;
    inset: 0;
    display: grid;
    grid-template-columns: calc(360 * var(--u)) minmax(0, 1fr);
    align-items: end;
  }
  .words {
    align-self: center;
    padding-left: calc(28 * var(--u));
  }
  .words p,
  .words h2 {
    margin: 0;
  }
  .words p {
    min-height: calc(26 * var(--u));
    font-size: calc(16 * var(--u));
    line-height: calc(26 * var(--u));
    color: var(--text-2);
  }
  .words h2 {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 3;
    overflow: hidden;
    padding: calc(3 * var(--u)) 0;
    font-family: var(--font-head);
    font-size: calc(42 * var(--u));
    font-weight: 600;
    line-height: 1.2;
    overflow-wrap: anywhere;
  }
  .words .long {
    font-size: calc(30 * var(--u));
  }
  .piece {
    --art-width: 1.2;
    --art-fill: rgba(255, 255, 255, 0.17);
    --art-line: rgba(255, 255, 255, 0.78);
    justify-self: center;
    width: calc(270 * var(--u));
    height: calc(270 * var(--u));
    margin-bottom: calc(44 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .piece :global(svg) {
    -webkit-box-reflect: below calc(-54 * var(--u)) linear-gradient(transparent 62%, rgba(0, 0, 0, 0.22));
  }
  .piece.car :global(svg) {
    -webkit-box-reflect: below calc(-60 * var(--u)) linear-gradient(transparent 50%, rgba(0, 0, 0, 0.24));
  }
  .piece.car {
    --art-width: 1.1;
    --art-tone: rgba(var(--accent-rgb), 0.42);
    width: calc(600 * var(--u));
    max-width: 100%;
    height: calc(300 * var(--u));
    margin-bottom: calc(26 * var(--u));
  }
  .piece.low {
    opacity: 0.55;
  }
  .none {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    margin: 0;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }

  aside {
    grid-area: buy;
    align-self: center;
    display: grid;
    padding-right: calc(28 * var(--u));
  }
  aside p {
    margin: 0;
  }
  .cost {
    font-family: var(--font-head);
    font-size: calc(36 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    white-space: nowrap;
    color: var(--ticket);
    transition: color var(--dur) var(--ease);
  }
  .cost.poor {
    color: var(--red);
  }
  .left {
    font-size: calc(15 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
    transition: opacity var(--dur) var(--ease);
  }
  .left b {
    font-weight: 600;
    color: var(--text);
  }
  .way {
    display: grid;
    align-content: start;
    padding-top: calc(20 * var(--u));
    gap: calc(8 * var(--u));
    height: calc(106 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .trouble {
    display: grid;
    align-content: center;
    min-height: calc(50 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.45;
    color: #ff8f8f;
  }
  .act {
    height: calc(48 * var(--u));
    font-size: calc(15.5 * var(--u));
  }

  .strip {
    grid-area: strip;
    position: relative;
    display: flex;
    min-height: calc(166 * var(--u));
    gap: calc(24 * var(--u));
    padding: calc(10 * var(--u)) calc(14 * var(--u)) calc(14 * var(--u));
    overflow-x: auto;
  }
  .level {
    flex: 0 0 auto;
  }
  h3 {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    height: calc(26 * var(--u));
    margin: 0 0 calc(6 * var(--u)) calc(4 * var(--u));
    font-size: calc(14 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  .things {
    display: flex;
  }
  .strip button {
    display: grid;
    justify-items: center;
    align-content: space-between;
    width: calc(136 * var(--u));
    height: calc(110 * var(--u));
    padding: calc(9 * var(--u)) calc(8 * var(--u)) calc(8 * var(--u));
    border: 0;
    background: none;
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .strip button:hover,
  .strip button[aria-pressed="true"] {
    color: var(--text);
  }
  .small {
    width: calc(108 * var(--u));
    height: calc(62 * var(--u));
    opacity: 0.8;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .strip button:hover .small,
  .strip button[aria-pressed="true"] .small {
    opacity: 1;
  }
  .far .small {
    opacity: 0.4;
  }
  .tag {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  .tag :global(svg) {
    color: var(--ticket);
  }
  .mark {
    position: absolute;
    left: 0;
    bottom: calc(14 * var(--u));
    height: calc(110 * var(--u));
    border-radius: calc(10 * var(--u));
    background: rgba(var(--accent-rgb), 0.1);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0;
  }
</style>
