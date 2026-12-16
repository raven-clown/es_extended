<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import Seg from "./Seg.svelte";
  import Picker from "./Picker.svelte";
  import Hold from "./Hold.svelte";
  import { call } from "../lib/nui.js";
  import { t, num, errorText } from "../lib/i18n.js";

  let { ctx, say } = $props();

  let kind = $state("item");
  let name = $state("");
  let places = $state(untrack(() => ({ players: true, vaults: Boolean(ctx.boxes?.vault), trunks: Boolean(ctx.boxes?.trunk) })));
  let counted = $state(null);
  let busy = $state(false);

  const kinds = $derived([
    { value: "item", label: t("catalogItems") },
    { value: "weapon", label: t("catalogWeapons") },
  ]);
  const options = $derived((kind === "item" ? ctx.items : ctx.weapons).map((x) => ({ value: x.name, label: x.label, hint: x.name })));

  function typed(q) {
    if (!/^[A-Za-z0-9_.-]{1,64}$/.test(q)) return null;
    return kind === "weapon" ? q.toUpperCase() : q;
  }
  const placeList = $derived([
    { key: "players", icon: "users", label: t("purgePlayers"), show: true },
    { key: "vaults", icon: "vault", label: t("purgeVaults"), show: Boolean(ctx.boxes?.vault) },
    { key: "trunks", icon: "car", label: t("purgeTrunks"), show: Boolean(ctx.boxes?.trunk) },
  ].filter((p) => p.show));
  const any = $derived(placeList.some((p) => places[p.key]));
  const sig = $derived(`${kind}|${name}|${places.players}|${places.vaults}|${places.trunks}`);
  const fresh = $derived(counted && counted.sig === sig);
  const total = $derived(fresh ? sum(counted.result) : 0);

  function sum(r) {
    return (r.players?.total ?? 0) + (r.vaults?.total ?? 0) + (r.trunks?.total ?? 0);
  }

  function payload(dry) {
    return { kind, name, places: { players: places.players, vaults: places.vaults, trunks: places.trunks }, dry, confirm: !dry };
  }

  async function count() {
    if (busy || !name || !any) return;
    busy = true;
    const at = sig;
    const res = await call("purge", payload(true));
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    counted = { sig: at, result: res.result };
  }

  async function purge() {
    if (busy || !fresh || total === 0) return;
    busy = true;
    const res = await call("purge", payload(false));
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    const skipped = res.result.players?.skipped ?? 0;
    say(skipped > 0 ? t("purgeSkipped", num(sum(res.result)), skipped) : t("purgeDone", num(sum(res.result))), skipped > 0);
    counted = null;
  }

  function flip(key) {
    places[key] = !places[key];
  }

  function changeKind() {
    name = "";
  }
</script>

<div class="purge">
  <div class="sec"><span class="cap">{t("purge")}</span><span class="rule"></span></div>
  <p class="hint">{t("purgeHint")}</p>
  <div class="editor">
    <div class="erow">
      <div class="eseg narrow"><Seg options={kinds} bind:value={kind} onchange={changeKind} /></div>
      <div class="grow"><Picker {options} bind:value={name} placeholder={t("pickItemWeapon")} searchable custom={typed} /></div>
    </div>
    <div class="erow">
      {#each placeList as p (p.key)}
        <button class="chip place" class:on={places[p.key]} onclick={() => flip(p.key)}><Icon name={p.icon} size={13} />{p.label}</button>
      {/each}
      <span class="grow"></span>
      <button class="btn" disabled={busy || !name || !any} onclick={count}><Icon name="search" size={13} />{t("purgeCount")}</button>
    </div>
    <div class="pres">
      {#if !name}
        <span class="muted">{t("purgePick")}</span>
      {:else if !fresh}
        <span class="muted">{busy ? t("loading") : t("purgeNeedCount")}</span>
      {:else if total === 0}
        <span class="muted">{t("purgeNone")}</span>
      {:else}
        {#if counted.result.players}
          <span class="muted">{t("purgePlayers")}</span><b class="num">{num(counted.result.players.total)}</b>
          <span class="muted">({t("purgeWho", counted.result.players.online, counted.result.players.offline)})</span>
        {/if}
        {#if counted.result.vaults}<span class="muted">{t("purgeVaults")}</span><b class="num">{num(counted.result.vaults.total)}</b>{/if}
        {#if counted.result.trunks}<span class="muted">{t("purgeTrunks")}</span><b class="num">{num(counted.result.trunks.total)}</b>{/if}
      {/if}
    </div>
  </div>
  <div style="margin-top: calc(8 * var(--u))">
    <Hold danger ms={1600} disabled={busy || !fresh || total === 0} ondone={purge}>
      <Icon name="trash" size={13} />{fresh && total > 0 ? t("purgeHold", num(total)) : t("purgeHoldIdle")}
    </Hold>
  </div>
</div>
