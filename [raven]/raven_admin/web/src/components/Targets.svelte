<script>
  import { onMount, untrack } from "svelte";
  import { flip } from "svelte/animate";
  import { flipMotion, cardIn, cardOut } from "../lib/motion.js";
  import Seg from "./Seg.svelte";
  import Icon from "./Icon.svelte";
  import Avatar from "./Avatar.svelte";
  import { call } from "../lib/nui.js";
  import { t } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";
  import { aim, pickKey, live as shared } from "../lib/state.svelte.js";

  let { ctx, say, allowOne = true, allowOffline = false, active = true } = $props();

  let who = $state("");
  let people = $state([]);
  let scope = $state("online");
  const scopes = $derived([
    { value: "online", label: t("scopeOnline") },
    { value: "all", label: t("scopeAll") },
  ]);
  const wide = $derived(allowOffline && scope === "all");
  let nearBusy = $state(false);
  let findTimer;
  let nearTimer;
  let seq = 0;
  let nearSeq = 0;

  const STEPS = [5, 10, 20, 30, 50, 100, 150, 250];
  const steps = $derived(STEPS.filter((s) => s <= (ctx.limits.radius ?? 250)));

  const modes = $derived([
    ...(allowOne ? [{ value: "one", label: t("toOne") }] : []),
    { value: "list", label: t("toPick") },
    { value: "near", label: t("toNear") },
    ...(ctx.can("everyone") ? [{ value: "all", label: t("toAll") }] : []),
  ]);

  function settle() {
    if (!allowOne && aim.mode === "one") {
      if (aim.one?.id && !aim.picked.some((x) => x.id === aim.one.id)) aim.picked.push({ id: aim.one.id, license: aim.one.license, name: aim.one.name });
      aim.mode = "list";
    }
    if (aim.mode === "all" && !ctx.can("everyone")) aim.mode = "list";
  }

  untrack(settle);

  $effect(() => {
    if (active) untrack(settle);
  });

  async function find() {
    const id = ++seq;
    const text = who.trim();
    if (wide && text.length >= 2) {
      const res = await call("search", { text });
      if (id !== seq) return;
      people = res && res.ok ? res.rows.map((r) => ({ license: r.license, name: r.name, char: r.char, id: r.online ?? null, avatar: r.avatar })) : [];
      return;
    }
    const res = await call("online", { page: 1, filter: text });
    if (id !== seq) return;
    people = res && res.ok ? res.rows : [];
  }

  function changeScope() {
    people = [];
    find();
  }

  function onFind() {
    clearTimeout(findTimer);
    findTimer = setTimeout(find, 220);
  }

  async function scan() {
    const id = ++nearSeq;
    nearBusy = true;
    const res = await call("nearby", { radius: aim.radius });
    if (id !== nearSeq) return;
    nearBusy = false;
    aim.near = res && res.ok ? res.rows : [];
  }

  function setRadius(r) {
    aim.radius = r;
    clearTimeout(nearTimer);
    nearTimer = setTimeout(scan, 200);
  }

  function pickOne(r) {
    aim.one = { license: r.license, name: r.name, id: r.id ?? null, avatar: shared.avatars[r.license] ?? r.avatar };
  }

  function entry(r) {
    return { id: r.id ?? null, license: r.license, name: r.name };
  }

  function has(r) {
    const k = pickKey(r);
    return aim.picked.some((x) => pickKey(x) === k || (r.license && x.license === r.license));
  }

  function toggle(r) {
    const k = pickKey(r);
    const at = aim.picked.findIndex((x) => pickKey(x) === k || (r.license && x.license === r.license));
    if (at >= 0) aim.picked.splice(at, 1);
    else if (aim.picked.length >= ctx.limits.players) say(t("pickedMax", ctx.limits.players), true);
    else aim.picked.push(entry(r));
  }

  function pickAllShown() {
    for (const r of people) {
      if (aim.picked.length >= ctx.limits.players) return say(t("pickedMax", ctx.limits.players), true);
      if (!has(r)) aim.picked.push(entry(r));
    }
  }

  function nearToPicks() {
    for (const r of aim.near) {
      if (aim.picked.length >= ctx.limits.players) break;
      if (!has(r)) aim.picked.push(entry(r));
    }
    aim.mode = "list";
  }

  function isOn(r) {
    return aim.mode === "one" ? aim.one?.license === r.license : has(r);
  }

  $effect(() => {
    if (active && aim.mode === "near") untrack(scan);
  });

  onMount(find);
</script>

