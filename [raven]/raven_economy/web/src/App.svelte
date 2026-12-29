<script>
  import { applyLook } from "./lib/look.js";
  import { tick } from "svelte";
  import Icon from "./components/Icon.svelte";
  import SubtleNumber from "./components/SubtleNumber.svelte";
  import Segmented from "./components/Segmented.svelte";
  import { sideways } from "./lib/scroll.js";
  import OfferCard from "./components/OfferCard.svelte";
  import Detail from "./components/Detail.svelte";
  import Voucher from "./components/Voucher.svelte";
  import Guide from "./components/Guide.svelte";
  import PaneHead from "./components/PaneHead.svelte";
  import { ui, t, setView, serverNow } from "./lib/state.svelte.js";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { kindsIn, matches, ticketsFirst, opensOn, accountIcon, toneOf } from "./lib/offers.js";
  import { fill, span, sc, money, moneyFull } from "./lib/format.js";
  import { shuffle, tileIn, tileOut, fadeBlur, remember, cssMs } from "./lib/motion.js";
  import { mockSetup, mockViews, mockGuide, mockTrade } from "./lib/mock.js";

  const TAB_ICONS = { all: "grid", sell: "sell", buy: "cart", trade: "swap", mission: "mission" };
  const REFRESH_RETRY = [2000, 4000, 8000];

  let frame = $state();
  let grid = $state();
  let tab = $state("all");
  let query = $state({ shop: "", guide: "" });
  let selectedId = $state(null);
  let clock = $state(serverNow());
  let closeTimer = 0;
  let resetting = $state(false);

  const voucher = $derived(ui.mode === "shop" && ui.tickets);
  const offers = $derived(voucher ? ticketsFirst(ui.view?.offers ?? []) : ui.view?.offers ?? []);
  const kinds = $derived(kindsIn(offers));
  const tabs = $derived([
    { name: "all", label: t("all"), icon: TAB_ICONS.all, count: offers.length },
    ...kinds.map((k) => ({ name: k, label: t(k), icon: TAB_ICONS[k], count: offers.filter((o) => o.kind === k).length })),
  ]);
  const visible = $derived(offers.filter((o) => (tab === "all" || o.kind === tab) && matches(o, query.shop, ui.view, t("tickets"))));
  const selected = $derived(offers.find((o) => o.id === selectedId) ?? null);
  const balances = $derived(Object.entries(ui.view?.accounts ?? {}));
  const rotates = $derived(ui.shop?.rotates ? fill(t("resets"), span(ui.shop.rotates - clock, t)) : "");
  const guide = $derived(ui.mode === "guide");
  const title = $derived(sc(ui.shop?.label ?? ""));
  const subtitle = $derived(ui.shop?.description ?? "");
  const headIcon = $derived(ui.shop?.icon ?? "cart");
  const searching = $derived(query[ui.mode].trim().length > 0);

  $effect(() => {
    if (tab !== "all" && !kinds.includes(tab)) tab = "all";
  });

  $effect(() => {
    if (ui.loading) return;
    if (selected && (voucher || visible.includes(selected))) return;
    selectedId = opensOn(visible, ui.view, voucher)?.id ?? null;
  });

  $effect.pre(() => {
    visible.length;
    for (const o of visible) o.id;
    remember(grid);
  });

  $effect(() => {
    if (!ui.shown || !ui.shop?.rotates) return;
    clock = serverNow();
    const id = setInterval(() => (clock = serverNow()), 1000);
    return () => clearInterval(id);
  });

  $effect(() => {
    const v = ui.view;
    if (!ui.shown || ui.mode !== "shop" || !v) return;
    const now = serverNow();
    let next = Infinity;
    for (const at of [v.shop?.rotates, ...(v.offers ?? []).map((o) => o.reset)]) {
      if (at && at > now && at < next) next = at;
    }
    if (next === Infinity) return;
    let alive = true;
    let id = 0;
    const attempt = async (n) => {
      const res = await fetchNui("refresh");
      if (!alive) return;
      if (res?.ok && res.view) return setView(res.view);
      if (n < REFRESH_RETRY.length) id = setTimeout(() => attempt(n + 1), REFRESH_RETRY[n]);
    };
    id = setTimeout(() => attempt(0), Math.min((next - now) * 1000 + 1000, 2147483647));
    return () => {
      alive = false;
      clearTimeout(id);
    };
  });

  async function show() {
    clearTimeout(closeTimer);
    const fresh = !ui.shown || ui.closing;
    ui.closing = false;
    if (!fresh) return;
    ui.visible = false;
    ui.shown = true;
    await tick();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function close(tell = true) {
    if (ui.closing || !ui.shown) return;
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.shown = false;
      ui.closing = false;
      if (tell) fetchNui("close");
    }, cssMs("--modal-close-dur", 150));
  }

  async function open(shop) {
    const replay = ui.shown && !ui.closing && !ui.loading;
    if (replay) resetting = true;
    ui.mode = "shop";
    ui.shop = shop;
    ui.tickets = !!shop.tickets;
    ui.view = null;
    ui.loading = true;
    tab = "all";
    query.shop = "";
    selectedId = null;
    show();
    if (!replay) return;
    await tick();
    void frame?.offsetWidth;
    resetting = false;
  }

  function openGuide(data) {
    ui.guide = data;
    ui.mode = "guide";
    query.guide = "";
    show();
  }

  async function trade(offerId, times) {
    const shopId = ui.shop?.id;
    let res;
    if (inGame) {
      res = await fetchNui("trade", { offer: offerId, times });
    } else {
      await new Promise((r) => setTimeout(r, 450));
      res = mockTrade(ui.view, offerId, times);
    }
    // The player can be in another shop by now
    if (ui.shop?.id !== shopId || ui.loading) return null;
    if (res?.view) setView(res.view);
    return res;
  }

  function waypoint(coords) {
    if (coords) fetchNui("waypoint", coords);
  }

  $effect(() =>
    onNuiMessage((msg) => {
      if (msg.action === "setup") {
        applyLook(msg.look);
        if (msg.locale) ui.locale = { ...ui.locale, ...msg.locale };
        if (msg.accounts) ui.accounts = msg.accounts;
        if (typeof msg.images === "string") ui.images = msg.images;
      } else if (msg.action === "open") {
        open(msg.shop);
      } else if (msg.action === "view") {
        setView(msg.view);
      } else if (msg.action === "guide") {
        openGuide(msg.guide);
      } else if (msg.action === "close") {
        close(false);
      }
    })
  );

  function onkey(e) {
    if (e.key === "Escape" && ui.shown) close();
  }

  function mock(name) {
    if (name === "guide") return openGuide(mockGuide);
    const v = mockViews[name];
    open(v.shop);
    setTimeout(() => setView(JSON.parse(JSON.stringify(v))), 700);
  }

  if (!inGame) {
    ui.accounts = mockSetup.accounts;
    ui.images = mockSetup.images;
    mock(new URLSearchParams(location.search).get("shop") || "seafood");
  }
