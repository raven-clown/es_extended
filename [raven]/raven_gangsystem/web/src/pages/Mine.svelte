<script>
  import Alone from "./Alone.svelte";
  import Badge from "../components/Badge.svelte";
  import Cars from "../components/Cars.svelte";
  import Deeds from "../components/Deeds.svelte";
  import Icon from "../components/Icon.svelte";
  import Marks from "../components/Marks.svelte";
  import Members from "../components/Members.svelte";
  import Rate from "../components/Rate.svelte";
  import Ranks from "../components/Ranks.svelte";
  import Shop from "../components/Shop.svelte";
  import Stay from "../components/Stay.svelte";
  import Tabs from "../components/Tabs.svelte";
  import Tune from "../components/Tune.svelte";
  import Vaults from "../components/Vaults.svelte";
  import Welfare from "../components/Welfare.svelte";
  import { app } from "../lib/store.svelte.js";
  import { canEdit, fill, has, memberActions, tabsOf, toneOf, typeOf } from "../lib/logic.js";

  let { shown = true } = $props();

  const t = $derived(app.t);
  const view = $derived(app.own);
  const gang = $derived(view?.gang);
  const may = (right) => !app.viewOnly && has(app.config, view.me.mask, right);
  const leads = $derived(view?.me.rank === 1 && !view.me.reserve);

  let tab = $state("members");
  const tabs = $derived(view ? tabsOf(app.config, gang, view.me, app.away) : []);
  const at = $derived(tabs.includes(tab) ? tab : "members");

  const invite = $derived(view && app.config.invite && app.on("invite", gang) && may("invite"));
  const write = $derived(view && app.on("notice", gang) && may("notice"));
  const edit = $derived(view && may("edit") && canEdit(app.config, gang));
  const leave = $derived(view && !app.viewOnly && !leads && app.on("leave", gang));
  const disband = $derived(view && !app.viewOnly && leads && app.on("disband", gang));

  function turn(id) {
    app.sound();
    tab = id;
  }
</script>

{#snippet notice()}
  <div class="scroll wrap">{gang.notice.text}</div>
  <small>{gang.notice.by} {app.dates.stamp(gang.notice.at)}</small>
{/snippet}

{#if view}
  <div class="page" style="--tone:{toneOf(gang.color)}">
    <aside class="side">
      {#if app.gangs.length > 1}
        <Tabs items={app.gangs.map((g) => ({ id: g.id, label: g.name }))} value={gang.id} onchange={(id) => app.reload(id)} />
      {/if}
      <Badge {gang} size={168} lift />
      <h2>{gang.name}</h2>
      <div class="soft">{fill(t.type_tier, { type: typeOf(app.config, gang.type).label, tier: gang.tier })}</div>
      <div class="soft">{fill(t.online_of, { on: view.members.filter((m) => m.on).length, count: gang.count, most: gang.most + gang.spares })}</div>
      <Marks {gang} />
      {#if gang.asks}<div class="marks"><span class="mark accent">{t.ask_mark}</span></div>{/if}
      <Rate {gang} />
      {#if gang.radio && app.on("radio", gang)}{#key gang.id}<Tune {gang} />{/key}{/if}
      {#if gang.notice && write}
        <button type="button" class="box" onclick={() => app.ask({ kind: "notice", gang })}>{@render notice()}</button>
      {:else if gang.notice}
        <div class="box">{@render notice()}</div>
      {:else if write}
        <button type="button" class="box soft" onclick={() => app.ask({ kind: "notice", gang })}>{t.notice_write}</button>
      {/if}
      {#if edit || leave || disband}
        <div class="stack bottom">
          {#if edit}<button type="button" class="btn" onclick={() => app.ask({ kind: "edit", gang })}><Icon name="pen" />{t.edit}</button>{/if}
          {#if leave}<button type="button" class="btn" onclick={() => app.ask({ kind: "leave", gang })}><Icon name="door" />{t.leave}</button>{/if}
          {#if disband}<button type="button" class="btn bad" onclick={() => app.ask({ kind: "disband", gang, prefix: "" })}>{t.disband}</button>{/if}
        </div>
      {/if}
    </aside>
    <section class="main">
      {#if tabs.length > 1 || invite}
        <div class="bar">
          <Tabs items={tabs.map((id) => ({ id, label: t[`tab_${id}`] }))} value={at} onchange={turn} look="plain" />
          {#if invite}
            <div class="right"><button type="button" class="btn main-one" onclick={() => app.ask({ kind: "invite", gang })}><Icon name="plus" />{t.invite}</button></div>
          {/if}
        </div>
      {/if}
      {#key gang.id}
        <Stay ids={tabs} {at}>
          {#snippet page(id, open)}
            {#if id === "history"}
              <Deeds {gang} shown={shown && open} />
            {:else if id === "cars"}
              <Cars {view} shown={shown && open} />
            {:else if id === "vault"}
              <Vaults {view} shown={shown && open} />
            {:else if id === "shop" || id === "tickets"}
              <Shop {view} shown={shown && open} />
            {:else if id === "welfare"}
              <Welfare {view} shown={shown && open} />
            {:else if id === "ranks"}
              <Ranks {gang} />
            {:else}
              <Members {view} actions={(m) => memberActions(app.config, gang, view.me, m)} />
            {/if}
          {/snippet}
        </Stay>
      {/key}
    </section>
  </div>
{:else}
  <Alone />
{/if}
