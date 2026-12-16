<script>
  import { onMount } from "svelte";
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import { t, ago, errorText } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { ctx, onpick, onaction, say } = $props();

  let loading = $state(true);
  let hideHandled = $state(false);

  const rows = $derived(hideHandled ? shared.flags.filter((r) => !r.handled) : shared.flags);

  onMount(async () => {
    shared.unseen = 0;
    const res = await call("flags");
    loading = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    shared.flags = res.rows;
  });

  $effect(() => {
    shared.flags.length;
    shared.unseen = 0;
  });

  function subject(r) {
    return r.online ? `${r.name} [${r.online}]` : r.name;
  }

  function act(kind, r) {
    onaction({ kind, license: r.license, subject: subject(r), online: r.online });
  }

  async function handled(r) {
    const res = await call("flagHandled", { id: r.id });
    if (!res || !res.ok) return say(errorText(res?.error), true);
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: 1">
    <div class="sec">
      <span class="cap">{t("feedTitle")}</span><span class="rule"></span>
      <button class="btn small" class:primary={hideHandled} onclick={() => (hideHandled = !hideHandled)}>{t("feedHideHandled")}</button>
    </div>
    <p class="hint" style="margin-bottom: calc(10 * var(--u))">{t("feedHint")}</p>
    {#if loading}
      <p class="hint">{t("loading")}</p>
    {:else if rows.length === 0}
      <div class="empty small"><span class="ring"><Icon name="radar" size={20} /></span>{t("feedNone")}</div>
    {:else}
      <div class="rows">
        {#each rows as r (r.id)}
          <div class="rec frow" class:done={r.handled}>
            <span class="top">
              <span class="pill warn">{r.reason}</span>
              {#if r.count > 1}<span class="cap">{t("feedTimes", r.count)}</span>{/if}
              <span class="n">{r.name}</span>
              {#if r.online}<span class="idtag">{r.online}</span>{:else}<span class="pill mute">{t("offline")}</span>{/if}
              {#if r.handled}<span class="pill ok">{t("feedHandledBy", r.handled)}</span>{/if}
              <span class="when">{ago(r.time)}</span>
            </span>
            {#if r.detail}<span class="meta">{r.detail}</span>{/if}
            <span class="acts">
              {#if r.license}<button class="btn small" onclick={() => onpick(r.license)}><Icon name="user" size={12} />{t("a_profile")}</button>{/if}
              {#if r.online && ctx.can("spectate")}<button class="btn small" onclick={() => act("spectate", r)}><Icon name="eye" size={12} />{t("a_spectate")}</button>{/if}
              {#if r.license && ctx.can("warn")}<button class="btn small" onclick={() => act("warn", r)}><Icon name="alert" size={12} />{t("a_warn")}</button>{/if}
              {#if r.online && ctx.can("kick")}<button class="btn small" onclick={() => act("kick", r)}><Icon name="door" size={12} />{t("a_kick")}</button>{/if}
              {#if r.license && ctx.can("ban")}<button class="btn small danger" onclick={() => act("ban", r)}><Icon name="ban" size={12} />{t("a_ban")}</button>{/if}
              {#if !r.handled}<button class="btn small" onclick={() => handled(r)}><Icon name="check" size={12} />{t("feedMark")}</button>{/if}
            </span>
          </div>
        {/each}
      </div>
    {/if}
  </div>
</div>

<style>
  .frow {
    transition: opacity var(--dur) var(--ease);
  }

  .frow.done {
    opacity: 0.55;
  }

  .n {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: #fff;
  }

  .acts {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
  }
</style>
