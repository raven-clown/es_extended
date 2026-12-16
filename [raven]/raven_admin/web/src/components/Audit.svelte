<script>
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import { t, date, errorText } from "../lib/i18n.js";

  let { onpick, say } = $props();

  let q = $state("");
  let player = $state("");
  let rows = $state(null);
  let more = $state(false);
  let busy = $state(false);
  let open = $state(null);
  let timer;

  $effect(() => {
    q;
    player;
    clearTimeout(timer);
    timer = setTimeout(() => load(false), 300);
    return () => clearTimeout(timer);
  });

  async function load(next) {
    if (busy && next) return;
    busy = true;
    const before = next && rows?.length ? rows[rows.length - 1].id : undefined;
    const res = await call("audit", { q: q.trim(), player: player.trim(), before });
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    rows = next ? [...rows, ...res.rows] : res.rows;
    more = res.more;
  }

  function who(p) {
    if (!p) return "";
    return p.char && p.char !== p.name ? `${p.name} (${p.char})` : (p.name ?? p.license ?? "");
  }

  function line(r) {
    let s = who(r.by);
    if (r.target) s += ` ${t("auditOn")} ${who(r.target)}`;
    if (r.message) s += `: ${r.message}`;
    return s;
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: 1">
    <div class="stack">
      <div style="display: grid; grid-template-columns: 1fr 1fr; gap: calc(8 * var(--u))">
        <div class="search">
          <span class="lead"><Icon name="search" size={14} /></span>
          <input class="input" bind:value={q} maxlength="100" placeholder={t("auditText")} spellcheck="false" />
        </div>
        <div class="search">
          <span class="lead"><Icon name="user" size={14} /></span>
          <input class="input" bind:value={player} maxlength="64" placeholder={t("auditPlayer")} spellcheck="false" />
        </div>
      </div>
      {#if rows === null}
        <p class="hint">{t("loading")}</p>
      {:else if rows.length === 0}
        <div class="empty small"><span class="ring"><Icon name="clock" size={20} /></span>{t("auditNone")}</div>
      {:else}
        <div class="rows">
          {#each rows as r (r.id)}
            <div class="rec arow" class:on={open === r.id}>
              <button class="head" onclick={() => (open = open === r.id ? null : r.id)}>
                <span class="top">
                  <span class="pill">{r.event.replace(/_/g, " ")}</span>
                  <span class="n">{r.title}</span>
                  <span class="when">{date(r.time)}</span>
                </span>
                <span class="meta">{line(r)}</span>
              </button>
              {#if open === r.id}
                {#if r.fields?.length}
                  <div class="fields">
                    {#each r.fields as f, i (i)}
                      <span class="f"><span class="k">{f.name}</span><span class="v">{f.value}</span></span>
                    {/each}
                  </div>
                {/if}
                <div class="links">
                  {#if r.by?.license}<button class="btn small" onclick={() => onpick(r.by.license)}>{t("auditStaff")}</button>{/if}
                  {#if r.target?.license}<button class="btn small" onclick={() => onpick(r.target.license)}>{t("auditTarget")}</button>{/if}
                </div>
              {/if}
            </div>
          {/each}
        </div>
        {#if more}
          <button class="btn" disabled={busy} onclick={() => load(true)}>{t("auditMore")}</button>
        {/if}
      {/if}
    </div>
  </div>
</div>

<style>
  .arow {
    transition: border-color var(--dur) var(--ease);
  }

  .head {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
    text-align: left;
    cursor: pointer;
  }

  .head > .top {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }

  .head > .top > .when {
    margin-left: auto;
    font-size: calc(10 * var(--u));
    color: var(--muted);
  }

  .head > .meta {
    font-size: calc(10 * var(--u));
    color: var(--muted);
  }

  .arow.on {
    border-color: rgba(var(--accent-rgb), 0.5);
  }

  .n {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: #fff;
  }

  .fields {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: calc(6 * var(--u));
  }

  .f {
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    min-width: 0;
  }

  .k {
    font-size: calc(9 * var(--u));
    color: var(--muted);
  }

  .v {
    font-size: calc(11 * var(--u));
    color: #fff;
    word-break: break-word;
  }

  .links {
    display: flex;
    gap: calc(6 * var(--u));
  }
</style>
