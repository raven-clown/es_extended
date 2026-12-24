<script>
  import AppIcon from "../components/AppIcon.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Search from "../components/Search.svelte";
  import { apps, install, openApp, phone, t, uninstall } from "../lib/phone.svelte.js";
  import { isInstalled } from "../lib/rules.js";

  let find = $state("");
  let open = $state(null);
  let asking = $state(false);
  const have = (app) => isInstalled(app, phone.settings);
  const list = $derived(apps().filter((app) => app.id !== "store" && app.id !== "settings"));
  const fresh = $derived(list.filter((app) => !have(app)));
  const star = $derived(fresh[0] || list.find((app) => !app.builtin) || null);
  const found = $derived(find.trim() ? list.filter((app) => `${app.label} ${app.about} ${app.by || ""}`.toLowerCase().includes(find.trim().toLowerCase())) : null);
  const shelves = $derived(phone.cfg.categories.map((name) => ({ name, apps: list.filter((app) => app.category === name) })).filter((s) => s.apps.length));
  const one = $derived(open && apps().find((app) => app.id === open));
  const act = (app) => (have(app) ? openApp(app.id) : install(app));
  const tint = (app) => app?.color || ["#5a6072", "#23262e"];
</script>

{#snippet row(app)}
  <div class="line">
    <button class="what" onclick={() => (open = app.id)}><AppIcon {app} size={60} /><span><b class="cut">{app.label}</b><small>{app.about || (app.by ? t("store_by", app.by) : "")}</small></span></button>
    <button class="get press" class:has={have(app)} onclick={() => act(app)}>{t(have(app) ? "store_open" : "store_get")}</button>
  </div>
{/snippet}

<Page title={t("app_store")}>
  <Search bind:value={find} />
  {#if found}
    {#each found as app (app.id)}{@render row(app)}{:else}<p class="hint">{t("nothing_found")}</p>{/each}
  {:else}
    {#if star}
      <button class="star press" onclick={() => (open = star.id)} style:background="linear-gradient(140deg, {tint(star)[0]}, {tint(star)[1]})">
        <i><AppIcon app={star} size={230} /></i>
        <span><b>{star.label}</b>{star.about}</span>
      </button>
    {:else}<p class="hint">{t("store_none")}</p>{/if}
    {#each shelves as shelf (shelf.name)}
      <h3>{t(`category_${shelf.name}`)}</h3>
      {#each shelf.apps as app (app.id)}{@render row(app)}{/each}
    {/each}
  {/if}
</Page>

{#if one}
  <Page onback={() => (open = null)}>
    {#snippet right()}{#if have(one) && !one.keep}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (asking = true)} aria-label={t("remove")}><Icon name="trash" size={22} /></button>{/if}{/snippet}
    <div class="head">
      <AppIcon app={one} size={118} />
      <span>
        <h2>{one.label}</h2>
        <small>{one.by ? t("store_by", one.by) : one.builtin ? t("store_builtin") : t(`category_${one.category}`)}</small>
        <button class="btn main press" onclick={() => act(one)}>{t(have(one) ? "store_open" : "store_get")}</button>
      </span>
    </div>
    {#if one.about}<p class="about">{one.about}</p>{/if}
  </Page>
{/if}
{#if asking}<Confirm text={t("store_remove")} yes={t("remove")} onyes={() => uninstall(one)} onclose={() => (asking = false)} />{/if}

<style>
  .star {
    position: relative;
    display: block;
    width: 100%;
    height: 236px;
    border-radius: 28px;
    overflow: hidden;
    color: #fff;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.3), 0 22px 34px -24px rgba(0, 0, 0, 0.8);
  }
  .star i {
    position: absolute;
    right: -44px;
    top: -34px;
    transform: rotate(-12deg);
    opacity: 0.96;
  }
  .star span {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    padding: 70px 22px 18px;
    font-size: calc(14.5px * var(--t));
    line-height: 1.45;
    background: linear-gradient(transparent, rgba(6, 8, 13, 0.75) 62%);
  }
  .star b {
    display: block;
    font: 600 calc(25px * var(--t)) / 1.35 var(--head);
  }
  h3 {
    margin: 26px 4px 4px;
    font: 600 calc(20px * var(--t)) / 1.35 var(--head);
  }
  .line {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 11px 4px;
    border-bottom: 1px solid var(--line);
  }
  .what {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: 14px;
  }
  .what span {
    min-width: 0;
  }
  .what b {
    display: block;
    font-weight: 600;
    font-size: calc(16.5px * var(--t));
  }
  .what small {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
    font-size: calc(13.5px * var(--t));
    line-height: 1.4;
    color: var(--tx2);
  }
  .get {
    flex: none;
    min-width: 78px;
    height: 36px;
    padding: 0 15px;
    border-radius: 18px;
    text-align: center;
    font: 600 14.5px var(--head);
    color: #fff;
    background: #0a94ee;
  }
  .get.has {
    color: var(--tx);
    background: var(--card2);
  }
  .head {
    display: flex;
    gap: 20px;
    padding: 12px 6px 20px;
  }
  .head > span {
    flex: 1;
    min-width: 0;
  }
  h2 {
    font: 600 calc(24px * var(--t)) / 1.3 var(--head);
  }
  .head small {
    color: var(--tx2);
  }
  .head .btn {
    min-height: 42px;
    margin-top: 12px;
    padding: 0 26px;
  }
  .about {
    padding: 0 6px;
    white-space: pre-line;
    overflow-wrap: anywhere;
  }
</style>
