<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import Seg from "./Seg.svelte";
  import Icon from "./Icon.svelte";
  import ItemImg from "./ItemImg.svelte";
  import Stepper from "./Stepper.svelte";
  import Hold from "./Hold.svelte";
  import Targets from "./Targets.svelte";
  import { call } from "../lib/nui.js";
  import { t, num, errorText } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";
  import { flipMotion, cardIn, cardOut, subtle } from "../lib/motion.js";
  import { give, aim, lineKey, targetCount, targetPayload, offlineCount } from "../lib/state.svelte.js";

  let { ctx, say, active = true } = $props();

  const MAX_LINES = 25;
  const RECENT_KEY = "raven_admin_models";
  const canVehicles = untrack(() => ctx.can("vehicle.give") && ctx.boxes?.garage !== false);

  function firstShelf() {
    if (give.shelf && (give.shelf !== "vehicles" || canVehicles)) return give.shelf;
    if (ctx.can("items.give")) return "items";
    if (ctx.can("weapons.give")) return "weapons";
    if (ctx.can("money.edit")) return "money";
    return "vehicles";
  }

  let shelf = $state(untrack(firstShelf));
  let query = $state("");
  let busy = $state(false);
  let error = $state("");
  let model = $state("");
  let checked = $state(null);
  let checking = $state(false);
  let days = $state(0);
  let vcount = $state(1);
  let recent = $state(readRecent());

  give.shelf = null;

  const shelves = $derived([
    { value: "items", label: t("catalogItems"), disabled: !ctx.can("items.give") },
    { value: "weapons", label: t("catalogWeapons"), disabled: !ctx.can("weapons.give") },
    { value: "money", label: t("catalogMoney"), disabled: !ctx.can("money.edit") },
    { value: "vehicles", label: t("catalogVehicles"), disabled: !canVehicles },
  ]);

  const dayChips = $derived([0, 1, 3, 7, 14, 30, 90].filter((d) => d <= (ctx.limits.days ?? 365)));

  const counts = $derived(Object.fromEntries(give.lines.map((l) => [l.key, l.kind === "money" ? l.amount : l.kind === "weapon" ? 1 : l.count])));

  function listFor(s) {
    const q = query.trim().toLowerCase();
    const list = s === "items" ? ctx.items : s === "weapons" ? ctx.weapons : s === "money" ? ctx.accounts : [];
    if (!q) return list;
    return list.filter((x) => x.label.toLowerCase().includes(q) || x.name.toLowerCase().includes(q));
  }

  let seenShelves = $state({ [untrack(() => shelf)]: true });
  const shelfIndex = $derived(shelves.findIndex((s) => s.value === shelf));

  $effect(() => {
    seenShelves[shelf] = true;
  });

  function slideFrom(i) {
    if (i === shelfIndex) return "0px";
    return i < shelfIndex ? "calc(var(--page-slide-distance) * -1)" : "var(--page-slide-distance)";
  }

  let dest = $state("person");
  const dests = $derived([
    { value: "person", label: t("destPerson") },
    { value: "vault", label: t("destVault"), disabled: !ctx.boxes?.vault },
  ]);
  const reasons = $derived(t("giveReasons").split("|").filter(Boolean));
  const recipients = $derived(targetCount(ctx));
  const away = $derived(offlineCount());
  const moneyTotal = $derived(give.lines.filter((l) => l.kind === "money").reduce((s, l) => s + l.amount, 0));
  const carTotal = $derived(give.lines.filter((l) => l.kind === "vehicle").reduce((s, l) => s + l.count, 0));
  const big = $derived(
    moneyTotal * Math.max(1, recipients) >= 1000000 ||
      give.lines.some((l) => l.kind === "item" && l.count >= 100) ||
      carTotal * Math.max(1, recipients) > 5 ||
      (aim.mode !== "one" && recipients > 10),
  );
  const wide = $derived(aim.mode === "all" || big);
  const ready = $derived(give.lines.length > 0 && recipients > 0 && give.reason.trim().length >= 3 && !busy);

  function readRecent() {
    try {
      const v = JSON.parse(localStorage.getItem(RECENT_KEY) || "[]");
      return Array.isArray(v) ? v.filter((x) => typeof x === "string").slice(0, 10) : [];
    } catch {
      return [];
    }
  }

  function remember(name) {
    recent = [name, ...recent.filter((x) => x !== name)].slice(0, 10);
    try {
      localStorage.setItem(RECENT_KEY, JSON.stringify(recent));
    } catch {}
  }

  function add(x) {
    const kind = shelf === "items" ? "item" : shelf === "weapons" ? "weapon" : "money";
    const key = lineKey(kind, x.name);
    const found = give.lines.find((l) => l.key === key);
    if (found) {
      if (kind === "item") found.count = Math.min(ctx.limits.items, found.count + 1);
      if (kind === "money") found.amount = Math.min(ctx.limits.money, found.amount + 1000);
      return;
    }
    if (give.lines.length >= MAX_LINES) return say(t("cartFull", MAX_LINES), true);
    const line = { key, kind, name: x.name, label: x.label };
    if (kind === "item") line.count = 1;
    if (kind === "weapon") {
      line.ammo = x.ammo ? Math.min(60, ctx.limits.ammo) : 0;
      line.hasAmmo = x.ammo !== false;
    }
    if (kind === "money") line.amount = 1000;
    give.lines.push(line);
  }

  async function check(name = model) {
    const m = name.trim().toLowerCase();
    if (!/^\w{1,32}$/.test(m)) {
      checked = null;
      return say(errorText("model"), true);
    }
    model = m;
    checking = true;
    const res = await call("checkModel", { model: m });
    checking = false;
    if (!res || !res.ok) {
      checked = null;
      return say(errorText(res?.error ?? "model"), true);
    }
    checked = { name: m, label: res.label || m };
  }

  function addVehicle() {
    if (!checked) return;
    const key = lineKey("vehicle", checked.name, days);
    const found = give.lines.find((l) => l.key === key);
    if (found) {
      found.count = Math.min(ctx.limits.vehicles, found.count + vcount);
    } else {
      if (give.lines.length >= MAX_LINES) return say(t("cartFull", MAX_LINES), true);
      give.lines.push({ key, kind: "vehicle", name: checked.name, label: checked.label, days, count: vcount });
    }
    remember(checked.name);
    say(t("addedToCart", checked.label));
  }

  function lengthText(d) {
    return d > 0 ? t("daysN", d) : t("permanent");
  }

  function drop(key) {
    give.lines = give.lines.filter((l) => l.key !== key);
  }

  async function send() {
    if (!ready) return;
    busy = true;
    error = "";
    const lines = give.lines.map((l) =>
      l.kind === "item"
        ? { kind: "item", name: l.name, count: l.count }
        : l.kind === "weapon"
          ? { kind: "weapon", name: l.name, ammo: l.ammo }
          : l.kind === "vehicle"
            ? { kind: "vehicle", name: l.name, days: l.days, count: l.count }
            : { kind: "money", name: l.name, amount: l.amount },
    );
    const res = await call("grant", { lines, reason: give.reason.trim(), dest, ...targetPayload() });
    busy = false;
    if (!res || !res.ok) {
      error = errorText(res?.error);
      return;
    }
    if (res.failed > 0) say(t("givenPartly", res.given + res.failed, res.failed), true);
    else if (aim.mode === "one") say(dest === "vault" ? t("givenVault") : res.offline > 0 ? t("givenSaved") : t("givenOne"));
    else say(t("givenMany", res.given));
    give.lines = [];
  }
