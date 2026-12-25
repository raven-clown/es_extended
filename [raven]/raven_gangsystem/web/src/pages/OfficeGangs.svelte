<script>
  import { onMount } from "svelte";
  import Asks from "../components/Asks.svelte";
  import Badge from "../components/Badge.svelte";
  import Cars from "../components/Cars.svelte";
  import Deeds from "../components/Deeds.svelte";
  import Icon from "../components/Icon.svelte";
  import Marks from "../components/Marks.svelte";
  import Members from "../components/Members.svelte";
  import Rate from "../components/Rate.svelte";
  import Search from "../components/Search.svelte";
  import Stay from "../components/Stay.svelte";
  import Tabs from "../components/Tabs.svelte";
  import Vaults from "../components/Vaults.svelte";
  import { app } from "../lib/store.svelte.js";
  import { canEdit, fill, hasCars, hasVault, matches, office, officeActions, toneOf, typeOf } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  let { shown = true } = $props();

  const MOST = 60;
  const t = $derived(app.t);
  let query = $state("");
  let tab = $state("members");
  let gone = $state.raw([]);

  const may = (right) => !app.viewOnly && office(app.config, app.council, right);
  // The field that waits, or how many do
  const asked = (g) => {
    const names = Object.keys(g.asks);
    return names.length === 1 ? t[`field_${names[0]}`] : fill(t.ask_count, { count: names.length });
  };
  const all = $derived(app.board ? [...app.board.rows.values()].sort((a, b) => !!b.asks - !!a.asks || a.name.localeCompare(b.name)) : []);
  const found = $derived(all.filter((g) => matches(query, g.name, g.tag)));
  const lost = $derived(gone.filter((g) => matches(query, g.name, g.tag)));
  const view = $derived(app.office);
  const gang = $derived(view?.gang);
  const tabs = $derived(gang ? ["members", ...(hasCars(app.config, gang) ? ["cars"] : []), ...(hasVault(app.config, gang) ? ["vault"] : []), ...(app.on("history", gang) ? ["history"] : [])] : []);
  const at = $derived(tabs.includes(tab) ? tab : "members");

  onMount(() => app.readBoard());

  // Read again when a gang was disbanded or came back
  $effect(() => {
    app.turn;
    app.board?.rows.size;
    if (shown) app.look("gone").then((rows) => (gone = rows || gone));
  });

  async function locked(lostOne) {
    const answer = await app.look("cars", lostOne.id);
    const cars = (answer?.rows || []).filter((car) => car.locked);
    if (cars.length > 0) app.ask({ kind: "car_unlock", gang: lostOne, cars });
  }

  async function pick(id) {
    if (id === gang?.id) return;
    app.sound();
    const answer = await app.look("office", id);
    if (answer) app.office = answer;
  }

  async function restore(id) {
    if (await app.act("o_restore", id)) app.turn++;
  }
</script>

<div class="page under">
  <aside class="rail">
    <Search bind:value={query} hint={t.search_board} />
    <div class="scroll">
      {#each found.slice(0, MOST) as g (g.id)}
        <button type="button" class="gang" class:chosen={g.id === gang?.id} onclick={() => pick(g.id)}>
          <Badge gang={g} size={46} />
          <span class="cut"><strong class="cut">{g.name}</strong><small class="cut">{fill(t.type_tier, { type: typeOf(app.config, g.type).label, tier: g.tier })}</small></span>
          {#if g.asks}<span class="mark accent">{asked(g)}</span>{:else}<span class="muted">{g.count}</span>{/if}
        </button>
      {:else}
        <p class="empty">{app.board ? t.board_empty : t.loading}</p>
      {/each}
      {#if lost.length > 0}
        <div class="group-name">{t.gone_title}</div>
        {#each lost as g (g.id)}
          <div class="gang">
            <Badge gang={g} size={46} />
            <span class="cut"><strong class="cut">{g.name}</strong><small class="cut">{fill(t.gone_until, { date: app.dates.day(g.till) })}</small></span>
            {#if may("restore")}<button type="button" class="btn slim" disabled={app.busy} onclick={() => restore(g.id)}>{t.restore}</button>{/if}
          </div>
          {#if g.cars && app.admin && !app.viewOnly}
            <button type="button" class="held" onclick={() => locked(g)}><Icon name="lock" />{fill(t.car_unlock_count, { count: g.cars })}</button>
          {/if}
        {/each}
      {/if}
    </div>
    {#if may("create")}
      <button type="button" class="btn main-one" onclick={() => app.ask({ kind: "create", office: true })}><Icon name="plus" />{t.found}</button>
    {/if}
  </aside>
  {#if view}
    {#key gang.id}
      <section class="main" style="--tone:{toneOf(gang.color)}" in:rise={{ y: 0 }}>
        <div class="title">
          <Badge {gang} size={72} />
          <div class="cut">
            <h2 class="cut">{gang.name}</h2>
            <div class="muted">{fill(t.type_tier, { type: typeOf(app.config, gang.type).label, tier: gang.tier })}, {fill(t.count_of, { count: gang.main, most: gang.most })}</div>
          </div>
          <Marks {gang} />
          <Rate {gang} slim />
          <div class="right">
            {#if may("add")}<button type="button" class="btn slim" onclick={() => app.ask({ kind: "add", gang })}><Icon name="plus" />{t.add}</button>{/if}
            {#if !app.viewOnly && canEdit(app.config, gang, app.council)}<button type="button" class="btn slim" onclick={() => app.ask({ kind: "edit", gang, office: true })}><Icon name="pen" />{t.change}</button>{/if}
            {#if may("protect") && app.on("protect", gang)}<button type="button" class="btn slim" onclick={() => app.ask({ kind: "protect", gang })}><Icon name="guard" />{t.protect}</button>{/if}
            {#if may("disband")}<button type="button" class="btn slim bad" onclick={() => app.ask({ kind: "disband", gang, prefix: "o_" })}>{t.disband}</button>{/if}
          </div>
        </div>
        {#if gang.asks}<Asks {gang} may={(field) => may("ask") || (field === "logo" && may("logo"))} />{/if}
        {#if tabs.length > 1 || gang.notice}
          <div class="bar">
            <Tabs items={tabs.map((id) => ({ id, label: t[`tab_${id}`] }))} value={at} onchange={(id) => (tab = id)} />
            {#if gang.notice && at === "members"}
              <span class="muted cut" title={gang.notice.text}>{t.notice}: {gang.notice.text}</span>
              {#if may("edit")}<div class="right"><button type="button" class="btn slim" disabled={app.busy} onclick={() => app.act("o_notice", gang.id)}>{t.notice_remove}</button></div>{/if}
            {/if}
          </div>
        {/if}
        <Stay ids={tabs} {at}>
          {#snippet page(id, open)}
            {#if id === "history"}
              <Deeds {gang} shown={shown && open} />
            {:else if id === "cars"}
              <Cars {view} office shown={shown && open} />
            {:else if id === "vault"}
              <Vaults {view} office shown={shown && open} />
            {:else}
              <Members {view} office actions={(m) => officeActions(app.config, app.council, gang, m)} />
            {/if}
          {/snippet}
        </Stay>
      </section>
    {/key}
  {:else}
    <p class="alone muted">{t.pick_gang}</p>
  {/if}
</div>

<style>
  .held {
    display: flex;
    align-items: center;
    gap: 0.8rem;
    margin: 0 1rem 0.8rem 6.8rem;
    color: var(--text-2);
    font-size: 1.45rem;
  }

  .held:hover {
    color: var(--text);
  }
</style>
