<script>
  import { flip } from "svelte/animate";
  import Icon from "./components/Icon.svelte";
  import Num from "./components/Num.svelte";
  import Tabs from "./components/Tabs.svelte";
  import OfferCard from "./components/OfferCard.svelte";
  import Detail from "./components/Detail.svelte";
  import Guide from "./components/Guide.svelte";
  import { ui, t, setView, serverNow } from "./lib/state.svelte.js";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { kindsIn, matches, stateOf, accountIcon } from "./lib/offers.js";
  import { fill, span } from "./lib/format.js";
  import { ease, ms, rise, fade, DUR } from "./lib/motion.js";
  import { mockSetup, mockViews, mockGuide, mockTrade } from "./lib/mock.js";

  const TAB_ICONS = { all: "grid", sell: "tag", buy: "cart", trade: "swap", mission: "mission" };

  let tab = $state("all");
  let query = $state("");
  let selectedId = $state(null);
  let clock = $state(serverNow());

  const offers = $derived(ui.view?.offers ?? []);
  const kinds = $derived(kindsIn(offers));
  const tabs = $derived([
    { value: "all", label: t("all"), icon: TAB_ICONS.all, count: offers.length },
    ...kinds.map((k) => ({ value: k, label: t(k), icon: TAB_ICONS[k], count: offers.filter((o) => o.kind === k).length })),
  ]);
  const visible = $derived(offers.filter((o) => (tab === "all" || o.kind === tab) && matches(o, query, ui.view)));
  const selected = $derived(offers.find((o) => o.id === selectedId) ?? null);
  const balances = $derived(Object.entries(ui.view?.accounts ?? {}));
  const rotates = $derived(ui.shop?.rotates ? fill(t("resets"), span(ui.shop.rotates - clock)) : "");
  const title = $derived(ui.mode === "guide" ? t("guide") : ui.shop?.label ?? "");
  const subtitle = $derived(ui.mode === "guide" ? t("guide_hint") : ui.shop?.description ?? "");
  const headIcon = $derived(ui.mode === "guide" ? "map" : ui.shop?.icon ?? "cart");

  $effect(() => {
    if (tab !== "all" && !kinds.includes(tab)) tab = "all";
  });

  $effect(() => {
    if (ui.loading) return;
    if (selected && visible.includes(selected)) return;
    const first = visible.find((o) => stateOf(o, ui.view) === "ok") ?? visible[0];
    selectedId = first ? first.id : null;
  });

  $effect(() => {
    if (!ui.shown || !ui.shop?.rotates) return;
    clock = serverNow();
    const id = setInterval(() => (clock = serverNow()), 1000);
    return () => clearInterval(id);
  });

  function open(shop) {
    ui.mode = "shop";
    ui.shop = shop;
    ui.view = null;
    ui.loading = true;
    tab = "all";
    query = "";
    selectedId = null;
    ui.shown = true;
  }

  function close(tell = true) {
    if (!ui.shown) return;
    ui.shown = false;
    if (tell) fetchNui("close");
  }

  async function trade(offerId, times) {
    let res;
    if (inGame) {
      res = await fetchNui("trade", { offer: offerId, times });
    } else {
      await new Promise((r) => setTimeout(r, 450));
      res = mockTrade(ui.view, offerId, times);
    }
    if (res?.view) setView(res.view);
    return res;
  }

  function waypoint(coords) {
    if (coords) fetchNui("waypoint", coords);
  }

  $effect(() =>
    onNuiMessage((msg) => {
      if (msg.action === "setup") {
        if (msg.locale) ui.locale = { ...ui.locale, ...msg.locale };
        if (msg.accounts) ui.accounts = msg.accounts;
        if (typeof msg.images === "string") ui.images = msg.images;
      } else if (msg.action === "open") {
        open(msg.shop);
      } else if (msg.action === "view") {
        setView(msg.view);
      } else if (msg.action === "guide") {
        ui.guide = msg.guide;
        ui.mode = "guide";
        ui.shown = true;
      } else if (msg.action === "close") {
        close(false);
      }
    })
  );

  function onkey(e) {
    if (e.key === "Escape" && ui.shown) close();
  }

  function mock(name) {
    if (name === "guide") {
      ui.guide = mockGuide;
      ui.mode = "guide";
      ui.shown = true;
      return;
    }
    const v = mockViews[name];
    open(v.shop);
    setTimeout(() => setView(JSON.parse(JSON.stringify(v))), 700);
  }

  if (!inGame) {
    ui.accounts = mockSetup.accounts;
    ui.images = mockSetup.images;
    mock("seafood");
  }
