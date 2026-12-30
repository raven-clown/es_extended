<script>
  import Cluster from "./Cluster.svelte";
  import Gauge from "./Gauge.svelte";
  import Icon from "./Icon.svelte";
  import Lane from "./Lane.svelte";
  import Rates from "./Rates.svelte";
  import { another, bagLine, emptyNote, furnace, products, round } from "../lib/rules.js";
  import { clock, fill, span } from "../lib/format.js";
  import { swap } from "../lib/motion.js";
  import { post } from "../lib/nui.js";
  import { ui, wait } from "../lib/state.svelte.js";

  const oven = $derived(ui.oven);
  const texts = $derived(ui.texts);

  let now = $state(performance.now());
  $effect(() => {
    if (!ui.open) return;
    now = performance.now();
    const timer = setInterval(() => (now = performance.now()), 500);
    return () => clearInterval(timer);
  });

  const place = $derived(oven.own.indexOf(oven.chosen));
  // Without a recipe of their own a player only sees what is in their furnaces
  const mine = $derived(oven.own.length > 0);
  const recipe = $derived(oven.recipes[oven.chosen - 1] ?? oven.recipes[0]);
  const groups = $derived(products(oven.own, oven.recipes));
  const rates = $derived(groups.find((group) => group.product === recipe.product)?.list ?? [recipe]);
  const rated = $derived(groups.some((group) => group.list.length > 1));
  const bag = $derived(oven.bag[place] ?? { takes: [], gives: [], can: 0 });
  const slots = $derived.by(() => {
    const most = Math.max(oven.slots, ...oven.rows.map((row) => row[0]));
    return Array.from({ length: most }, (_, i) => {
      const row = oven.rows.find((entry) => entry[0] === i + 1);
      return row ? furnace(row, Math.max(now, row[5]), oven.recipes) : { slot: i + 1, free: true };
    }).filter((entry) => !entry.free || entry.slot <= oven.slots);
  });

  function ask(name, slot, more) {
    if (ui.busy[slot]) return;
    wait(slot);
    post(name, { slot, ...more });
  }

  function choose(next) {
    if (next.index === oven.chosen) return;
    oven.chosen = next.index;
    post("choose", { recipe: oven.chosen });
  }
  const turn = (way) => choose(another(groups, recipe, way));
  const rate = (way) => choose(rates[(rates.indexOf(recipe) + way + rates.length) % rates.length]);

  function key(event) {
    if (!ui.open) return;
    if (event.key === "Escape") post("close");
    else if (event.key === "ArrowUp") turn(-1);
    else if (event.key === "ArrowDown") turn(1);
    else if (event.key === "ArrowLeft") rate(-1);
    else if (event.key === "ArrowRight") rate(1);
  }
</script>

<svelte:window onkeydown={key} />

