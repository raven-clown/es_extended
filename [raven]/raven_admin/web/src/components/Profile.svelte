<script>
  import Seg from "./Seg.svelte";
  import Icon from "./Icon.svelte";
  import Avatar from "./Avatar.svelte";
  import ItemImg from "./ItemImg.svelte";
  import Hold from "./Hold.svelte";
  import Storage from "./Storage.svelte";
  import CharEdit from "./CharEdit.svelte";
  import History from "./History.svelte";
  import Photos from "./Photos.svelte";
  import { call, copyText } from "../lib/nui.js";
  import { t, ago, date, duration, num, errorText } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { data, ctx, onaction, onchar, onrefresh, onchardata, ongive, onpick, say } = $props();

  let tab = $state("overview");
  let copied = $state(null);
  let picks = $state([]);
  let vbusy = $state(false);
  let copyTimer;

  const tabs = $derived([
    { value: "overview", label: t("overview") },
    { value: "inventory", label: t("inventory") },
    ...(ctx.can("storage") && (ctx.boxes?.vault || ctx.boxes?.trunk) ? [{ value: "storage", label: t("storage") }] : []),
    { value: "vehicles", label: t("vehicles") },
    { value: "record", label: t("record") },
    ...(ctx.can("players.history") ? [{ value: "history", label: t("history") }] : []),
  ]);

  const p = $derived(data.player);
  const c = $derived(data.char);
  const can = (perm) => ctx.can(perm);
  const acts = $derived(p.canAct);
  const selfOk = $derived(p.self || p.canAct);
  const on = $derived(Boolean(p.online));
  const inGameChar = $derived(Boolean(on && c && c.live));
  const editable = $derived(Boolean(c && selfOk && (on || can("players.offline"))));
  const now = Math.floor(Date.now() / 1000);
  const avatar = $derived(shared.avatars[p.license] ?? p.avatar);
  const shot = $derived(shared.shots[p.license]);

  const quick = $derived([
    { key: "goto", icon: "pin", show: can("teleport"), ok: on && !p.self },
    { key: "bring", icon: "bring", show: can("teleport"), ok: acts && (on || (Boolean(c) && can("players.offline"))) },
    { key: "back", icon: "back", show: can("teleport"), ok: on && selfOk },
    { key: "spectate", icon: "eye", show: can("spectate"), ok: on && acts },
    { key: "freeze", icon: "snow", show: can("freeze"), ok: on && acts, active: p.frozen },
    { key: "bucket", icon: "layers", show: can("bucket"), ok: on && selfOk, active: Boolean(p.bucket) },
    { key: "heal", icon: "heart", show: can("heal"), ok: on && selfOk },
    { key: "revive", icon: "pulse", show: can("heal"), ok: on && selfOk },
    { key: "shot", icon: "camera", show: can("screenshot"), ok: on && selfOk },
    { key: "give", icon: "gift", show: can("items.give") || can("money.edit") || can("weapons.give") || can("vehicle.give"), ok: selfOk && (on || (Boolean(c) && can("players.offline"))) },
    { key: "warn", icon: "alert", show: can("warn"), ok: acts },
    { key: "note", icon: "note", show: can("note"), ok: acts },
    { key: "kick", icon: "door", show: can("kick"), ok: on && acts, red: true },
    { key: "kill", icon: "skull", show: can("kill"), ok: on && acts, red: true },
    { key: "ban", icon: "ban", show: can("ban"), ok: acts, red: true },
  ].filter((a) => a.show));

  function subject() {
    return p.online ? `${p.name} [${p.online}]` : p.name;
  }

  function open(kind, extra = {}) {
    onaction({ kind, license: p.license, subject: subject(), hwid: p.hwid, online: p.online, ...extra });
  }

  function press(a) {
    if (a.key === "give") return ongive({ license: p.license, name: p.name, id: p.online, avatar, identifier: c?.identifier, charName: c && !inGameChar ? charName(c.identifier) : null });
    if (a.key === "bring" && !on) return open("place", { identifier: c.identifier, label: charName(c.identifier) });
    if (a.key === "freeze") return open("freeze", { on: !p.frozen });
    if (a.key === "bucket") return open("bucket", { bucket: p.bucket ?? 0 });
    open(a.key);
  }

  const canStore = $derived(can("vehicle.store") && selfOk && ctx.boxes?.garage !== false);
  const canDrop = $derived(can("vehicle.remove") && selfOk && ctx.boxes?.garage !== false);
  const canImpound = $derived(can("vehicle.impound") && selfOk && ctx.boxes?.garage !== false);
  const canMove = $derived(can("vehicle.owner") && selfOk && ctx.boxes?.garage !== false);
  const canPick = $derived(canStore || canDrop || canImpound || canMove);
  const lost = $derived((c?.vehicles ?? []).filter((v) => !v.stored && !v.pound).length);
  let moveTo = $state("");
  let moveFound = $state(null);

  $effect(() => {
    c?.identifier;
    picks = [];
    moveTo = "";
    moveFound = null;
  });

  $effect(() => {
    moveTo;
    picks.length;
    moveFound = null;
  });

  async function move(confirm) {
    if (vbusy || !c || !picks.length || !moveTo.trim()) return;
    vbusy = true;
    const res = await call("vehicleMove", { license: p.license, identifier: c.identifier, plates: picks, to: moveTo.trim(), confirm });
    vbusy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    if (!confirm) {
      moveFound = res.to;
      return;
    }
    say(res.failed > 0 ? t("vehPartly", res.done, res.failed) : t("vehMoved", res.done), res.failed > 0);
    picks = [];
    moveTo = "";
    onrefresh();
  }

  function togglePick(plate) {
    picks = picks.includes(plate) ? picks.filter((x) => x !== plate) : [...picks, plate];
  }

  async function vehicles(op, all = false) {
    if (vbusy || !c) return;
    vbusy = true;
    const res = await call("vehicles", { license: p.license, identifier: c.identifier, op, ...(all ? { all: true } : { plates: picks }) });
    vbusy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    say(res.failed > 0 ? t("vehPartly", res.done, res.failed) : t(op === "store" ? "vehStored" : op === "impound" ? "vehImpounded" : "vehRemoved", res.done), res.failed > 0);
    picks = [];
    onrefresh();
  }

  function expiry(v) {
    if (!v.expires_at) return null;
    const left = v.expires_at - now;
    if (left <= 0) return { text: t("expired"), cls: "dead" };
    const days = Math.ceil(left / 86400);
    return { text: t("daysLeft", days), cls: days <= 1 ? "warn" : "mute" };
  }

  function charName(identifier) {
    return data.chars.find((ch) => ch.identifier === identifier)?.char_name ?? identifier;
  }

  function updated(next) {
    onchardata(next);
  }

  function label(a) {
    if (a.key === "freeze" && p.frozen) return t("a_unfreeze");
    if (a.key === "bring" && !on) return t("a_place");
    return t(`a_${a.key}`);
  }

  function copy(value) {
    if (!value) return;
    copyText(value);
    copied = value;
    clearTimeout(copyTimer);
    copyTimer = setTimeout(() => (copied = null), 1400);
  }

  function banState(b) {
    if (b.revoked_at) return { text: t("banRevoked"), cls: "mute" };
    if (b.expires_at && b.expires_at <= now) return { text: t("banEnded"), cls: "mute" };
    return { text: t("banActive"), cls: "dead" };
  }

  function banActive(b) {
    return !b.revoked_at && (!b.expires_at || b.expires_at > now);
  }

  function kindOf(id) {
    if (id.kind === "license" || id.kind === "license2") return "";
    if (id.kind === "discord" || id.kind === "steam") return "ok";
    return "mute";
  }
