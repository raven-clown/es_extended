<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import Skel from "./Skel.svelte";
  import { flip } from "svelte/animate";
  import { flipMotion, cardIn, cardOut } from "../lib/motion.js";
  import { call } from "../lib/nui.js";
  import { t, date, errorText } from "../lib/i18n.js";

  let { onpick, say, active = true } = $props();

  let q = $state("");
  let player = $state("");
  let rows = $state(null);
  let more = $state(false);
  let busy = $state(false);
  let open = $state(null);
  let timer;
  let seq = 0;
  let first = true;

  $effect(() => {
    q;
    player;
    clearTimeout(timer);
    timer = setTimeout(() => load(false), first ? 0 : 300);
    first = false;
    return () => clearTimeout(timer);
  });

  let wasActive = untrack(() => active);
  $effect(() => {
    if (active && !wasActive && rows) untrack(() => load(false));
    wasActive = active;
  });

  async function load(next) {
    if (busy && next) return;
    busy = true;
    const id = ++seq;
    const before = next && rows?.length ? rows[rows.length - 1].id : undefined;
    const res = await call("audit", { q: q.trim(), player: player.trim(), before });
    if (id !== seq) return;
    busy = false;
    if (!res || !res.ok) {
      if (rows === null) rows = [];
      return say(errorText(res?.error), true);
    }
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
  <div class="panel pad col" style="flex: 1; gap: calc(12 * var(--u))">
    <div style="display: grid; grid-template-columns: 1fr 1fr auto; align-items: center; gap: calc(8 * var(--u))">
      <div class="search">
        <span class="lead"><Icon name="search" size={14} /></span>
        <input class="input" bind:value={q} maxlength="100" placeholder={t("auditText")} spellcheck="false" />
      </div>
      <div class="search">
        <span class="lead"><Icon name="user" size={14} /></span>
        <input class="input" bind:value={player} maxlength="64" placeholder={t("auditPlayer")} spellcheck="false" />
      </div>
      <span class="updating" class:on={busy && rows !== null}><i class="pulse"></i>{t("updating")}</span>
    </div>
    <Skel ready={rows !== null} count={10} height={58}>
      {#if rows && rows.length === 0}
        <div class="empty small"><span class="ring"><Icon name="clock" size={20} /></span>{t("auditNone")}</div>
      {:else if rows}
        <div class="rows" style="padding: calc(1 * var(--u))">
          {#each rows as r (r.id)}
            {@const isOpen = open === r.id}
            <div class="rec arow t-acc" class:on={isOpen} data-open={isOpen ? "true" : "false"} animate:flip={flipMotion} in:cardIn out:cardOut>
              <button class="t-acc-head" aria-expanded={isOpen ? "true" : "false"} onclick={() => (open = isOpen ? null : r.id)}>
                <span class="top">
                  <span class="pill tiny">{r.event.replace(/_/g, " ")}</span>
                  <span class="n">{r.title}</span>
                  <span class="when">{date(r.time)}</span>
                  <span class="t-acc-chevron"><Icon name="chev" size={14} /></span>
                </span>
                <span class="meta">{line(r)}</span>
              </button>
              <div class="t-acc-panel">
                <div class="t-acc-panel-inner">
                  <div class="pad">
                    {#if r.fields?.length}
                      <div class="fields">
                        {#each r.fields as f, i (i)}
                          <span class="f"><span class="k">{f.name}</span><span class="v">{f.value}</span></span>
                        {/each}
                      </div>
                    {/if}
                    <div class="links">
                      {#if r.by?.license}<button class="btn small" tabindex={isOpen ? 0 : -1} onclick={() => onpick(r.by.license)}>{t("auditStaff")}</button>{/if}
                      {#if r.target?.license}<button class="btn small" tabindex={isOpen ? 0 : -1} onclick={() => onpick(r.target.license)}>{t("auditTarget")}</button>{/if}
                    </div>
                  </div>
                </div>
              </div>
            </div>
          {/each}
          {#if more}
            <button class="btn" class:pending={busy} onclick={() => load(true)} style="margin-top: calc(4 * var(--u))">{t("auditMore")}</button>
          {/if}
        </div>
      {/if}
    </Skel>
  </div>
</div>

<style>
  .when {
    margin-left: auto;
    font-size: calc(10 * var(--u));
    font-variant-numeric: tabular-nums;
    color: var(--muted);
  }

  .meta {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }

  .n {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text);
  }

  .fields {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: calc(8 * var(--u));
    padding: calc(10 * var(--u));
    border-radius: var(--r-control);
    background: var(--well);
  }

  .f {
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    min-width: 0;
  }

  .k {
    font-size: calc(9.5 * var(--u));
    color: var(--muted);
  }

  .v {
    font-size: calc(11 * var(--u));
    color: var(--text);
    word-break: break-word;
  }

  .links {
    display: flex;
    gap: calc(6 * var(--u));
  }
</style>
