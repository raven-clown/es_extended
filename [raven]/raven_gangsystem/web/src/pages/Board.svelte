<script>
  import { onMount } from "svelte";
  import Badge from "../components/Badge.svelte";
  import Marks from "../components/Marks.svelte";
  import Rate from "../components/Rate.svelte";
  import Search from "../components/Search.svelte";
  import Tabs from "../components/Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { boardOf, fill, office, rateOf, tierOf, toneOf, typeOf } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  const t = $derived(app.t);
  let query = $state("");
  let chosen = $state(null);
  let sort = $state("name");
  let type = $state(app.own?.gang.type || app.config.types[0].name);

  onMount(() => app.readBoard());

  const all = $derived(app.board ? [...app.board.rows.values()] : []);
  const types = $derived(app.config.types.filter((k) => k.name === type || all.some((g) => g.type === k.name)));
  const groups = $derived(boardOf(app.config, all, type, query, sort));
  const gang = $derived(app.board?.rows.get(chosen) || null);
  const own = $derived(new Set(app.gangs.length > 0 ? app.gangs.map((g) => g.id) : app.own ? [app.own.gang.id] : []));
  const looks = $derived(app.config.features.council && office(app.config, app.council, "see"));

  function pick(id) {
    app.sound();
    chosen = chosen === id ? null : id;
  }

  function turn(id) {
    app.sound();
    type = id;
    chosen = null;
  }

  function order(id) {
    app.sound();
    sort = id;
  }

  async function look() {
    app.sound();
    const view = await app.look("office", gang.id);
    if (!view) return;
    app.office = view;
    app.desk = "gangs";
    app.page = "council";
  }
</script>

<section class="main">
  <div class="bar">
    <Tabs items={types.map((k) => ({ id: k.name, label: k.label }))} value={type} onchange={turn} />
    <div class="right">
      {#if app.on("winrate")}<Tabs items={[{ id: "name", label: t.sort_name }, { id: "rate", label: t.sort_rate }]} value={sort} onchange={order} />{/if}
      <Search bind:value={query} hint={t.search_board} />
    </div>
  </div>
  <div class="scroll lines">
    {#each groups as group (group.tier)}
      <div class="tier">
        <h3 class:long={group.tier.length > 2} style={group.color ? `color:${group.color}` : ""}>{group.tier}</h3>
        <div class="cards">
          {#each group.rows as g (g.id)}
            {@const rate = rateOf(app.config, g.record)}
            <button type="button" class="card" class:chosen={g.id === chosen} style="--tone:{toneOf(g.color)}" onclick={() => pick(g.id)}>
              <Badge gang={g} size={64} />
              <div class="grow">
                <strong class="cut">{g.name}</strong>
                <div class="muted cut">{fill(t.count_of, { count: g.count, most: g.most + g.spares })}{#if rate !== null}<span class="won">{fill(t.rate_card || "{rate}%", { rate })}</span>{/if}</div>
                <Marks gang={{ marks: g.marks, protect: g.protect }} mine={own.has(g.id)} />
              </div>
            </button>
          {/each}
        </div>
      </div>
    {:else}
      <p class="empty">{app.board ? t.board_empty : t.loading}</p>
    {/each}
  </div>
</section>
{#if gang}
  {#key gang.id}
    <aside class="side right" style="--tone:{toneOf(gang.color)}" in:rise={{ y: 0 }}>
      <Badge {gang} size={150} lift />
      <h2>{gang.name}</h2>
      <div class="soft">{fill(t.type_tier, { type: typeOf(app.config, gang.type).label, tier: tierOf(typeOf(app.config, gang.type), gang.tier).name })}</div>
      <Marks {gang} mine={own.has(gang.id)} />
      <Rate {gang} />
      <div class="box facts">
        <div><span>{t.field_tag}</span><span>{gang.tag}</span></div>
        <div><span>{t.board_members}</span><span>{fill(t.count_of, { count: gang.count, most: gang.most + gang.spares })}</span></div>
        <div><span>{t.board_created}</span><span>{app.dates.full(gang.created)}</span></div>
        {#if gang.protect}<div><span>{t.board_protected}</span><span>{app.dates.full(gang.protect)}</span></div>{/if}
      </div>
      {#if looks}
        <div class="stack bottom"><button type="button" class="btn" onclick={look}>{t.manage}</button></div>
      {/if}
    </aside>
  {/key}
{/if}