</script>

<svelte:window onkeydown={onkey} />

<div class="wrap" class:shown={ui.shown}>
  <div class="stage">
    <div class="panel">
      <header class="head">
        <span class="logo"><Icon name={headIcon} size={22} /></span>
        <div class="title">
          {#key title}
            <h1 in:rise={{ y: 4, blur: 2, duration: DUR.base }}>{title}</h1>
          {/key}
          <p class:hide={!subtitle}>{subtitle}</p>
        </div>
        <div class="balances" class:hide={ui.mode !== "shop"}>
          {#each balances as [name, value] (name)}
            <span class="balance" class:dirty={name === "black_money"} in:rise={{ y: 4, blur: 2 }}>
              <Icon name={accountIcon(name, ui.accounts)} size={15} />
              <span class="balance-label">{ui.accounts[name]?.label ?? name}</span>
              <strong><Num {value} /></strong>
            </span>
          {/each}
        </div>
        <button type="button" class="close" onclick={() => close()} aria-label={t("close")}><Icon name="x" size={16} stroke={2.2} /></button>
      </header>

      <div class="pages">
        <section class="page" class:active={ui.mode === "shop"} aria-hidden={ui.mode !== "shop"}>
          <div class="toolbar">
            <Tabs options={tabs} bind:value={tab} />
            {#if rotates}
              <span class="rotates"><Icon name="clock" size={13} />{rotates}</span>
            {/if}
            <label class="search">
              <Icon name="search" size={14} />
              <input placeholder={t("search")} bind:value={query} />
            </label>
          </div>
          <div class="body">
            <div class="grid-wrap">
              {#if ui.loading}
                <div class="grid skeleton" out:fade={{ duration: DUR.base }}>
                  {#each Array(6) as _, i (i)}
                    <div class="card ghost-card"><span class="sk sk-img"></span><span class="sk sk-line"></span><span class="sk sk-line short"></span></div>
                  {/each}
                </div>
              {:else}
                <div class="grid">
                  {#each visible as offer, i (offer.id)}
                    <div class="cell" animate:flip={{ duration: ms(DUR.slow), easing: ease }} in:rise={{ y: 6, blur: 3, scale: 0.98, delay: Math.min(i, 8) * 25 }} out:fade={{ duration: DUR.press }}>
                      <OfferCard {offer} selected={offer.id === selectedId} onpick={(id) => (selectedId = id)} />
                    </div>
                  {/each}
                </div>
                {#if visible.length === 0}
                  <div class="empty" in:fade>{t("empty")}</div>
                {/if}
              {/if}
            </div>
            {#if ui.loading}
              <aside class="detail"><div class="detail-skeleton"><span class="sk sk-hero"></span><span class="sk sk-line"></span><span class="sk sk-block"></span><span class="sk sk-block"></span></div></aside>
            {:else}
              <Detail offer={selected} ontrade={trade} />
            {/if}
          </div>
        </section>

        <section class="page" class:active={ui.mode === "guide"} aria-hidden={ui.mode !== "guide"}>
          <Guide onwaypoint={waypoint} />
        </section>
      </div>
    </div>
  </div>
</div>

{#if !inGame}
  <div class="devbar">
    {#each ["seafood", "corner", "harbor", "fence", "guide"] as name (name)}
      <button type="button" onclick={() => mock(name)}>{name}</button>
    {/each}
    <button type="button" onclick={() => (ui.shown = !ui.shown)}>toggle</button>
  </div>
{/if}
