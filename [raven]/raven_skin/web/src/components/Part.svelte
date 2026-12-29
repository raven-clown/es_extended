<script>
  import Colours from "./Colours.svelte";
  import Find from "./Find.svelte";
  import Grid from "./Grid.svelte";
  import Icon from "./Icon.svelte";
  import Slide from "./Slide.svelte";
  import Step from "./Step.svelte";
  import Tints from "./Tints.svelte";
  import { more } from "../lib/scroll.js";
  import { lockOf, near, pickPiece, pickStyle, pieces, strengthOf, styleShown } from "../lib/rules.js";
  import { lockFixed, lockThere, money, nameOf, partName, pick, rowName, sexNow, t, ui, undo, value } from "../lib/ui.svelte.js";

  let { part, live } = $props();

  let text = $state("");

  const main = $derived(part.rows.find((row) => row.key === part.piece) ?? null);
  const strength = $derived(main ? strengthOf(part, main) : null);
  const colour = $derived(part.rows.find((row) => row.how === "colour") ?? null);
  const tints = $derived(part.rows.filter((row) => row.how === "tint"));
  const others = $derived(part.rows.filter((row) => row !== main && row !== colour && row.how !== "tint" && !(row.how === "opacity" && row.key !== strength)));
  const picks = $derived(part.name === "sex");

  const shown = (key, how) => (how === "style" && strength ? styleShown(value(key), value(strength)) : value(key));
  const now = $derived(main ? shown(main.key, main.how) : 0);
  const owned = $derived(main ? (main.how === "style" && strength ? styleShown(ui.skin[main.key], ui.skin[strength]) : ui.skin[main.key]) : 0);
  const least = $derived(main ? (main.how === "style" ? -1 : main.min) : 0);
  const most = $derived(main ? (ui.limits[main.key] ?? 0) : 0);
  const dirty = $derived(part.rows.some((row) => row.key in ui.wanted));

  const shut = (piece, shade) => (ui.staff ? null : lockOf(ui.locks, sexNow(), part.name, piece, shade));
  // Staff see every lock there is, players only the ones that keep them out
  const mark = (piece, shade) => (ui.staff ? (lockThere(sexNow(), part.name, piece, shade) ?? lockFixed(sexNow(), part.name, piece, shade)) : shut(piece, shade));
  const list = $derived(main ? pieces({ least, most, text, names: (n) => nameOf(part.name, n), hidden: ui.showLocked || ui.staff ? null : (n) => n !== owned && shut(n) !== null }) : []);
  const colourMost = $derived(colour ? Math.max(0, ui.limits[colour.key] ?? 0) : 0);

  const choose = (n) => pick(main.how === "style" ? pickStyle(n, main.key, strength, { ...ui.skin, ...ui.wanted }, ui.skin) : pickPiece(part, n, ui.skin));

  export function step(by) {
    if (main) choose(near(list, now, by));
  }

  function pickOther(row, n) {
    const with_ = strengthOf(part, row);
    pick(row.how === "style" ? pickStyle(n, row.key, with_, { ...ui.skin, ...ui.wanted }, ui.skin) : { [row.key]: n });
  }
  // Sliding something that is not there yet picks the first one
  const strong = (row, n) => pick({ ...(n > 0 && value(row.key) < 0 ? { [row.key]: 0 } : {}), [strengthOf(part, row)]: n });
  const signed = (n) => (n > 0 ? `+${n}` : String(n));
  const styleOf = (row) => styleShown(value(row.key), value(strengthOf(part, row)));
</script>