</script>

<div class="view">
  <div class="panel give-catalog">
    <div class="bar">
      <div style="width: calc(440 * var(--u))"><Seg options={shelves} bind:value={shelf} /></div>
      <div class="search" class:off={shelf === "vehicles"} inert={shelf === "vehicles"}>
        <span class="lead"><Icon name="search" size={14} /></span>
        <input class="input" bind:value={query} placeholder={t("catalogSearch")} spellcheck="false" />
        <button class="clear" class:gone={!query} onclick={() => (query = "")}><Icon name="x" size={13} /></button>
      </div>
    </div>
    <div class="shelves t-page-slide">
      {#each shelves as sh, i (sh.value)}
      {#if seenShelves[sh.value]}
      {@const here = shelf === sh.value}
      <div class="t-page" class:is-active={here} style="--t-page-from-x: {slideFrom(i)}" inert={!here}>
      {#if sh.value === "vehicles"}
        <div class="vform">
          <div class="field">
            <span class="cap">{t("vehicleModel")}</span>
            <div style="display: flex; gap: calc(8 * var(--u))">
              <input class="input" bind:value={model} maxlength="32" placeholder={t("model")} spellcheck="false" oninput={() => (checked = null)} onkeydown={(e) => e.key === "Enter" && check()} />
              <button class="btn" class:pending={checking} disabled={!model.trim()} onclick={() => check()}><Icon name="search" size={13} />{t("checkModel")}</button>
            </div>
            {#if recent.length}
              <div class="chiprow">
                {#each recent as r (r)}
                  <button class="chip" class:on={checked?.name === r} onclick={() => check(r)}>{r}</button>
                {/each}
              </div>
            {/if}
          </div>

          <div class="vcard" class:ready={checked}>
            <span class="glyph"><Icon name="car" size={30} /></span>
            <span class="who">
              <span class="n">{checked ? checked.label : t("vehicleNone")}</span>
              <span class="c">{checked ? checked.name : t("vehicleNoneHint")}</span>
            </span>
            <span class="pill ok">{t("modelOk")}</span><span class="mark"><Icon name="check" size={13} /></span>
          </div>

          <div class="field">
            <span class="cap">{t("vehicleLength")}</span>
            <div class="chiprow">
              {#each dayChips as d (d)}
                <button class="chip" class:on={days === d} onclick={() => (days = d)}>{d === 0 ? t("perm") : t("daysShort", d)}</button>
              {/each}
            </div>
            <div class="inline-field">
              <span class="cap">{t("customDays")}</span>
              <Stepper bind:value={days} min={0} max={ctx.limits.days ?? 365} />
              <span class="hint">{lengthText(days)}</span>
            </div>
          </div>

          <div class="field">
            <span class="cap">{t("vehicleCount")}</span>
            <Stepper bind:value={vcount} min={1} max={ctx.limits.vehicles ?? 5} />
          </div>

          <button class="btn primary" disabled={!checked} onclick={addVehicle}><Icon name="plus" size={14} />{t("addToCart")}</button>
          <p class="hint">{t("vehicleHint")}</p>
        </div>
      {:else if sh.value === "money"}
        <div class="grid g4">
          {#each listFor("money") as a (a.name)}
            {@const n = counts[lineKey("money", a.name)]}
            <button class="item" class:on={n} onclick={() => add(a)} animate:flip={flipMotion} in:cardIn out:cardOut>
              <div class="img"><span class="ph" style="color: var(--accent)"><Icon name="cash" size={30} /></span>{#if n}<span class="qty accent">{num(n)}</span>{/if}</div>
              <div class="label">{a.label}</div>
            </button>
          {/each}
        </div>
      {:else}
        {@const kind = sh.value === "items" ? "item" : "weapon"}
        {@const rows = listFor(sh.value)}
        <div class="grid g6">
          {#each rows as x (x.name)}
            {@const n = counts[lineKey(kind, x.name)]}
            <button class="item" class:on={n} onclick={() => add(x)} use:tip={x.name} animate:flip={flipMotion} in:cardIn out:cardOut>
              <div class="img"><ItemImg base={ctx.images} name={x.name} label={x.label} {kind} size={26} />{#if n}<span class="qty accent">x{num(n)}</span>{/if}</div>
              <div class="label">{x.label}</div>
            </button>
          {/each}
        </div>
        {#if rows.length === 0}
          <div class="empty small"><span class="ring"><Icon name="search" size={20} /></span>{t("noMatch")}</div>
        {/if}
      {/if}
      </div>
      {/if}
      {/each}
    </div>
  </div>

  <div class="panel cart">
    <div class="targets-wrap">
      <div class="sec"><span class="cap">{t("recipients")}</span><span class="rule"></span></div>
      <Targets {ctx} {say} {active} allowOffline={ctx.can("players.offline")} />
    </div>

    <div class="sec" style="margin: 0"><span class="cap">{t("cart")} <b class="num t-subtle-number" use:subtle={give.lines.length}></b></span><span class="rule"></span>
      <button class="btn small" disabled={!give.lines.length} onclick={() => (give.lines = [])}>{t("clearCart")}</button>
    </div>
    <div class="lines scroll">
      {#each give.lines as l (l.key)}
        <div class="line" animate:flip={flipMotion} in:cardIn out:cardOut>
          <span class="thumb">{#if l.kind === "money"}<Icon name="cash" size={20} />{:else if l.kind === "vehicle"}<Icon name="car" size={20} />{:else}<ItemImg base={ctx.images} name={l.name} label={l.label} kind={l.kind} size={18} />{/if}</span>
          <span class="who"><span class="n">{l.label}</span><span class="c">{l.kind === "weapon" ? (l.hasAmmo ? t("ammo", l.ammo) : l.name) : l.kind === "vehicle" ? lengthText(l.days) : l.name}</span></span>
          {#if l.kind === "item"}
            <Stepper bind:value={l.count} min={1} max={ctx.limits.items} />
          {:else if l.kind === "weapon"}
            {#if l.hasAmmo}<Stepper bind:value={l.ammo} min={0} max={ctx.limits.ammo} step={10} />{:else}<span></span>{/if}
          {:else if l.kind === "vehicle"}
            <Stepper bind:value={l.count} min={1} max={ctx.limits.vehicles ?? 5} />
          {:else}
            <Stepper bind:value={l.amount} min={1} max={ctx.limits.money} step={1000} />
          {/if}
          <button class="x" onclick={() => drop(l.key)} use:tip={t("removeLine")}><Icon name="trash" size={13} /></button>
        </div>
      {/each}
      {#if give.lines.length === 0}
        <div class="empty small" in:cardIn><span class="ring"><Icon name="gift" size={22} /></span>{t("cartEmpty")}</div>
      {/if}
    </div>

    <div class="field">
      <span class="cap">{t("reason")}</span>
      <input class="input" bind:value={give.reason} maxlength="200" placeholder={t("reasonHint")} />
      <div class="chiprow">
        {#each reasons as r (r)}
          <button class="chip" class:on={give.reason === r} onclick={() => (give.reason = r)}>{r}</button>
        {/each}
      </div>
    </div>

    <div class="destrow">
      <span class="cap">{t("destTitle")}</span>
      <div class="grow"><Seg options={dests} bind:value={dest} /></div>
    </div>

    <div class="summary">
      <div class="row"><span class="muted">{t("lines")}</span><span>{give.lines.length}</span></div>
      <div class="row"><span class="muted">{t("recipients")}</span><span>{aim.mode === "near" ? t("aboutN", recipients) : recipients}</span></div>
      <div class="row"><span class="muted">{t("money")}</span><span>{moneyTotal > 0 ? `${num(moneyTotal)}${recipients > 1 ? ` × ${recipients}` : ""}` : "-"}</span></div>
      <div class="row"><span class="muted">{t("vehiclesRow")}</span><span>{carTotal > 0 ? `${carTotal}${recipients > 1 ? ` × ${recipients}` : ""}` : "-"}</span></div>
    </div>

    <p class="status" class:bad={error} class:warn={!error && (recipients === 0 || big)}>
      {error || (recipients === 0 ? t("noTarget") : big ? t("bigWarn") : dest === "vault" ? t("readyVault") : away > 0 ? t("readySaved", away) : t("readyGive"))}
    </p>

    <Hold label={aim.mode === "all" ? t("holdGiveAll") : t("holdGive")} danger={wide} disabled={!ready} ms={wide ? 1400 : 800} ondone={send} />
  </div>
</div>
