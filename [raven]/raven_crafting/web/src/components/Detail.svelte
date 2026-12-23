<script>
  import Icon from "./Icon.svelte";
  import Part from "./Part.svelte";
  import Ring from "./Ring.svelte";
  import Segmented from "./Segmented.svelte";
  import Slot from "./Slot.svelte";
  import Small from "./Small.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import TextSwap from "./TextSwap.svelte";
  import Thing from "./Thing.svelte";
  import { ui, t, ctx, chanceNow } from "../lib/state.svelte.js";
  import { boostRoom, guaranteeOf, haveOf, labelOf, limitOf, ownOf, recipePictures, statusOf, titleOf, vaultsOf } from "../lib/rules.js";
  import { amount, duration, fill, num, percent, span } from "../lib/format.js";
  import { pageIn, fadeBlur } from "../lib/motion.js";
  import { more, sideways } from "../lib/scroll.js";

  let { recipe, pick, onmethod } = $props();

  const method = $derived(recipe.methods[pick.method - 1] ?? recipe.methods[0]);
  const main = $derived(method.gives[0]);
  const extras = $derived(method.gives.slice(1));
  const vaults = $derived(vaultsOf(ui.state, method));
  const vault = $derived(vaults.find((v) => v.place === ui.vault) ?? null);
  const guarantee = $derived(guaranteeOf(ui.state, method));
  const limit = $derived(limitOf(ui.state, method, ui.clock - ui.since));
  const chance = $derived(chanceNow(method, pick.boost));
  const base = $derived(guarantee?.due ? 100 : (method.chance ?? null));
  const run = $derived(ui.run && ui.run.recipe === recipe.index && ui.run.method === method.index ? ui.run : null);
  const result = $derived(ui.result && ui.result.recipe === recipe.index && ui.result.method === method.index ? ui.result : null);
  const methods = $derived(
    recipe.methods.map((m) => ({ name: m.index, label: m.label ?? fill(t("method"), m.index), dot: statusOf(recipe, m, ctx()).kind }))
  );
  const sources = $derived([{ name: 0, label: t("inventory") }, ...vaults.map((v) => ({ name: v.place, label: v.label }))]);
  const busy = $derived(!!ui.run);
  const wide = $derived(recipe.methods.some((m) => m.boost.length > 0 || m.protect.length > 0));
  const options = $derived(!guarantee?.due && (method.protect.length > 0 || (method.boost.length > 0 && base != null && base < 100)));
  const times = $derived(busy ? 1 : pick.count);
  const about = $derived([recipe.description, method.hint].filter(Boolean).join(" "));
  const standing = $derived.by(() => {
    const status = statusOf(recipe, method, ctx(), pick);
    if (status.kind === "ready") return fill(t("can_make"), status.times);
    if (status.kind === "missing") return fill(t("missing"), status.missing);
    if (status.kind === "limited") return fill(t("limited"), span(status.wait));
    return t(status.kind);
  });
  const line = $derived.by(() => {
    if (result?.total) return { text: fill(t("done"), result.made, result.total - result.made), kind: result.made > 0 ? "success" : "error" };
    if (result) return { text: t(result.outcome), kind: { failed: "error", protected: "warning" }[result.outcome] ?? "success" };
    return ui.message ?? { text: about || (run ? t("working") : standing), kind: "" };
  });
  const sides = $derived([
    ...extras.map((thing) => ({ thing, text: t("extras") })),
    ...method.onFail.map((thing) => ({ thing, text: t("on_fail") })),
  ]);

  function names(list) {
    return list.map((thing) => (thing.count > 1 ? `${labelOf(thing, ui.names)} x${num(thing.count)}` : labelOf(thing, ui.names))).join(", ");
  }

  function needNote(need) {
    const out = [];
    if (need.onSuccess) out.push(need.onSuccess.length ? fill(t("becomes"), names(need.onSuccess)) : t("used_up"));
    if (need.onFail) out.push(need.onFail.length ? fill(t("becomes_failed"), names(need.onFail)) : t("breaks"));
    return out.join(", ") || t("keeps");
  }

  function useNote(use, have) {
    const stored = use.kind === "weapon" ? 0 : ownOf(vault?.held, use.id);
    return fill(t(stored > 0 ? "have_vault" : "have"), amount(use, have));
  }

  function sideNote(thing) {
    const out = [labelOf(thing, ui.names)];
    if (thing.count > 1) out.push(`x${num(thing.count)}`);
    if (thing.chance != null) out.push(`${percent(thing.chance)}%`);
    return out.join(" ");
  }

  function room(boost, i) {
    return Math.min(boostRoom(method, i, pick), Math.floor(ownOf(ui.held, boost.id) / boost.count));
  }

  function setBoost(i, times) {
    pick.boost = { ...pick.boost, [i + 1]: times };
  }

  $effect(() => {
    if (busy) return;
    for (const [i, boost] of method.boost.entries()) {
      const now = pick.boost[i + 1] || 0;
      const most = guarantee?.due ? 0 : Math.min(boost.most, Math.floor(ownOf(ui.held, boost.id) / boost.count));
      if (now > most) setBoost(i, most);
    }
    const protect = method.protect[pick.protect - 1];
    if (pick.protect && (!protect || guarantee?.due || ownOf(ui.held, protect.id) < protect.count)) pick.protect = 0;
  });