<div class="part">
  <header>
    <h3>{partName(part.name)}</h3>
    {#if ui.mode === "shop" && ui.once === null}<span class="price">{part.price > 0 ? money(part.price) : t("free")}</span>{/if}
    <button type="button" class="back" class:on={dirty} tabindex={dirty ? 0 : -1} onclick={() => undo(part)}><Icon name="undo" size={16} />{t("reset")}</button>
  </header>

  {#if main}
    <div class="tools">
      {#if ui.search}<Find bind:value={text} label={t("search")} onenter={() => list.length && choose(list[0])} />{:else}<span></span>{/if}
      <Step value={now} min={list[0] ?? least} max={list[list.length - 1] ?? most} onstep={step} onset={choose} label={partName(part.name)} none={t("none")} />
    </div>
    <div class="fill"><Grid {part} {list} value={now} {owned} onpick={choose} lock={(n) => mark(n)} {live} /></div>
    {#if colour}
      <Colours value={value(colour.key)} max={colourMost} onpick={(n) => pick({ [colour.key]: n })} lock={(n) => now >= 0 && mark(now, n)} whole={!ui.staff && now >= 0 && shut(now) !== null} hidden={ui.showLocked || ui.staff ? null : (n) => n !== value(colour.key) && shut(now, n) !== null} />
    {/if}
    {#if strength}
      <div class="line"><span>{t("how_strong")}</span><Slide value={value(strength)} max={10} onchange={(n) => strong(main, n)} label={t("how_strong")} /><b>{value(strength)}</b></div>
    {/if}
    {#if tints.length}<Tints rows={tints} onpick={pick} />{/if}
  {:else if picks}
    <div class="sexes">
      {#each ["man", "woman"] as who, n (who)}
        <button type="button" class:on={value("sex") === n} onclick={() => pick({ sex: n })}><Icon name={who} size={92} /><b>{t(who)}</b></button>
      {/each}
    </div>
  {:else}
    <div class="rows fade" use:more>
      {#each others as row (row.key)}
        {#if row.how === "pick"}
          <div class="row">
            <div class="head"><span>{rowName(row.key)}</span><Step value={value(row.key)} max={ui.limits[row.key] ?? 0} onstep={(by) => pick({ [row.key]: Math.min(ui.limits[row.key] ?? 0, Math.max(0, value(row.key) + by)) })} onset={(n) => pick({ [row.key]: n })} label={rowName(row.key)} /></div>
            <Slide value={value(row.key)} max={ui.limits[row.key] ?? 0} onchange={(n) => pick({ [row.key]: n })} label={rowName(row.key)} />
          </div>
        {:else if row.how === "style"}
          <div class="row">
            <div class="head"><span>{rowName(row.key)}</span><Step value={styleOf(row)} min={-1} max={ui.limits[row.key] ?? 0} none={t("none")} onstep={(by) => pickOther(row, Math.min(ui.limits[row.key] ?? 0, Math.max(-1, styleOf(row) + by)))} onset={(n) => pickOther(row, n)} label={rowName(row.key)} /></div>
            <Slide value={value(strengthOf(part, row))} max={10} onchange={(n) => strong(row, n)} label="{rowName(row.key)}, {t('how_strong')}" />
          </div>
        {:else if row.how === "percent"}
          <div class="row">
            <div class="head"><span>{rowName(row.key)}</span></div>
            <div class="mix"><small>{t("mother")}</small><Slide value={value(row.key)} max={100} middle={50} onchange={(n) => pick({ [row.key]: n })} label={rowName(row.key)} /><small>{t("father")}</small></div>
          </div>
        {:else}
          <div class="row">
            <div class="head"><span>{rowName(row.key)}</span><button type="button" class="zero" disabled={value(row.key) === 0} onclick={() => pick({ [row.key]: 0 })}>{signed(value(row.key))}</button></div>
            <Slide value={value(row.key)} min={-10} max={10} middle={0} onchange={(n) => pick({ [row.key]: n })} label={rowName(row.key)} show={signed} />
          </div>
        {/if}
      {/each}
    </div>
  {/if}
</div>

<style>
  .part {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    height: 100%;
    padding: calc(16 * var(--u));
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(28 * var(--u));
    flex-shrink: 0;
  }
  h3 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
  }
  .price {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    color: var(--money);
  }
  .back {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    margin-left: auto;
    padding: calc(4 * var(--u)) calc(10 * var(--u));
    border: 0;
    border-radius: 999px;
    background: none;
    color: var(--text-2);
    font-size: calc(14 * var(--u));
    opacity: 0;
    pointer-events: none;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .back.on {
    opacity: 1;
    pointer-events: auto;
  }
  .back:hover {
    background-color: var(--control);
  }
  .tools {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    gap: calc(8 * var(--u));
  }
  .fill {
    flex: 1;
    min-height: 0;
  }
  .line {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) calc(24 * var(--u));
    align-items: center;
    gap: calc(14 * var(--u));
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .line b {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    text-align: right;
    color: var(--text);
  }
  .sexes {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(10 * var(--u));
  }
  .sexes button {
    display: grid;
    justify-items: center;
    gap: calc(14 * var(--u));
    padding: calc(34 * var(--u)) 0 calc(24 * var(--u));
    border: 0;
    border-radius: calc(18 * var(--u));
    background: var(--glass-card);
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur) var(--ease), box-shadow var(--dur) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .sexes button :global(svg) {
    stroke-width: 1.1;
  }
  .sexes button:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  .sexes .on,
  .sexes .on:hover {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.12);
    color: var(--text);
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
  }
  .sexes b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  .rows {
    display: flex;
    flex: 1;
    flex-direction: column;
    gap: calc(8 * var(--u));
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    display: grid;
    flex-shrink: 0;
    gap: calc(8 * var(--u));
    padding: calc(10 * var(--u)) calc(14 * var(--u)) calc(12 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: calc(28 * var(--u));
    font-size: calc(15 * var(--u));
  }
  .zero {
    min-width: calc(44 * var(--u));
    padding: calc(3 * var(--u)) calc(8 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--control);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .zero:hover:not(:disabled) {
    background-color: var(--control-on);
  }
  .zero:disabled {
    color: var(--muted);
    cursor: default;
  }
  .mix {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .mix small {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
</style>
