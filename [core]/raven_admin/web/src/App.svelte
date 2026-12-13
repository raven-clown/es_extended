<script>
  import { onMount } from "svelte";
  import Icon from "./components/Icon.svelte";
  import Avatar from "./components/Avatar.svelte";
  import Profile from "./components/Profile.svelte";
  import Dialog from "./components/Dialog.svelte";
  import Staff from "./components/Staff.svelte";
  import Give from "./components/Give.svelte";
  import Group from "./components/Group.svelte";
  import Tools from "./components/Tools.svelte";
  import World from "./components/World.svelte";
  import Overlay from "./components/Overlay.svelte";
  import Reports from "./components/Reports.svelte";
  import Audit from "./components/Audit.svelte";
  import Feed from "./components/Feed.svelte";
  import { call, close as closeNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { mockOpen } from "./lib/mock.js";
  import { t, setLocale, errorText, ago, duration } from "./lib/i18n.js";
  import { closeTopLayer } from "./lib/layers.js";
  import { tip } from "./lib/tip.js";
  import { give, aim, live as shared, takeFlag } from "./lib/state.svelte.js";

  let visible = $state(false);
  let shown = $state(false);
  let session = $state(null);
  let view = $state("players");
  let query = $state("");
  let mode = $state("online");
  let list = $state([]);
  let page = $state(1);
  let pages = $state(1);
  let total = $state(0);
  let listLoading = $state(false);
  let selected = $state(null);
  let profile = $state(null);
  let profileLoading = $state(false);
  let dialog = $state(null);
  let toast = $state(null);
  let banner = $state(null);
  let staffVersion = $state(0);
  let reportsVersion = $state(0);
  let clock = $state(Math.floor(Date.now() / 1000));
  let dutyBusy = $state(false);
  let skew = 0;

  async function toggleDuty() {
    if (dutyBusy || !session) return;
    dutyBusy = true;
    const res = await call("duty", { on: !session.duty });
    dutyBusy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    session.duty = res.since ?? null;
    clock = Math.floor(Date.now() / 1000);
    if (typeof res.now === "number") skew = res.now - clock;
    say(t(res.since ? "dutyStarted" : "dutyEnded"));
  }
  let toastTimer;
  let searchTimer;
  let hideTimer;
  let seq = 0;

  const ctx = $derived(
    session && {
      ...session,
      counts: session.counts ?? { online: 0, staff: 0 },
      canPermanent: session.me.all || session.me.perms.includes("ban.permanent"),
      can: (perm) => session.me.all || session.me.perms.includes(perm),
    },
  );

  const views = $derived(
    ctx
      ? [
          { key: "players", icon: "user", show: true },
          { key: "give", icon: "gift", show: ctx.can("items.give") || ctx.can("weapons.give") || ctx.can("money.edit") || ctx.can("vehicle.give") },
          { key: "group", icon: "users", show: ctx.can("teleport") || ctx.can("heal") || ctx.can("freeze") || ctx.can("bucket") },
          { key: "tools", icon: "tools", show: ctx.can("self.tools") || ctx.can("vehicle") || ctx.can("announce") || ctx.can("everyone") || ctx.can("vehicle.sweep") || ctx.can("restart") },
          { key: "world", icon: "globe", show: ctx.can("world") },
          { key: "reports", icon: "note", show: ctx.can("reports") },
          { key: "feed", icon: "radar", show: ctx.can("anticheat") },
          { key: "audit", icon: "clock", show: ctx.can("audit") },
          { key: "staff", icon: "crown", show: ctx.can("staff.manage") },
        ].filter((v) => v.show)
      : [],
  );

  function say(text, bad = false) {
    toast = { text, bad, id: Date.now() };
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => (toast = null), 2800);
  }

  function open(data, locale) {
    setLocale(locale);
    clearTimeout(hideTimer);
    session = data;
    clock = Math.floor(Date.now() / 1000);
    skew = typeof data.now === "number" ? data.now - clock : 0;
    if (Array.isArray(data.tools)) shared.tools = data.tools;
    if (!views.some((v) => v.key === view)) view = "players";
    visible = true;
    requestAnimationFrame(() => (shown = true));
    loadOnline(1);
    if (selected) pick(selected, profile?.char?.identifier);
  }

  function hide() {
    shown = false;
    dialog = null;
    clearTimeout(hideTimer);
    hideTimer = setTimeout(() => {
      if (!shown) visible = false;
    }, 260);
    closeNui();
  }

  async function loadOnline(p = page) {
    mode = "online";
    listLoading = true;
    const id = ++seq;
    const res = await call("online", { page: p, filter: query.trim() });
    if (id !== seq) return;
    listLoading = false;
    if (res && res.ok) {
      list = res.rows;
      page = res.page;
      pages = res.pages;
      total = res.total;
    }
  }

  async function search(text) {
    mode = "results";
    listLoading = true;
    const id = ++seq;
    const res = await call("search", { text });
    if (id !== seq) return;
    listLoading = false;
    list = res && res.ok ? res.rows : [];
  }

  function onInput() {
    clearTimeout(searchTimer);
    searchTimer = setTimeout(() => {
      const q = query.trim();
      if (!q) return loadOnline(1);
      if (/^\d{1,5}$/.test(q) || (q.length < 3 && !q.startsWith("#"))) return loadOnline(1);
      search(q);
    }, 260);
  }

  function clearQuery() {
    query = "";
    loadOnline(1);
  }

  async function pick(license, identifier) {
    if (!license) return;
    view = "players";
    selected = license;
    profileLoading = true;
    const res = await call("profile", { license, identifier });
    if (selected !== license) return;
    profileLoading = false;
    if (res && res.ok) {
      profile = res;
    } else {
      profile = null;
      say(errorText(res?.error), true);
    }
  }

  function refresh() {
    if (profile) pick(profile.player.license, profile.char?.identifier);
  }

  const DIRECT = new Set(["goto", "bring", "back", "heal", "revive", "freeze", "spectate", "shot"]);

  async function action(a) {
    if (!DIRECT.has(a.kind)) {
      dialog = a;
      return;
    }
    if (a.kind === "shot") {
      shared.shots[a.license] = {};
      const res = await call("screenshot", { license: a.license });
      if (!res || !res.ok) shared.shots[a.license] = { error: errorText(res?.error) };
      return;
    }
    const payload = { license: a.license };
    if (a.kind === "freeze") payload.on = a.on;
    const res = await call(a.kind, payload);
    if (!res || !res.ok) return say(errorText(res?.error), true);
    if (a.kind === "spectate") {
      shared.spectating = res.id;
      hide();
      return;
    }
    say(t("done"));
    if (a.kind === "freeze") refresh();
  }

  function done(kind, res, d) {
    dialog = null;
    if (kind === "ban" && res && typeof res.hwid === "number") say(t("bannedHwid", res.hwid));
    else say(t("done"));
    if (kind === "role") staffVersion++;
    if (d?.license) pick(d.license, profile?.char?.identifier);
    else refresh();
  }

  function startGive(target) {
    aim.mode = "one";
    aim.one = target;
    view = "give";
  }

  function groupGive() {
    if (aim.mode === "one") aim.mode = "list";
    view = "give";
  }

  async function stopWatch() {
    await call("stopSpectate", {});
    shared.spectating = null;
  }

  function keydown(e) {
    if (e.key !== "Escape" || !visible) return;
    e.preventDefault();
    if (closeTopLayer()) return;
    if (dialog) dialog = null;
    else hide();
  }

  onMount(() => {
    const off = onNuiMessage((msg) => {
      if (msg.action === "open") open(msg.data, msg.locale);
      else if (msg.action === "close") {
        shown = false;
        visible = false;
        dialog = null;
      } else if (msg.action === "shot") {
        shared.shots[msg.license] = msg.src ? { src: msg.src } : { error: msg.error || "failed" };
      } else if (msg.action === "avatar" && typeof msg.license === "string") {
        shared.avatars[msg.license] = typeof msg.url === "string" ? msg.url : null;
      } else if (msg.action === "hud") {
        shared.tools = Array.isArray(msg.tools) ? msg.tools : [];
        if (typeof msg.speed === "number") shared.speed = msg.speed;
      } else if (msg.action === "flag" && msg.row && typeof msg.row.id === "number") {
        if (takeFlag(msg.row) && view !== "feed") shared.unseen = Math.min(99, shared.unseen + 1);
      } else if (msg.action === "report") {
        if (session && msg.kind === "new") session.counts = { ...session.counts, reports: (session.counts?.reports ?? 0) + 1 };
        if (session && msg.kind === "close") session.counts = { ...session.counts, reports: Math.max(0, (session.counts?.reports ?? 0) - 1) };
        reportsVersion++;
      } else if (msg.action === "spectate") {
        shared.spectating = typeof msg.id === "number" ? msg.id : null;
      } else if (msg.action === "announce" && typeof msg.text === "string") {
        banner = { id: Date.now(), text: msg.text, by: String(msg.by ?? ""), seconds: Math.min(30, Math.max(3, Number(msg.seconds) || 10)) };
      }
    });
    if (!inGame) {
      document.body.classList.add("preview");
      open(mockOpen(), {});
    }
    const tick = setInterval(() => {
      if (visible) clock = Math.floor(Date.now() / 1000);
    }, 30000);
    return () => {
      off();
      clearInterval(tick);
    };
  });

  const listTitle = $derived(mode === "online" ? `${t("online")} ${total}` : `${t("results")} ${list.length}`);