</script>

<svelte:window onkeydown={onkey} />

{#if ui.shown}
  <div class="scrim t-scrim" class:is-open={ui.visible} class:is-closing={ui.closing}><i class="r-shards"></i></div>
{/if}

{#if ui.shown && voucher}
  <div class="stage">
    <Voucher
      offer={selected}
      {offers}
      {visible}
      {title}
      {subtitle}
      {rotates}
      {resetting}
      bind:query={query.shop}
      bind:frame
      bind:roll={grid}
      onpick={(id) => (selectedId = id)}
      onclose={() => close()}
      ontrade={trade}
    />
  </div>
{:else if ui.shown}
  <div class="stage">
    <div class="frame r-win r-lit t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
      <div class="toolbar">
        <div class="lead t-page-slide" data-page={guide ? 2 : 1}>
          <div class="t-page lead-page" data-page-id="1" inert={guide} use:sideways>
            <div class="t-skel tabs-skel" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
              <div class="t-skel-skeleton is-pulsing">
                <div class="sk-tabs"><span class="sk sk-tab"></span><span class="sk sk-tab"></span><span class="sk sk-tab"></span></div>
              </div>
              <div class="t-skel-content">
                <Segmented items={tabs} value={tab} onchange={(v) => (tab = v)} />
              </div>
            </div>
          </div>
          <div class="t-page lead-page hint" data-page-id="2" inert={!guide}>
            <Icon name="info" size={14} /><span>{t("guide_hint")}</span>
          </div>
        </div>
        {#if rotates && !guide}
          <span class="rotates" transition:fadeBlur><Icon name="clock" size={12} /><span>{rotates}</span></span>
        {/if}
        <label class="search" class:filled={searching}>
          <Icon name="search" size={15} />
          <input type="text" placeholder={t("search")} bind:value={query[ui.mode]} spellcheck="false" />
          {#if searching}
            <button type="button" class="clear" transition:fadeBlur onclick={() => (query[ui.mode] = "")} aria-label="Clear"><Icon name="x" size={12} /></button>
          {/if}
        </label>
        <button type="button" class="r-pill close" onclick={() => close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={15} /></button>
      </div>

      <div class="pages t-page-slide" data-page={guide ? 2 : 1}>
        <div class="t-page" data-page-id="1" inert={guide}>
          <div class="body">
            <section class="pane r-well offers">
              <PaneHead icon={headIcon} title={title} name={subtitle}>
                <div class="t-skel money-skel" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
                  <div class="t-skel-skeleton is-pulsing">
                    <span class="sk sk-money"></span>
                    <span class="sk sk-money"></span>
                  </div>
                  <div class="t-skel-content">
                    {#each balances as [name, value] (name)}
                      <span class="money tone-{toneOf({ t: 'account', name })}" title="{ui.accounts[name]?.label ?? name}: {moneyFull(value)}" transition:fadeBlur>
                        <Icon name={accountIcon(name, ui.accounts)} size={14} />
                        <SubtleNumber {value} format={money} />
                      </span>
                    {/each}
                  </div>
                </div>
              </PaneHead>
              <div class="t-skel skel-wrap" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
                <div class="t-skel-skeleton is-pulsing">
                  <div class="grid">
                    {#each Array(10) as _, i (i)}
                      <div class="sk-tile"><span class="sk sk-chip"></span><span class="sk sk-art"></span><span class="sk sk-line"></span><span class="sk sk-price"></span></div>
                    {/each}
                  </div>
                </div>
                <div class="t-skel-content">
                  <div class="scroll">
                    <div class="grid" bind:this={grid}>
                      {#each visible as offer (offer.id)}
                        <div class="cell" animate:shuffle out:tileOut>
                          <div class="enter" in:tileIn>
                            <OfferCard {offer} selected={offer.id === selectedId} onpick={(id) => (selectedId = id)} />
                          </div>
                        </div>
                      {/each}
                    </div>
                    {#if !ui.loading && visible.length === 0}
                      <div class="empty" transition:fadeBlur>
                        <span class="ic"><Icon name="search" size={22} /></span>
                        <b>{t("empty")}</b>
                      </div>
                    {/if}
                  </div>
                </div>
              </div>
            </section>

            <section class="pane r-well side">
              <div class="t-skel skel-wrap" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
                <div class="t-skel-skeleton is-pulsing">
                  <div class="sk-detail">
                    <span class="sk sk-bar"></span>
                    <div class="sk-head"><span class="sk sk-pic"></span><span class="sk-lines"><span class="sk sk-line w40"></span><span class="sk sk-line w70"></span></span></div>
                    <span class="sk sk-row"></span>
                    <span class="sk sk-row"></span>
                    <span class="sk sk-row"></span>
                    <span class="sk sk-btn"></span>
                  </div>
                </div>
                <div class="t-skel-content">
                  <Detail offer={selected} ontrade={trade} />
                </div>
              </div>
            </section>
          </div>
        </div>

        <div class="t-page" data-page-id="2" inert={!guide}>
          <section class="pane r-well guide-pane">
            <PaneHead icon="map" title={t("guide")} />
            <Guide query={query.guide} onwaypoint={waypoint} />
          </section>
        </div>
      </div>
    </div>
  </div>
{/if}

{#if !inGame}
  <div class="devbar">
    {#each ["seafood", "corner", "harbor", "fence", "yard", "guide"] as name (name)}
      <button type="button" onclick={() => mock(name)}>{name}</button>
    {/each}
    <button type="button" onclick={() => (ui.shown && !ui.closing ? close(false) : mock("seafood"))}>toggle</button>
  </div>
{/if}