<div class="targets">
  <Seg options={modes} bind:value={aim.mode} />

  <div class="slot" class:warn={aim.mode === "all"}>
    {#if aim.mode === "all"}
      <span class="glyph"><Icon name="users" size={15} /></span>
      <span class="who"><span class="n">{t("allTitle", ctx.counts.online)}</span><span class="c">{t("allSub")}</span></span>
    {:else if aim.mode === "near"}
      <span class="glyph" class:spin={nearBusy}><Icon name="radar" size={15} /></span>
      <span class="who"><span class="n">{t("nearTitle", aim.radius)}</span><span class="c">{t("nearCount", aim.near.length)}</span></span>
      <button class="btn small icon" onclick={scan} use:tip={t("rescan")}><Icon name="refresh" size={13} /></button>
    {:else if aim.mode === "one"}
      {#if aim.one}
        <Avatar url={aim.one.avatar} name={aim.one.name} size={26} />
        <span class="who"><span class="n">{aim.one.name}</span><span class="c">{aim.one.charName ? t("charOf", aim.one.charName) : aim.one.id ? t("idTag", aim.one.id) : t("offline")}</span></span>
        <button class="x" onclick={() => (aim.one = null)} use:tip={t("unpick")}><Icon name="x" size={13} /></button>
      {:else}
        <span class="glyph dim"><Icon name="user" size={15} /></span>
        <span class="who"><span class="n muted">{t("slotOne")}</span><span class="c">{t("slotOneSub")}</span></span>
      {/if}
    {:else}
      <span class="count" class:on={aim.picked.length}>{aim.picked.length}</span>
      <div class="strip" onwheel={(e) => { e.currentTarget.scrollLeft += e.deltaY; }}>
        {#each aim.picked as x (pickKey(x))}
          <button class="chip on" class:off={!x.id} onclick={() => toggle(x)}>{x.name}<span class="id">{x.id ?? t("offShort")}</span><Icon name="x" size={10} /></button>
        {:else}
          <span class="muted">{t("slotList")}</span>
        {/each}
      </div>
      <button class="btn small" disabled={!aim.picked.length} onclick={() => (aim.picked = [])}>{t("clearPicks")}</button>
    {/if}
  </div>

  {#if aim.mode === "all"}
    <div class="tbody center">
      <span class="ring"><Icon name="globe" size={22} /></span>
      <p class="hint warn">{t("allWarn", ctx.counts.online)}</p>
    </div>
  {:else if aim.mode === "near"}
    <div class="tbody">
      <div class="radius">
        {#each steps as s (s)}
          <button class="chip" class:on={aim.radius === s} onclick={() => setRadius(s)}>{s} m</button>
        {/each}
      </div>
      <div class="scroll tlist">
        {#each aim.near as r (r.id)}
          <div class="check on static near" animate:flip={flipMotion} in:cardIn out:cardOut>
            <span class="box"><Icon name="check" size={11} /></span>
            <span class="who"><span class="n">{r.name}</span></span>
            <span class="dist">{r.dist} m</span>
            <span class="idtag">{r.id}</span>
          </div>
        {:else}
          <p class="hint">{nearBusy ? t("loading") : t("nearEmpty")}</p>
        {/each}
      </div>
      <button class="btn small" disabled={!aim.near.length} onclick={nearToPicks}><Icon name="check" size={12} />{t("nearToPick")}</button>
    </div>
  {:else}
    <div class="tbody">
      <div class="findrow">
        {#if allowOffline}
          <div class="scope"><Seg options={scopes} bind:value={scope} onchange={changeScope} /></div>
        {/if}
        <div class="search">
          <span class="lead"><Icon name="search" size={14} /></span>
          <input class="input" bind:value={who} oninput={onFind} placeholder={wide ? t("findAnyone") : t("findPlayer")} spellcheck="false" />
          <button class="clear" class:gone={aim.mode !== "list" || !people.length} onclick={pickAllShown} use:tip={t("pickShown")}><Icon name="check" size={13} /></button>
        </div>
      </div>
      <div class="scroll tlist">
        {#each people as r (r.license)}
          <button class="check" class:on={isOn(r)} onclick={() => (aim.mode === "one" ? pickOne(r) : toggle(r))} animate:flip={flipMotion} in:cardIn out:cardOut>
            <span class="box"><Icon name="check" size={11} /></span>
            <Avatar url={shared.avatars[r.license] ?? r.avatar} name={r.name} size={22} />
            <span class="who"><span class="n">{r.name}</span></span>
            {#if r.id}<span class="idtag">{r.id}</span>{:else}<span class="idtag off">{t("offShort")}</span>{/if}
          </button>
        {:else}
          <p class="hint">{wide ? (who.trim().length >= 2 ? t("noMatch") : t("findAnyoneHint")) : t("noOnline")}</p>
        {/each}
      </div>
    </div>
  {/if}
</div>