</script>

<svelte:window onkeydown={keydown} />

<Overlay {banner} onbannerdone={() => (banner = null)} />

{#if visible && session}
  <div id="raven-wrapper" class:shown>
    <div id="raven-app">
      <header class="raven-header">
        <span class="icon"><Icon name="shield" size={20} /></span>
        <span class="label">{t("title")}</span>
        <span class="stats">
          <span class="hi">{session.me.label}</span>
          <i class="dotsep"></i>
          <span>{t("online")} {ctx.counts.online}</span>
          <i class="dotsep"></i>
          <span>{t("staffOnline")} {ctx.counts.staff}</span>
        </span>
        <button class="duty" class:on={Boolean(session.duty)} disabled={dutyBusy} onclick={toggleDuty} use:tip={t(session.duty ? "dutyOffHint" : "dutyOnHint")}>
          <i></i>{session.duty ? t("dutyOn", duration(Math.max(0, clock + skew - session.duty))) : t("dutyOff")}
        </button>
        <nav class="tabs">
          {#each views as v (v.key)}
            <button class:active={view === v.key} onclick={() => (view = v.key)}>
              <Icon name={v.icon} size={13} />{t(v.key)}
              {#if v.key === "give" && give.lines.length}<span class="count">{give.lines.length}</span>{/if}
              {#if v.key === "reports" && ctx.counts.reports}<span class="count">{ctx.counts.reports}</span>{/if}
              {#if v.key === "feed" && shared.unseen && view !== "feed"}<span class="count">{shared.unseen}</span>{/if}
            </button>
          {/each}
        </nav>
        <button class="esc" onclick={hide}>{t("esc")}</button>
      </header>

      <div class="raven-body">
        {#if view === "players"}
          <aside class="panel list-panel">
            <div class="search">
              <span class="lead"><Icon name="search" size={14} /></span>
              <input class="input" bind:value={query} oninput={onInput} placeholder={t("search")} spellcheck="false" />
              <button class="clear" class:gone={!query} onclick={clearQuery} use:tip={t("clear")}><Icon name="x" size={13} /></button>
            </div>
            <div class="list-head">
              <span class="cap">{listTitle}</span>
              {#if listLoading}<i class="pulse"></i>{/if}
            </div>
            <div class="list scroll">
              {#each list as r (r.license)}
                <button class="prow" class:on={selected === r.license} onclick={() => pick(r.license)}>
                  <Avatar url={shared.avatars[r.license] ?? r.avatar} name={r.name} size={34} live={Boolean(r.id ?? r.online)} />
                  <span class="who"><span class="n">{r.name}</span><span class="c">{r.char ?? ""}</span></span>
                  <span class="side">
                    <span class="idtag" class:off={!(r.id ?? r.online)}>{r.id ?? r.online ?? ago(r.last)}</span>
                    {#if r.staff}<span class="pill" style="height: calc(14 * var(--u)); font-size: calc(7.5 * var(--u))">{r.staff}</span>{/if}
                  </span>
                </button>
              {:else}
                {#if !listLoading}<p class="hint" style="padding: 0 calc(4 * var(--u))">{mode === "online" ? t("noOnline") : t("noResults")}</p>{/if}
              {/each}
            </div>
            {#if mode === "online" && pages > 1}
              <div class="pager">
                <button class="btn small" disabled={page <= 1} onclick={() => loadOnline(page - 1)}>{t("prev")}</button>
                <span class="cap">{t("page", page, pages)}</span>
                <button class="btn small" disabled={page >= pages} onclick={() => loadOnline(page + 1)}>{t("next")}</button>
              </div>
            {/if}
          </aside>

          <section class="panel profile-panel" class:busy={profileLoading && profile}>
            {#if profile}
              <Profile
                data={profile}
                {ctx}
                onaction={action}
                onchar={(id) => pick(profile.player.license, id)}
                onrefresh={refresh}
                onchardata={(next) => profile && (profile.char = next)}
                ongive={startGive}
                onpick={(l) => pick(l)}
                {say}
              />
            {:else if profileLoading}
              <div class="empty"><i class="pulse"></i>{t("loading")}</div>
            {:else}
              <div class="empty"><span class="ring"><Icon name="user" size={22} /></span>{t("pickPlayer")}</div>
            {/if}
          </section>
        {:else if view === "give"}
          <Give {ctx} {say} />
        {:else if view === "group"}
          <Group {ctx} {say} ongive={groupGive} />
        {:else if view === "tools"}
          <Tools {ctx} {say} onwatchend={stopWatch} />
        {:else if view === "world"}
          <World {ctx} {say} onworld={(w) => (session.world = w)} />
        {:else if view === "reports"}
          <Reports {ctx} version={reportsVersion} onpick={(l) => pick(l)} onaction={action} oncount={(n) => session && (session.counts = { ...session.counts, reports: n })} {say} />
        {:else if view === "feed"}
          <Feed {ctx} onpick={(l) => pick(l)} onaction={action} {say} />
        {:else if view === "audit"}
          <Audit onpick={(l) => pick(l)} {say} />
        {:else if view === "staff"}
          <Staff {ctx} version={staffVersion} onpick={(l) => pick(l)} />
        {/if}
      </div>

      {#if dialog}
        {#key dialog}
          <Dialog {dialog} {ctx} onclose={() => (dialog = null)} ondone={done} />
        {/key}
      {/if}

      {#if toast}
        {#key toast.id}
          <div class="toast" class:bad={toast.bad}><Icon name={toast.bad ? "alert" : "check"} size={15} />{toast.text}</div>
        {/key}
      {/if}
    </div>
  </div>
{/if}
