<script>
  import { onMount } from "svelte";
  import { flip } from "svelte/animate";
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
  import Skel from "./components/Skel.svelte";
  import { call, close as closeNui, ready, onNuiMessage, inGame } from "./lib/nui.js";
  import { mockOpen } from "./lib/mock.js";
  import { t, setLocale, errorText, ago, duration } from "./lib/i18n.js";
  import { closeTopLayer } from "./lib/layers.js";
  import { applyLook } from "./lib/look.js";
  import { tip } from "./lib/tip.js";
  import { ms, tabsPill, subtle, flipMotion, cardIn, cardOut } from "./lib/motion.js";
  import { give, aim, live as shared, takeFlag } from "./lib/state.svelte.js";

  let visible = $state(false);
  let shown = $state(false);
  let phase = $state("");
  let session = $state(null);
  let view = $state("players");
  let seen = $state({ players: true });
  let query = $state("");
  let mode = $state("online");
  let list = $state([]);
  let listReady = $state(false);
  let page = $state(1);
  let pages = $state(1);
  let total = $state(0);
  let listLoading = $state(false);
  let selected = $state(null);
  let profile = $state(null);
  let profileLoading = $state(false);
  let dialog = $state(null);
  let toast = $state({ text: "", bad: false });
  let toastOpen = $state(false);
  let banner = $state(null);
  let staffVersion = $state(0);
  let reportsVersion = $state(0);
  let clock = $state(Math.floor(Date.now() / 1000));
  let dutyBusy = $state(false);
  let skew = $state(0);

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

  const viewIndex = $derived(views.findIndex((v) => v.key === view));

  function go(key) {
    seen[key] = true;
    view = key;
  }

  function slideFrom(i) {
    if (i === viewIndex) return "0px";
    return i < viewIndex ? "calc(var(--page-slide-distance) * -1)" : "var(--page-slide-distance)";
  }

  function say(text, bad = false) {
    toast = { text, bad };
    toastOpen = true;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => (toastOpen = false), 2800);
  }

  function open(data, locale) {
    setLocale(locale);
    clearTimeout(hideTimer);
    session = data;
    clock = Math.floor(Date.now() / 1000);
    skew = typeof data.now === "number" ? data.now - clock : 0;
    if (Array.isArray(data.tools)) shared.tools = data.tools;
    if (!views.some((v) => v.key === view)) view = "players";
    seen[view] = true;
    visible = true;
    phase = "";
    void document.body.offsetWidth;
    shown = true;
    phase = "is-open";
    loadOnline(listReady ? page : 1);
    if (selected) pick(selected, profile?.char?.identifier);
  }

  function hide() {
    shown = false;
    phase = "is-closing";
    dialog = null;
    clearTimeout(hideTimer);
    hideTimer = setTimeout(() => {
      if (shown) return;
      visible = false;
      phase = "";
    }, ms("--modal-close-dur", 150));
    closeNui();
  }

  async function loadOnline(p = page) {
    mode = "online";
    listLoading = true;
    const id = ++seq;
    const res = await call("online", { page: p, filter: query.trim() });
    if (id !== seq) return;
    listLoading = false;
    listReady = true;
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
    listReady = true;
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
    go("players");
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

  const DIRECT = new Set(["goto", "bring", "back", "heal", "revive", "freeze", "spectate", "shot", "clothes"]);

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
    if (a.kind === "clothes") return hide();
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
    go("give");
  }

  function groupGive() {
    if (aim.mode === "one") aim.mode = "list";
    go("give");
  }

  async function stopWatch() {
    await call("stopSpectate", {});
    shared.spectating = null;
  }

  function keydown(e) {
    if (e.key !== "Escape" || !shown) return;
    e.preventDefault();
    if (closeTopLayer()) return;
    if (dialog) dialog = null;
    else hide();
  }

  onMount(() => {
    const off = onNuiMessage((msg) => {
      if (msg.action === "open") {
        applyLook(msg.look);
        open(msg.data, msg.locale);
      } else if (msg.action === "look") applyLook(msg.look);
      else if (msg.action === "close") {
        shown = false;
        visible = false;
        phase = "";
        dialog = null;
      } else if (msg.action === "shot") {
        shared.shots[msg.license] = msg.src ? { src: msg.src } : { error: msg.error || "failed" };
      } else if (msg.action === "avatar" && typeof msg.license === "string") {
        shared.avatars[msg.license] = typeof msg.url === "string" ? msg.url : null;
      } else if (msg.action === "hud") {
        shared.tools = Array.isArray(msg.tools) ? msg.tools : [];
        if (typeof msg.speed === "number") shared.speed = msg.speed;
      } else if (msg.action === "flag" && msg.row && typeof msg.row.id === "number") {
        if (takeFlag(msg.row) && !(shown && view === "feed")) shared.unseen = Math.min(99, shared.unseen + 1);
      } else if (msg.action === "report") {
        if (session && msg.kind === "new") session.counts = { ...session.counts, reports: (session.counts?.reports ?? 0) + 1 };
        if (session && msg.kind === "close") session.counts = { ...session.counts, reports: Math.max(0, (session.counts?.reports ?? 0) - 1) };
        reportsVersion++;
      } else if (msg.action === "spectate") {
        shared.spectating = typeof msg.id === "number" ? msg.id : null;
      } else if (msg.action === "announce" && typeof msg.text === "string") {
        banner = { id: Date.now() + Math.random(), text: msg.text, by: String(msg.by ?? ""), seconds: Math.min(30, Math.max(3, Number(msg.seconds) || 10)) };
      }
    });
    ready();
    if (!inGame) {
      document.body.classList.add("preview");
      open(mockOpen(), {});
    }
    const tick = setInterval(() => {
      if (shown) clock = Math.floor(Date.now() / 1000);
    }, 30000);
    return () => {
      off();
      clearInterval(tick);
    };
  });