</script>

{#snippet chanceText()}
  <TextSwap value={guarantee?.due ? "sure" : chance == null ? "unknown" : "number"}>
    {#snippet children(k)}
      {#if k === "number"}<SubtleNumber value={chance ?? 0} format={percent} />%{:else}<span class="word">{t(k)}</span>{/if}
    {/snippet}
  </TextSwap>
{/snippet}

{#key recipe.index}
  <div class="detail" in:pageIn>
    {#if methods.length > 1}
      <div class="slide" use:sideways><Segmented items={methods} value={method.index} onchange={onmethod} /></div>
    {/if}

    <div class="scroll" use:more>
      <section class="hero rim" class:wide>
        <div class="main">
          <div class="stand">
            <Ring {base} more={(chance ?? 0) - (base ?? 0)} due={!!guarantee?.due} {run} outcome={result?.outcome ?? null}>
              <Thing thing={main} srcs={recipePictures(recipe, ui.images)} />
            </Ring>
          </div>
          <div class="about">
            <h2>{titleOf(recipe, ui.names)}{#if main.count > 1}{" "}<span>x{num(main.count)}</span>{/if}</h2>
            <p class={line.kind} aria-live="polite"><TextSwap value={line.text}>{#snippet children(text)}{text}{/snippet}</TextSwap></p>
            <dl>
              <div>
                <dt>{t("chance")}</dt>
                <dd class:sure={guarantee?.due}>{@render chanceText()}</dd>
              </div>
              <div>
                <dt>{t("time")}</dt>
                <dd>{duration(method.duration)}</dd>
              </div>
              {#if method.game}
                <div>
                  <dt>{t("starts")}</dt>
                  <dd>{t("game")}</dd>
                </div>
              {/if}
              {#if limit}
                <div class:warn={limit.left === 0}>
                  <dt>{t(limit.left === 0 ? "again" : "limit")}</dt>
                  <dd>{limit.left === 0 ? span(limit.wait) : fill(t("limit_left"), limit.left, limit.count)}</dd>
                </div>
              {/if}
            </dl>
          </div>
        </div>

        {#if guarantee}
          <div class="promise" class:due={guarantee.due}>
            <span>{guarantee.due ? t("guarantee_now") : fill(t("guarantee_left"), guarantee.left)}</span>
            <div class="track"><i style="transform:scaleX({guarantee.points / guarantee.after})"></i></div>
          </div>
        {/if}

        {#if sides.length > 0}
          <div class="also">
            {#each sides as row}
              <span class="chip">{row.text}<b>{sideNote(row.thing)}</b></span>
            {/each}
          </div>
        {/if}
      </section>

      {#if method.uses.length > 0 || method.needs.length > 0}
        <section class="takes rim">
          <div class="line">
            <h3>{t("takes")}</h3>
            {#if vaults.length > 0 && method.uses.length > 0}
              <span class="where">{t("source")}</span>
              <div class="slide from" use:sideways><Segmented items={sources} value={vault?.place ?? 0} onchange={(place) => (ui.vault = place)} /></div>
            {/if}
          </div>
          <div class="slots" style="--n:{method.uses.length + method.needs.length > 4 ? 5 : 4}">
            {#each method.uses as use (use.id)}
              {@const have = haveOf(use, ui.held, vault)}
              <Slot thing={use} need={use.count * times} lacking={have < use.count * times} note={useNote(use, have)} />
            {/each}
            {#each method.needs as need (`tool:${need.id}`)}
              {@const lacking = ownOf(ui.held, need.id) < need.count}
              <Slot thing={need} need={need.count} tool {lacking} note={lacking ? useNote({ ...need, kind: "weapon" }, ownOf(ui.held, need.id)) : needNote(need)} />
            {/each}
          </div>
        </section>
      {/if}

      {#if options}
        <section class="options" transition:fadeBlur>
          <h3>{t("options")}</h3>
          <div class="two">
            {#if base != null && base < 100}
              {#each method.boost as boost, i (boost.id)}
                <Part thing={boost} note={fill(t("boost_each"), percent(boost.chance), num(ownOf(ui.held, boost.id)))}>
                  {#snippet end()}
                    <Small value={pick.boost[i + 1] || 0} max={busy ? 0 : room(boost, i)} onchange={(n) => setBoost(i, n)} label={labelOf(boost, ui.names)} />
                  {/snippet}
                </Part>
              {/each}
            {/if}
            {#each method.protect as protect, i (protect.id)}
              {@const own = ownOf(ui.held, protect.id)}
              <button
                type="button"
                class="choice"
                class:on={pick.protect === i + 1}
                disabled={busy || own < protect.count}
                aria-pressed={pick.protect === i + 1}
                onclick={() => (pick.protect = pick.protect === i + 1 ? 0 : i + 1)}
              >
                <Part thing={protect} note={fill(t(protect.savesUses ? "protect_all" : "protect_tools"), num(own))}>
                  {#snippet end()}<span class="tick"><Icon name="check" size={12} /></span>{/snippet}
                </Part>
              </button>
            {/each}
          </div>
        </section>
      {/if}
    </div>
  </div>
{/key}

<style>
  .detail {
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
  }
  .slide {
    --bleed: calc(2 * var(--u));
    flex-shrink: 0;
    display: flex;
    max-width: calc(100% + 2 * var(--bleed));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: auto;
  }
  .from {
    min-width: 0;
  }
  .from :global(.t-tab),
  .from :global(.t-tabs-pill) {
    height: calc(24 * var(--u));
  }
  .from :global(.t-tab) {
    padding: 0 calc(9 * var(--u));
    font-size: calc(11 * var(--u));
  }
  .scroll {
    --bleed: calc(4 * var(--u));
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  section {
    flex-shrink: 0;
    min-width: 0;
    display: flex;
    flex-direction: column;
  }
  .hero {
    flex: 1 0 auto;
    gap: calc(10 * var(--u));
    padding: calc(12 * var(--u));
  }
  .main {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(12 * var(--u));
    text-align: center;
  }
  .stand {
    position: relative;
    flex: 1;
    width: 100%;
    min-height: calc(120 * var(--u));
    max-height: calc(230 * var(--u));
    display: flex;
    justify-content: center;
  }
  .stand > :global(.ring) {
    position: absolute;
    top: 0;
    height: 100%;
    width: auto;
    aspect-ratio: 1;
  }
  .about {
    min-width: 0;
    width: 100%;
    display: flex;
    flex-direction: column;
  }
  .wide .main {
    flex-direction: row;
    gap: calc(16 * var(--u));
    text-align: left;
  }
  .wide .stand {
    flex: 0 0 calc(126 * var(--u));
    height: calc(126 * var(--u));
  }
  .wide .about {
    flex: 1;
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: 1.25;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  h2 span {
    color: var(--muted);
    font-weight: 500;
  }
  p {
    min-height: calc(17.4 * var(--u));
    margin: calc(3 * var(--u)) 0 0;
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    line-height: 1.45;
    color: var(--muted);
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
  p.success {
    color: var(--ok);
  }
  p.warning {
    color: var(--warn);
  }
  p.error {
    color: var(--red);
  }
  p.info {
    color: var(--text-2);
  }
  p :global(.t-text-swap),
  dd :global(.t-text-swap) {
    display: inline-block;
  }
  dl {
    display: flex;
    justify-content: center;
    margin: calc(10 * var(--u)) 0 0;
  }
  .wide dl {
    justify-content: flex-start;
  }
  dl > div {
    padding: 0 calc(16 * var(--u));
    box-shadow: calc(-1 * var(--u)) 0 0 var(--line-strong);
  }
  dl > div:first-child {
    box-shadow: none;
  }
  .wide dl > div {
    padding: 0 calc(12 * var(--u));
  }
  .wide dl > div:first-child {
    padding-left: 0;
  }
  dt {
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    line-height: 1.3;
    color: var(--muted);
    white-space: nowrap;
  }
  dd {
    margin: calc(1 * var(--u)) 0 0;
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    white-space: nowrap;
  }
  .sure {
    color: var(--ok);
  }
  .warn dd {
    color: var(--warn);
  }
  .also {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(6 * var(--u));
  }
  .wide .also {
    justify-content: flex-start;
  }
  .chip {
    display: inline-flex;
    gap: calc(5 * var(--u));
    padding: calc(3 * var(--u)) calc(9 * var(--u));
    border-radius: calc(6 * var(--u));
    background: rgba(255, 255, 255, 0.04);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    line-height: 1.5;
    color: var(--muted);
    white-space: nowrap;
  }
  .chip b {
    font-weight: 500;
    color: var(--text);
  }
  .takes {
    gap: calc(10 * var(--u));
    padding: calc(9 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
  }
  .line {
    height: calc(30 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }
  .where {
    margin-left: auto;
    flex-shrink: 0;
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  h3 {
    flex-shrink: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .slots {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(8 * var(--u));
  }
  .options {
    gap: calc(7 * var(--u));
  }
  .two {
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
    gap: calc(8 * var(--u));
  }
  .two > :global(:last-child:nth-child(odd)) {
    grid-column: 1 / -1;
  }
  .choice {
    display: block;
    min-width: 0;
    padding: 0;
    border: 0;
    border-radius: calc(9 * var(--u));
    background: none;
    color: inherit;
    text-align: left;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease);
  }
  .choice:disabled {
    opacity: 0.5;
    cursor: default;
  }
  .choice.on {
    background: var(--accent-soft);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .tick {
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    border-radius: calc(6 * var(--u));
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: transparent;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .on .tick {
    background: var(--accent);
    color: #061420;
  }
  .promise {
    flex-shrink: 0;
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
    gap: calc(12 * var(--u));
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
  .promise.due {
    color: var(--ok);
  }
  .track {
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.07);
    overflow: hidden;
  }
  .track i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--ok);
    transform-origin: left;
    transition: transform var(--dur) var(--ease);
  }
  @media (prefers-reduced-motion: reduce) {
    .choice,
    .tick,
    .track i {
      transition: none;
    }
  }
</style>