<div class="sheet" class:open={ui.open}></div>
<div class="middle">
  <div class="r-win r-lit win glide" class:open={ui.open}>
    <header>
      <div class="r-head">
        <i class="r-disc sign"><Icon name="flame" /></i>
        <div>
          <h2>{oven.label}</h2>
          <p>{oven.slots === 1 ? texts.furnace_one : fill(texts.furnace_many, oven.slots)}</p>
        </div>
      </div>
      <button class="r-pill esc" onclick={() => post("close")}>{texts.furnace_close}</button>
    </header>

    <div class="rows">
      {#each slots as entry (entry.slot)}
        <div class="r-well row">
          <Gauge r={44} from={entry.part ?? 0} to={entry.part ?? 0} color={entry.over ? "rgb(var(--ok-rgb))" : "#fff"}>
            <i class="r-disc fire" class:off={entry.free} style="--c:{entry.over ? 'var(--ok-rgb)' : 'var(--fire-rgb)'}"><Icon name={entry.over ? "done" : "flame"} /></i>
          </Gauge>
          {#if entry.free && !mine}
            <div class="time wide">{texts.furnace_free}</div>
          {:else if entry.free}
            <Cluster things={round(recipe.takes)} id={recipe.index} dim />
            <Lane w={50} />
            <Cluster things={round(recipe.gives)} id={recipe.index} dim />
            <div class="time">{texts.furnace_free}<small>{emptyNote(recipe, bag, texts)}</small></div>
            <div class="press">
              <button class="r-go" disabled={ui.busy[entry.slot] || bag.can < 1} onclick={() => ask("fill", entry.slot, { recipe: oven.chosen })}>{texts.furnace_fill}</button>
            </div>
          {:else if entry.gone}
            <div class="time wide">{texts.furnace_ready}<small>{texts.furnace_gone}</small></div>
            <div class="press"><button class="r-go" disabled={ui.busy[entry.slot]} onclick={() => ask("take", entry.slot)}>{texts.furnace_take}</button></div>
          {:else}
            <Cluster things={entry.takes} />
            <Lane w={50} />
            <Cluster things={entry.gives} on />
            <div class="time">
              {entry.over ? texts.furnace_ready : clock(entry.wait)}
              <small>{entry.over ? fill(texts.furnace_ago, span(entry.ago, texts)) : fill(texts.furnace_left, entry.done, entry.rounds)}</small>
            </div>
            <div class="press">
              {#if entry.over || entry.out > 0}
                <button class="r-go" disabled={ui.busy[entry.slot]} onclick={() => ask("take", entry.slot)}>{texts.furnace_take}</button>
              {/if}
              {#if !entry.over && ui.stop}
                <button class="r-pill" disabled={ui.busy[entry.slot]} onclick={() => ask("empty", entry.slot)}>{texts.furnace_stop}</button>
              {/if}
            </div>
          {/if}
        </div>
      {/each}
    </div>

    <footer>
      {#if groups.length > 1 || rated}
        <div class="pick">
          {#if groups.length > 1}<button class="r-knob" aria-label={texts.furnace_before} onclick={() => turn(-1)}><Icon name="before" /></button>{/if}
          <span class="chosen" class:alone={groups.length < 2}>{recipe.label}</span>
          {#if groups.length > 1}<button class="r-knob" aria-label={texts.furnace_after} onclick={() => turn(1)}><Icon name="after" /></button>{/if}
          <div class="rates">
            {#key recipe.product}
              <div class="set" in:swap out:swap>
                {#if rates.length > 1}<Rates labels={rates.map((entry) => entry.rate)} at={rates.indexOf(recipe) + 1} onpick={(i) => choose(rates[i])} />{/if}
              </div>
            {/key}
          </div>
        </div>
      {/if}
      <span class="bag">{mine ? bagLine(recipe, bag, texts) : ""}</span>
    </footer>
  </div>
</div>

<style>
  .sheet {
    position: fixed;
    inset: 0;
    background: rgba(4, 6, 9, 0.35);
    opacity: 0;
    transition: opacity var(--out) var(--ease);
  }
  .sheet.open {
    opacity: 1;
    transition-duration: var(--in);
  }
  .middle {
    --k: calc(0.84 * var(--u));
    position: fixed;
    inset: 0;
    display: grid;
    place-items: center;
    pointer-events: none;
  }
  .win {
    display: flex;
    flex-direction: column;
    width: calc(720 * var(--k));
    max-height: 92vh;
    padding: calc(18 * var(--k));
    transform: scale(0.96);
  }
  .win.open {
    transform: none;
    pointer-events: auto;
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--k));
    padding: calc(4 * var(--k)) calc(4 * var(--k)) calc(18 * var(--k)) calc(10 * var(--k));
  }
  .sign {
    width: calc(42 * var(--k));
    height: calc(42 * var(--k));
  }
  .r-head h2 {
    font-size: calc(19 * var(--k));
    text-shadow: none;
  }
  .r-head p {
    font-size: calc(15 * var(--k));
  }
  .esc {
    flex: none;
    height: calc(34 * var(--k));
    font-size: calc(15 * var(--k));
  }
  .rows {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--k));
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(12 * var(--k));
    height: calc(118 * var(--k));
    padding: 0 calc(20 * var(--k));
  }
  .fire {
    width: calc(56 * var(--k));
    height: calc(56 * var(--k));
    box-shadow:
      inset 0 1px 1px rgba(255, 255, 255, 0.5),
      0 0 0 calc(2 * var(--k)) #070910;
  }
  .fire.off {
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.16),
      0 0 0 calc(2 * var(--k)) #070910;
  }
  .time {
    flex: 1;
    min-width: 0;
    margin-left: calc(8 * var(--k));
    font-weight: 600;
    font-size: calc(24 * var(--k));
    line-height: calc(28 * var(--k));
  }
  .time small {
    display: -webkit-box;
    overflow: hidden;
    font-weight: 500;
    font-size: calc(15 * var(--k));
    line-height: calc(20 * var(--k));
    color: var(--muted);
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
  }
  .press {
    display: flex;
    flex: none;
    flex-direction: column;
    gap: calc(8 * var(--k));
    width: calc(118 * var(--k));
  }
  .press button {
    width: 100%;
    height: calc(42 * var(--k));
    padding: 0 calc(10 * var(--k));
    font-size: calc(16 * var(--k));
    font-weight: 600;
  }
  footer {
    display: grid;
    gap: calc(12 * var(--k));
    margin: calc(16 * var(--k)) calc(10 * var(--k)) 0;
    font-size: calc(15 * var(--k));
    color: var(--muted);
  }
  .pick {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--k));
    height: calc(38 * var(--k));
  }
  .rates {
    display: grid;
    flex: 1;
    min-width: 0;
    justify-items: end;
  }
  .set {
    grid-area: 1 / 1;
    max-width: 100%;
  }
  .chosen.alone {
    width: auto;
    text-align: left;
  }
  .chosen {
    overflow: hidden;
    flex: none;
    width: calc(130 * var(--k));
    font-weight: 600;
    text-align: center;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--text);
  }
  .bag {
    overflow: hidden;
    min-width: 0;
    line-height: calc(24 * var(--k));
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  @media (prefers-reduced-motion: reduce) {
    .sheet,
    .sheet.open {
      transition: none;
    }
  }
</style>