</script>

<div class="phead">
  <Avatar url={avatar} name={p.name} size={68} live={on} />
  <div style="min-width: 0">
    <div class="name">
      <span>{p.name}</span>
      {#if on}<span class="pill ok">{t("idTag", p.online)}</span>{:else}<span class="pill mute">{t("offline")}</span>{/if}
      {#if p.roleLabel}<span class="pill">{p.roleLabel}</span>{/if}
      {#if p.frozen}<span class="pill warn">{t("frozen")}</span>{/if}
      {#if on && p.bucket}<span class="pill" use:tip={t("dimHint")}><Icon name="layers" size={10} />{p.dimension ?? t("dimension")} #{p.bucket}</span>{/if}
    </div>
    <div class="sub">{c?.job ?? "-"}</div>
    <div class="facts">
      <div class="fact"><span class="v">{duration(p.playtime)}</span><span class="cap">{t("playtime")}</span></div>
      <div class="fact"><span class="v">{on ? t("onlineTag") : ago(p.last)}</span><span class="cap">{t("lastSeen")}</span></div>
      <div class="fact"><span class="v">{date(p.first).slice(0, 10)}</span><span class="cap">{t("firstSeen")}</span></div>
      {#if p.ping != null}<div class="fact"><span class="v">{p.ping} ms</span><span class="cap">{t("ping")}</span></div>{/if}
    </div>
  </div>
  <button class="btn icon" onclick={onrefresh} use:tip={t("refresh")}><Icon name="refresh" size={15} /></button>
</div>

{#if quick.length}
  <div class="quick" style="grid-template-columns: repeat({quick.length}, minmax(0, 1fr));">
    {#each quick as a (a.key)}
      <button class="qa" class:red={a.red} class:on={a.active} disabled={!a.ok} onclick={() => press(a)}>
        <Icon name={a.icon} size={17} />
        <span>{label(a)}</span>
      </button>
    {/each}
  </div>
{/if}

{#if p.self}
  <div class="note-line"><Icon name="user" size={14} />{t("selfOnly")}</div>
{:else if !p.canAct}
  <div class="note-line warn"><Icon name="shield" size={14} />{t("outranked")}</div>
{:else if !on}
  <div class="note-line"><Icon name="clock" size={14} />{t("offlineNote")}</div>
{/if}

<div class="ptabs">
  <div style="width: calc({tabs.length * 110} * var(--u))"><Seg options={tabs} bind:value={tab} /></div>
  {#if data.chars.length > 1}
    <div class="chars">
      {#each data.chars as ch (ch.identifier)}
        <button class="char" class:on={c && c.identifier === ch.identifier} onclick={() => onchar(ch.identifier)}>
          {ch.char_name ?? ch.identifier}
          {#if data.current === ch.identifier}<span class="pill ok">{t("current")}</span>{/if}
        </button>
      {/each}
    </div>
  {/if}
</div>

<div class="pbody scroll">
  {#if shot}
    <div class="shot">
      {#if shot.src}
        <img src={shot.src} alt="" />
      {:else if shot.error}
        <div class="wait"><Icon name="alert" size={14} />{t("shotFailed", shot.error)}</div>
      {:else}
        <div class="wait"><i class="pulse"></i>{t("shotWaiting")}</div>
      {/if}
      <div class="bar">
        <span class="cap">{t("screenshot")}</span>
        <button class="btn small" onclick={() => delete shared.shots[p.license]}>{t("dismiss")}</button>
      </div>
    </div>
  {/if}

  {#if tab === "overview"}
    {#if c}
      <div class="tiles">
        {#each c.accounts as a (a.name)}
          <div class="tile">
            <span class="cap">{a.label}</span>
            {#key a.money}<span class="big num">{num(a.money)}</span>{/key}
            {#if can("money.edit") && editable}
              <span class="edit"><button class="btn small icon" use:tip={t("editMoney")} onclick={() => open("money", { accounts: c.accounts, account: a.name, identifier: c.identifier, offline: !inGameChar, label: inGameChar ? null : charName(c.identifier) })}><Icon name="pencil" size={13} /></button></span>
            {/if}
          </div>
        {/each}
        <div class="tile">
          <span class="cap">{t("job")}</span>
          <span class="big small">{c.job ?? "-"}</span>
          {#if can("job.set") && editable}
            <span class="edit"><button class="btn small icon" use:tip={t("setJob")} onclick={() => open("job", { job: c.jobName, grade: c.jobGrade, identifier: c.identifier, offline: !inGameChar, label: inGameChar ? null : charName(c.identifier) })}><Icon name="briefcase" size={13} /></button></span>
          {/if}
        </div>
        <div class="tile">
          <span class="cap">{t("role")}</span>
          <span class="big small">{p.roleLabel ?? t("noRole")}</span>
          {#if can("staff.manage") && acts}
            <span class="edit"><button class="btn small icon" use:tip={t("setRole")} onclick={() => open("role", { role: p.role ?? "" })}><Icon name="crown" size={13} /></button></span>
          {/if}
        </div>
      </div>
    {/if}

    <div>
      <div class="sec"><span class="cap">{t("identifiers")}</span><span class="rule"></span></div>
      <div class="idgrid">
        {#each p.ids as id (id.kind)}
          <button class="idrow" disabled={!id.value} onclick={() => copy(id.value)} use:tip={id.value ? (copied === id.value ? t("copied") : t("copy")) : ""}>
            <span class="pill {kindOf(id)}">{id.kind}</span>
            <span class="v" class:none={!id.value}>{id.value ?? "-"}</span>
            {#if id.value}
              <span class="swap" class:done={copied === id.value}>
                <span class="a"><Icon name="copy" size={13} /></span>
                <span class="b"><Icon name="check" size={13} /></span>
              </span>
            {:else}<span></span>{/if}
          </button>
        {/each}
      </div>
    </div>
    <div class="note-line" class:warn={!p.hwid}><Icon name="key" size={14} />{p.hwid > 0 ? t("hwid", p.hwid) : t("noHwid")}</div>
    {#if can("screenshot")}
      {#key p.license}
        <Photos license={p.license} {say} />
      {/key}
    {/if}
  {:else if tab === "inventory"}
    {#if c}
      {#key c.identifier}
        <CharEdit {ctx} license={p.license} char={c} {editable} live={inGameChar} {say} onupdated={updated} />
      {/key}
    {:else}
      <p class="hint">{t("noChar")}</p>
    {/if}
  {:else if tab === "storage"}
    {#if c}
      {#key c.identifier}
        <Storage {ctx} license={p.license} char={c} canEdit={can("storage.edit") && selfOk} {say} />
      {/key}
    {:else}
      <p class="hint">{t("noChar")}</p>
    {/if}
  {:else if tab === "vehicles"}
    {#if !c || c.vehicles.length === 0}
      <p class="hint">{t("noVehicles")}</p>
    {:else}
      {#if canPick}
        <div class="vbar">
          <span class="cap grow">{picks.length ? t("picked", picks.length) : t("vehPickHint")}</span>
          {#if canStore}
            <button class="btn" disabled={vbusy || lost === 0} onclick={() => vehicles("store", true)} use:tip={t("vehLostHint")}><Icon name="garage" size={13} />{t("vehStoreLost", lost)}</button>
            <button class="btn primary" disabled={vbusy || picks.length === 0} onclick={() => vehicles("store")}><Icon name="garage" size={13} />{t("vehStorePicked")}</button>
          {/if}
          {#if canImpound}
            <Hold label={t("vehImpound", picks.length)} ms={900} disabled={vbusy || picks.length === 0} ondone={() => vehicles("impound")} />
          {/if}
          {#if canDrop}
            <Hold label={t("vehDelete", picks.length)} danger ms={1200} disabled={vbusy || picks.length === 0} ondone={() => vehicles("remove")} />
          {/if}
        </div>
        {#if canMove && picks.length > 0}
          <div class="vbar">
            <input class="input grow" bind:value={moveTo} maxlength="80" placeholder={t("vehMoveTo")} spellcheck="false" onkeydown={(e) => e.key === "Enter" && move(false)} />
            {#if moveFound}
              <span class="cap">{moveFound.id ? `${moveFound.name} [${moveFound.id}]` : moveFound.name || moveFound.identifier}</span>
              <Hold label={t("vehMove", picks.length)} ms={900} disabled={vbusy} ondone={() => move(true)} />
            {:else}
              <button class="btn" disabled={vbusy || !moveTo.trim()} onclick={() => move(false)}><Icon name="search" size={13} />{t("vehFind")}</button>
            {/if}
          </div>
        {/if}
      {/if}
      <div class="rows">
        {#each c.vehicles as v (v.plate)}
          {@const e = expiry(v)}
          {#if canPick}
            <button class="vrow pick" class:on={picks.includes(v.plate)} onclick={() => togglePick(v.plate)}>
              <span class="box"><Icon name="check" size={11} /></span>
              <span class="plate">{v.plate}</span>
              <span class="who"><span class="n">{v.label ?? v.model ?? "-"}</span><span class="c">{v.parking ?? v.type ?? ""}</span></span>
              {#if e}<span class="pill {e.cls}">{e.text}</span>{:else}<span></span>{/if}
              {#if v.pound}<span class="pill dead">{t("pound")}</span>{:else if v.stored}<span class="pill ok">{t("stored")}</span>{:else}<span class="pill warn">{t("out")}</span>{/if}
            </button>
          {:else}
            <div class="vrow">
              <span class="plate">{v.plate}</span>
              <span class="who"><span class="n">{v.label ?? v.model ?? "-"}</span><span class="c">{v.parking ?? v.type ?? ""}{e ? `, ${e.text}` : ""}</span></span>
              {#if v.pound}<span class="pill dead">{t("pound")}</span>{:else if v.stored}<span class="pill ok">{t("stored")}</span>{:else}<span class="pill warn">{t("out")}</span>{/if}
            </div>
          {/if}
        {/each}
      </div>
    {/if}
  {:else if tab === "history"}
    {#key p.license}
      <History license={p.license} {onpick} {say} />
    {/key}
  {:else}
    <div class="cols2">
      <div>
        <div class="sec"><span class="cap">{t("bans")}</span><span class="rule"></span></div>
        {#if data.bans.length === 0}
          <p class="hint">{t("noBans")}</p>
        {:else}
          <div class="rows">
            {#each data.bans as b (b.id)}
              {@const s = banState(b)}
              <div class="rec">
                <div class="top">
                  <span class="pill {s.cls}">#{b.id} {s.text}</span>
                  <span class="when">{date(b.created_at)}</span>
                </div>
                <div class="text">{b.reason}</div>
                <div class="top">
                  <span class="meta">{b.expires_at ? t("until", date(b.expires_at)) : t("permanent")} · {t("by", b.by_name ?? "-")}</span>
                  {#if banActive(b) && can("unban")}
                    <button class="btn small" style="margin-left:auto" onclick={() => open("unban", { id: b.id, subject: `#${b.id} ${b.reason}` })}>{t("confirmUnban")}</button>
                  {/if}
                </div>
              </div>
            {/each}
          </div>
        {/if}
      </div>
      <div>
        <div class="sec"><span class="cap">{t("warnings")}</span><span class="rule"></span></div>
        {#if data.notes.length === 0}
          <p class="hint">{t("noNotes")}</p>
        {:else}
          <div class="rows">
            {#each data.notes as n (n.id)}
              <div class="rec">
                <div class="top">
                  <span class="pill {n.kind === 'warn' ? 'warn' : 'mute'}">{n.kind === "warn" ? t("a_warn") : t("a_note")}</span>
                  <span class="when">{date(n.created_at)}</span>
                </div>
                <div class="text">{n.text}</div>
                <div class="meta">{t("by", n.by_name ?? "-")}</div>
              </div>
            {/each}
          </div>
        {/if}
      </div>
    </div>
  {/if}
</div>
