<script>
  import Icon from "./Icon.svelte";
  import Seg from "./Seg.svelte";
  import { call } from "../lib/nui.js";
  import { t, ago, errorText } from "../lib/i18n.js";

  let { ctx, version, onpick, onaction, oncount, say } = $props();

  let which = $state("open");
  let rows = $state(null);
  let current = $state(null);
  let answer = $state("");
  let busy = $state(false);

  const sel = $derived(rows?.find((r) => r.id === current) ?? null);

  $effect(() => {
    version;
    which;
    load();
  });

  async function load() {
    const res = await call("reports", { closed: which === "closed" });
    if (!res || !res.ok) return say(errorText(res?.error), true);
    rows = res.rows;
    oncount(res.open);
    if (current && !rows.some((r) => r.id === current)) current = null;
  }

  async function act(name, payload, after) {
    if (busy) return;
    busy = true;
    const res = await call(name, payload);
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    after?.();
    load();
  }

  function claim(take = false) {
    act("reportClaim", { id: sel.id, take });
  }

  function close() {
    act("reportClose", { id: sel.id, answer: answer.trim() }, () => {
      answer = "";
      current = null;
      say(t("reportClosed"));
    });
  }

  function go(kind) {
    onaction({ kind, license: sel.license });
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: none; width: calc(420 * var(--u))">
    <div class="sec">
      <Seg options={[{ value: "open", label: t("reportsOpen") }, { value: "closed", label: t("reportsClosed") }]} bind:value={which} />
      <span class="rule"></span>
      {#if rows}<span class="cap">{rows.length}</span>{/if}
    </div>
    {#if rows === null}
      <p class="hint">{t("loading")}</p>
    {:else if rows.length === 0}
      <div class="empty small"><span class="ring"><Icon name="note" size={20} /></span>{which === "open" ? t("reportsNone") : t("reportsNoneClosed")}</div>
    {:else}
      <div class="rows">
        {#each rows as r (r.id)}
          <button class="rec pickrec" class:on={current === r.id} onclick={() => (current = r.id)}>
            <span class="top">
              <span class="cap">#{r.id}</span>
              <span class="n">{r.name}</span>
              {#if r.online}<span class="idtag">{r.online}</span>{/if}
              {#if r.closed}<span class="pill mute">{r.closedBy}</span>{:else if r.claimedBy}<span class="pill" class:ok={r.mine}>{r.claimedBy}</span>{/if}
              <span class="when">{ago(r.closed ?? r.created)}</span>
            </span>
            <span class="text clamp">{r.text}</span>
          </button>
        {/each}
      </div>
    {/if}
  </div>

  <div class="panel pad scroll" style="flex: 1">
    {#if sel}
      <div class="stack">
        <div>
          <div class="sec"><span class="cap">{t("report")} #{sel.id}</span><span class="rule"></span><span class="cap">{ago(sel.created)}</span></div>
          <div class="rec">
            <span class="top"><span class="n">{sel.name}</span>{#if sel.online}<span class="idtag">{sel.online}</span>{:else}<span class="pill mute">{t("offline")}</span>{/if}</span>
            <span class="text">{sel.text}</span>
            {#if sel.answer}<span class="meta">{t("reportAnswer")}: {sel.answer}</span>{/if}
          </div>
        </div>
        <div class="chiprow" style="gap: calc(8 * var(--u))">
          <button class="btn" onclick={() => onpick(sel.license)}><Icon name="user" size={13} />{t("a_profile")}</button>
          {#if sel.online && ctx.can("teleport")}
            <button class="btn" disabled={busy} onclick={() => go("goto")}><Icon name="pin" size={13} />{t("a_goto")}</button>
            <button class="btn" disabled={busy} onclick={() => go("bring")}><Icon name="bring" size={13} />{t("a_bring")}</button>
          {/if}
          {#if sel.online && ctx.can("spectate")}
            <button class="btn" disabled={busy} onclick={() => go("spectate")}><Icon name="eye" size={13} />{t("a_spectate")}</button>
          {/if}
        </div>
        {#if !sel.closed}
          <div class="field">
            {#if !sel.claimedBy}
              <button class="btn primary" disabled={busy} onclick={() => claim(false)}><Icon name="check" size={13} />{t("reportClaim")}</button>
            {:else if !sel.mine}
              <button class="btn" disabled={busy} onclick={() => claim(true)}>{t("reportTake", sel.claimedBy)}</button>
            {/if}
            <textarea class="input" bind:value={answer} maxlength="256" placeholder={t("reportAnswerHint")}></textarea>
            <button class="btn" class:primary={answer.trim().length > 0} disabled={busy} onclick={close}><Icon name="send" size={13} />{answer.trim() ? t("reportReply") : t("reportCloseOnly")}</button>
          </div>
        {/if}
      </div>
    {:else}
      <div class="empty"><span class="ring"><Icon name="note" size={22} /></span>{t("reportPick")}</div>
    {/if}
  </div>
</div>

<style>
  .pickrec {
    text-align: left;
    cursor: pointer;
    transition: border-color var(--dur) var(--ease), background var(--dur) var(--ease);
  }

  .pickrec.on {
    border-color: rgba(var(--accent-rgb), 0.6);
    background: rgba(var(--accent-rgb), 0.06);
  }

  .n {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: #fff;
  }

  .clamp {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
</style>