</script>

<svelte:window onkeydown={keydown} />

<Overlay {banner} />

{#if session}
  <div id="raven-wrapper" class:shown style:visibility={visible ? null : "hidden"}>
    <i class="r-shards"></i>
    <div id="raven-app" class="r-win r-lit t-modal {phase}">
      <header class="raven-header">
        <span class="r-disc" style="--size:34"><Icon name="shield" size={18} /></span>
        <span class="label">{t("title")}</span>
        <span class="stats">
          <span class="hi">{session.me.label}</span>
          <i class="dotsep"></i>
          <span>{t("online")} <b class="t-subtle-number" use:subtle={ctx.counts.online}></b></span>
          <i class="dotsep"></i>
          <span>{t("staffOnline")} <b class="t-subtle-number" use:subtle={ctx.counts.staff}></b></span>
        </span>
        <button class="duty" class:on={Boolean(session.duty)} class:pending={dutyBusy} onclick={toggleDuty} use:tip={t(session.duty ? "dutyOffHint" : "dutyOnHint")}>
          <i></i>{session.duty ? t("dutyOn", duration(Math.max(0, clock + skew - session.duty))) : t("dutyOff")}
        </button>
        <nav class="navtabs t-tabs" role="tablist" use:tabsPill={viewIndex}>
          <span class="t-tabs-pill" aria-hidden="true"></span>
          {#each views as v (v.key)}
            <button class="t-tab" role="tab" aria-selected={view === v.key ? "true" : "false"} onclick={() => go(v.key)}>
              <Icon name={v.icon} size={13} />{t(v.key)}
              {#if v.key === "give" && give.lines.length}<span class="count">{give.lines.length}</span>{/if}
              {#if v.key === "reports" && ctx.counts.reports}<span class="count">{ctx.counts.reports}</span>{/if}
              {#if v.key === "feed" && shared.unseen && view !== "feed"}<span class="count">{shared.unseen}</span>{/if}
            </button>
          {/each}
        </nav>
        <button class="esc r-pill" onclick={hide}><b>{t("esc")}</b><Icon name="x" size={14} /></button>
      </header>

      <div class="raven-body t-page-slide">
        {#each views as v, i (v.key)}
          {#if seen[v.key]}
            {@const on = view === v.key}
            <section class="t-page" class:is-active={on} style="--t-page-from-x: {slideFrom(i)}" inert={!on}>
              {#if v.key === "players"}
                <aside class="panel list-panel">
                  <div class="search">
                    <span class="lead"><Icon name="search" size={14} /></span>
                    <input class="input" bind:value={query} oninput={onInput} placeholder={t("search")} spellcheck="false" />
                    <button class="clear" class:gone={!query} onclick={clearQuery} use:tip={t("clear")}><Icon name="x" size={13} /></button>
                  </div>
                  <div class="list-head">
                    <span class="cap">{mode === "online" ? t("online") : t("results")} <b class="num">{mode === "online" ? total : list.length}</b></span>
                    <span class="updating" class:on={listLoading && listReady}><i class="pulse"></i>{t("updating")}</span>
                  </div>
                  <Skel ready={listReady} count={9}>
                    <div class="list">
                      {#each list as r (r.license)}
                        <button class="prow" class:on={selected === r.license} onclick={() => pick(r.license)} animate:flip={flipMotion} in:cardIn out:cardOut>
                          <Avatar url={shared.avatars[r.license] ?? r.avatar} name={r.name} size={34} live={Boolean(r.id ?? r.online)} />
                          <span class="who"><span class="n">{r.name}</span><span class="c">{r.char ?? ""}</span></span>
                          <span class="side">
                            <span class="idtag" class:off={!(r.id ?? r.online)}>{r.id ?? r.online ?? ago(r.last)}</span>
                            {#if r.staff}<span class="pill tiny">{r.staff}</span>{/if}
                          </span>
                        </button>
                      {/each}
                    </div>
                    {#if listReady && list.length === 0}
                      <div class="empty small"><span class="ring"><Icon name="search" size={20} /></span>{mode === "online" ? t("noOnline") : t("noResults")}</div>
                    {/if}
                  </Skel>
                  {#if mode === "online" && pages > 1}
                    <div class="pager">
                      <button class="btn small" disabled={page <= 1} onclick={() => loadOnline(page - 1)}>{t("prev")}</button>
                      <span class="cap num">{t("page", page, pages)}</span>
                      <button class="btn small" disabled={page >= pages} onclick={() => loadOnline(page + 1)}>{t("next")}</button>
                    </div>
                  {/if}
                </aside>

                <section class="panel profile-panel">
                  {#if profile || profileLoading}
                    <Skel ready={Boolean(profile)} kind="profile">
                      {#if profile}
                        <Profile
                          data={profile}
                          {ctx}
                          busy={profileLoading}
                          onaction={action}
                          onchar={(id) => pick(profile.player.license, id)}
                          onrefresh={refresh}
                          onchardata={(next) => profile && (profile.char = next)}
                          ongive={startGive}
                          onpick={(l) => pick(l)}
                          {say}
                        />
                      {/if}
                    </Skel>
                  {:else}
                    <div class="empty drop"><span class="ring"><Icon name="user" size={22} /></span><span class="t">{t("pickPlayerTitle")}</span>{t("pickPlayer")}</div>
                  {/if}
                </section>
              {:else if v.key === "give"}
                <Give {ctx} {say} active={on && shown} />
              {:else if v.key === "group"}
                <Group {ctx} {say} active={on && shown} ongive={groupGive} />
              {:else if v.key === "tools"}
                <Tools {ctx} {say} active={on && shown} onwatchend={stopWatch} onleave={hide} />
              {:else if v.key === "world"}
                <World {ctx} {say} onworld={(w) => (session.world = w)} />
              {:else if v.key === "reports"}
                <Reports {ctx} active={on && shown} version={reportsVersion} onpick={(l) => pick(l)} onaction={action} oncount={(n) => session && (session.counts = { ...session.counts, reports: n })} {say} />
              {:else if v.key === "feed"}
                <Feed {ctx} active={on && shown} onpick={(l) => pick(l)} onaction={action} {say} />
              {:else if v.key === "audit"}
                <Audit active={on && shown} onpick={(l) => pick(l)} {say} />
              {:else if v.key === "staff"}
                <Staff {ctx} active={on && shown} version={staffVersion} onpick={(l) => pick(l)} />
              {/if}
            </section>
          {/if}
        {/each}
      </div>

      {#if dialog}
        {#key dialog}
          <Dialog {dialog} {ctx} onclose={() => (dialog = null)} ondone={done} />
        {/key}
      {/if}

      <div class="toast-dock">
        <div class="toast t-toast" class:is-open={toastOpen} class:bad={toast.bad} role="status">
          <span class="mark"><Icon name={toast.bad ? "alert" : "check"} size={13} /></span>{toast.text}
        </div>
      </div>
    </div>
  </div>
{/if}
