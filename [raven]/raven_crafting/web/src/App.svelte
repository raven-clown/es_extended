<script>
  import { tick as paint } from "svelte";
  import Actions from "./components/Actions.svelte";
  import Detail from "./components/Detail.svelte";
  import Icon from "./components/Icon.svelte";
  import Mark from "./components/Mark.svelte";
  import RecipeCard from "./components/RecipeCard.svelte";
  import RecipeTile from "./components/RecipeTile.svelte";
  import Segmented from "./components/Segmented.svelte";
  import Side from "./components/Side.svelte";
  import Stage from "./components/Stage.svelte";
  import { applyLook } from "./lib/look.js";
  import { mockRun, mockTables } from "./lib/mock.js";
  import { cssMs, fadeBlur, remember, shuffle, tileIn, tileOut } from "./lib/motion.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { more, sideways } from "./lib/scroll.js";
  import { bestOf, layoutOf, list, matches, openTo, planOf, vaultsOf } from "./lib/rules.js";
  import { calm, ctx, ended, load, made, refused, round, say, started, stored, t, tick, ui, wait, warn } from "./lib/state.svelte.js";
  import { fill } from "./lib/format.js";

  let frame = $state();
  let grid = $state();
  let input = $state();
  let tab = $state("all");
  let query = $state("");
  let onlyReady = $state(false);
  let pick = $state({ recipe: 0, method: 1, count: 1, boost: {}, protect: 0 });
  let closeTimer = 0;
  let stopMock = null;

  const hide = $derived(ui.table?.hide ?? {});
  const recipes = $derived(list(ui.table?.recipes).filter((r) => !hide.locked || openTo(r, ui.state)));
  const states = $derived(new Map(recipes.map((r) => [r.index, bestOf(r, ctx())])));
  const readyCount = $derived([...states.values()].filter((s) => s.kind === "ready").length);
  const categories = $derived(hide.categories ? [] : list(ui.table?.categories));
  const tabs = $derived([
    ...(hide.all && categories.length > 0 ? [] : [{ name: "all", label: t("all"), icon: "grid" }]),
    ...categories.map((c) => ({ name: c.name, label: c.label, icon: c.icon })),
  ]);
  const inTab = $derived(recipes.filter((r) => tab === "all" || list(categories.find((c) => c.name === tab)?.recipes).includes(r.index)));
  const visible = $derived(inTab.filter((r) => matches(r, ui.names, query) && (!onlyReady || states.get(r.index).kind === "ready")));
  const recipe = $derived(recipes.find((r) => r.index === pick.recipe) ?? null);
  const layout = $derived(layoutOf(ui.table, recipes.length));
  const position = $derived(layout === "side" ? (ui.table?.position ?? "right") : "center");
  const cols = $derived(layout === "grid" ? 4 : recipes.length > 3 ? 2 : 1);
  const lines = $derived(Math.ceil(recipes.length / cols));
  const plan = $derived(planOf(recipes, layout === "side"));
  const hang = $derived(layout === "side" && !position.startsWith("top") && (!position.startsWith("bottom") || recipes.length > 1 || plan.tabbed));
  const searchable = $derived(ui.search !== false && !hide.recipes && recipes.length >= Number(ui.search));

  $effect.pre(() => {
    for (const r of visible) r.index;
    remember(grid);
  });

  $effect(() => {
    if (!ui.shown || ui.aside) return;
    tick();
    const id = setInterval(tick, 1000);
    return () => clearInterval(id);
  });

  function select(index, methodIndex) {
    const state = states.get(index);
    if (!state) return;
    pick = { recipe: index, method: methodIndex ?? state.method, count: 1, boost: {}, protect: 0 };
    ui.message = null;
    fetchNui("pick", { recipe: index });
  }

  function best(from) {
    return (from.find((r) => states.get(r.index).kind === "ready") ?? from[0])?.index;
  }

  function openTab(name) {
    tab = name;
    if (!inTab.some((r) => r.index === pick.recipe)) select(best(inTab));
  }

  async function show() {
    clearTimeout(closeTimer);
    ui.closing = false;
    ui.shown = true;
    await paint();
    void frame?.offsetWidth;
    ui.visible = true;
  }

  function hideFrame(after) {
    clearTimeout(closeTimer);
    ui.closing = true;
    ui.visible = false;
    closeTimer = setTimeout(() => {
      ui.closing = false;
      after?.();
    }, cssMs("--modal-close-dur", 150));
  }

  function close(tell = true, why = "") {
    if (!ui.shown) return;
    if (tell) fetchNui("close", { why });
    hideFrame(() => (ui.shown = false));
  }

  let touched = 0;
  let opened = 0;
  let soon = false;

  function touch() {
    touched = performance.now();
    if (!soon) calm();
  }

  $effect(() => {
    const seconds = Number(ui.table?.idle) || Infinity;
    const whole = Number(ui.table?.time) || Infinity;
    if (Math.min(seconds, whole) === Infinity || !ui.visible || ui.aside || ui.run) return;
    touched = performance.now();
    const id = setInterval(() => {
      const now = performance.now();
      const idle = Math.ceil(seconds - (now - touched) / 1000);
      const over = Math.ceil(whole - (now - opened) / 1000);
      const left = Math.min(idle, over);
      soon = over <= Math.min(10, whole / 2);
      if (left <= 0) close(true, over <= 0 ? "time" : "idle");
      else if (soon || idle <= Math.min(10, seconds / 2)) warn(left);
    }, 500);
    return () => clearInterval(id);
  });

  function open(msg) {
    applyLook(msg.look);
    load(msg);
    opened = performance.now();
    soon = false;
    query = "";
    onlyReady = false;
    const wanted = ui.run?.recipe ?? msg.pick;
    const start = recipes.some((r) => r.index === wanted) ? wanted : null;
    tab = tabs[0]?.name ?? "all";
    if (start && !inTab.some((r) => r.index === start)) tab = categories.find((c) => list(c.recipes).includes(start))?.name ?? tab;
    pick.recipe = 0;
    select(start ?? best(inTab), ui.run?.method);
    show();
  }

  async function craft() {
    if (ui.run || !recipe) return;
    const method = recipe.methods[pick.method - 1];
    const vault = vaultsOf(ui.state, method).find((v) => v.place === ui.vault);
    const order = { recipe: recipe.index, method: method.index, count: pick.count, boost: { ...pick.boost }, protect: pick.protect, vault: vault?.place ?? 0 };
    wait(order.recipe, order.method, order.count);
    if (!inGame) {
      stopMock = mockRun(receive, order, ui.table);
      return;
    }
    const answer = await fetchNui("craft", order);
    if (!answer?.ok) refused();
  }

  function stop() {
    if (inGame) fetchNui("stop");
    else stopMock?.();
  }

  function receive(msg) {
    switch (msg.action) {
      case "open": return open(msg);
      case "close": return close(false);
      case "held": return void (ui.held = msg.held);
      case "aside":
        ui.aside = msg.on;
        return msg.on ? hideFrame() : show();
      case "started":
        started(msg.craft);
        if (pick.recipe !== msg.craft.recipe || pick.method !== msg.craft.method) select(msg.craft.recipe, msg.craft.method);
        return;
      case "round": return round(msg.round);
      case "made": return made(msg);
      case "ended": return ended(msg);
      case "stored": return stored(msg);
      case "text": return ui.run?.waiting && msg.kind === "error" ? refused(msg.text, msg.kind) : say(msg.text, msg.kind);
    }
  }

  $effect(() => onNuiMessage(receive));

  function onkey(e) {
    if (e.key !== "Escape" || !ui.shown || ui.aside) return;
    if (document.activeElement === input && query) query = "";
    else close();
  }

  function mock(name) {
    open(JSON.parse(JSON.stringify(mockTables[name])));
  }

  if (!inGame) mock(new URLSearchParams(location.search).get("table") || "workbench");
</script>

<svelte:window onkeydown={onkey} onkeydowncapture={touch} onpointermove={touch} onpointerdown={touch} onwheel={touch} />

{#if ui.shown && ui.table}
  <div class="scrim t-scrim at-{position}" class:is-open={ui.visible} class:is-closing={ui.closing}>{#if position === "center"}<i class="r-shards"></i>{/if}</div>
  <div class="stage at-{position}" class:hang={hang}>
    <div class="frame r-win {layout === "side" ? "r-cap" : "r-lit"} t-modal as-{layout} {ui.table.theme ? `theme-${ui.table.theme}` : ''}" class:is-open={ui.visible} class:is-closing={ui.closing} style="--cols:{cols};--lines:{lines};--sockets:{plan.sockets};--tall:{plan.tall}" bind:this={frame}>
      <header class="toolbar">
        <span class="mark r-disc"><Mark icon={ui.table.icon ?? "hammer"} size={20} /></span>
        <div class="titles">
          <h1>{ui.table.label}</h1>
          {#if !hide.recipes && recipes.length > 1}<span class="sum">{fill(t("ready_count"), readyCount, recipes.length)}</span>{/if}
        </div>
        {#if searchable}
          <label class="search">
            <Icon name="search" size={15} />
            <input type="text" placeholder={t("search")} bind:value={query} bind:this={input} spellcheck="false" />
            {#if query}
              <button type="button" class="clear" transition:fadeBlur onclick={() => (query = "")} aria-label={t("close")}><Icon name="x" size={12} /></button>
            {/if}
          </label>
        {/if}
        <button type="button" class="r-pill close" onclick={() => close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={15} /></button>
      </header>

      <div class="body">
        {#if layout !== "side" && !hide.recipes && recipes.length > 1}
          <section class="pane r-well list" class:bare={layout === "stage" && tabs.length < 2}>
            {#if layout === "grid" || tabs.length > 1}
              <div class="filters">
                <div class="slide" use:sideways>{#if tabs.length > 1}<Segmented items={tabs} value={tab} onchange={openTab} />{/if}</div>
                {#if layout === "grid"}
                  <button type="button" class="toggle" class:on={onlyReady} aria-pressed={onlyReady} onclick={() => (onlyReady = !onlyReady)}>
                    <Icon name="check" size={13} />{t("only_ready")}
                  </button>
                {/if}
              </div>
            {/if}
            <div class="scroll" use:more>
              <div class="grid" bind:this={grid}>
                {#each visible as r (r.index)}
                  <div class="cell" animate:shuffle out:tileOut>
                    <div class="enter" in:tileIn>
                      <RecipeCard recipe={r} status={states.get(r.index)} selected={r.index === pick.recipe} onpick={(index) => index !== pick.recipe && select(index)} />
                    </div>
                  </div>
                {/each}
              </div>
              {#if visible.length === 0}
                <div class="empty" transition:fadeBlur>
                  <span class="ic"><Icon name={query ? "search" : "box"} size={22} /></span>
                  <b>{t(onlyReady && !query ? "no_ready" : "no_match")}</b>
                </div>
              {/if}
            </div>
          </section>
        {/if}

        {#if recipe && layout === "stage"}
          <Stage {recipe} {pick} tabbed={plan.tabbed} flow={plan.flow} onmethod={(index) => select(recipe.index, index)} oncraft={craft} onstop={stop} />
        {:else if recipe}
          <section class="pane r-well side">
            {#if layout === "side" && tabs.length > 1}
              <div class="slide only" use:sideways><Segmented items={tabs} value={tab} onchange={openTab} /></div>
            {/if}
            {#if layout === "side" && !hide.recipes && inTab.length > 1}
              <div class="tiles" style="--n:{Math.min(4, inTab.length)}">
                {#each visible as r (r.index)}
                  <RecipeTile recipe={r} status={states.get(r.index)} selected={r.index === pick.recipe} onpick={(index) => index !== pick.recipe && select(index)} />
                {:else}
                  <span class="none">{t("no_match")}</span>
                {/each}
              </div>
            {/if}
            {#if layout === "side"}
              <Side {recipe} {pick} onmethod={(index) => select(recipe.index, index)} />
            {:else}
              <Detail {recipe} {pick} tabbed={plan.tabbed} onmethod={(index) => select(recipe.index, index)} />
            {/if}
            <Actions {recipe} {pick} oncraft={craft} onstop={stop} />
          </section>
        {/if}
      </div>
    </div>
  </div>
{/if}

{#if !inGame}
  <div class="devbar">
    {#each Object.keys(mockTables) as name (name)}
      <button type="button" onclick={() => mock(name)}>{name}</button>
    {/each}
    <button type="button" onclick={() => receive({ action: "aside", on: !ui.aside })}>aside</button>
    <button type="button" onclick={() => receive({ action: "text", text: "You need 2 more Iron", kind: "error" })}>text</button>
  </div>
{/if}
