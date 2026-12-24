<script>
  import { untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Said from "../Said.svelte";
  import { admin, freeze } from "../../lib/admin.svelte.js";
  import { bank, dateOf, t } from "../../lib/bank.svelte.js";
  import { clock, fill } from "../../lib/format.js";

  let { account } = $props();

  let reason = $state("");
  let line = $state(null);

  const frozen = $derived(account.frozen != null);
  const still = $derived(!frozen && (account.closed || !bank.features.freeze));
  let was = $state({ why: "", since: 0 });

  $effect(() => {
    if (account.frozen != null) was = { why: account.frozen, since: account.since };
  });

  $effect(() => {
    void account.number;
    untrack(() => {
      reason = "";
      line = null;
    });
  });

  async function send(text) {
    line = null;
    const number = account.number;
    const said = await freeze(text);
    if (number !== account.number) return;
    line = said;
    if (!said) reason = "";
  }

  function submit(e) {
    e.preventDefault();
    if (reason.trim()) send(reason.trim());
  }
</script>

<div class="hold">
  <p class="side rest" class:on={still} inert={!still}><Icon name={account.closed ? "x" : "check"} size={22} />{t(account.closed ? "admin_closed_text" : "admin_free")}</p>
  <form class="side" class:on={!frozen && !still} inert={frozen || still} onsubmit={submit}>
    <h3>{t("admin_freeze")}</h3>
    <p>{t("admin_freeze_text")}</p>
    <input class="field" maxlength="120" placeholder={t("admin_reason")} aria-label={t("admin_reason")} bind:value={reason} />
    <button type="submit" class="act bad" disabled={admin.busy || !reason.trim()}><Icon name="close" />{t("admin_do_freeze")}</button>
  </form>
  <div class="side" class:on={frozen} inert={!frozen}>
    <h3 class="red"><Icon name="close" size={17} />{was.since ? fill(t("admin_since"), `${dateOf(was.since)} ${clock(new Date(was.since * 1000))}`) : t("frozen")}</h3>
    <p class="why">{was.why || t("admin_no_reason")}</p>
    {#if bank.features.freeze}<button type="button" class="act" disabled={admin.busy} onclick={() => send()}><Icon name="check" />{t("admin_do_thaw")}</button>{/if}
  </div>
  <div class="said"><Said {line} /></div>
</div>

<style>
  .hold {
    position: relative;
    flex-shrink: 0;
    height: calc(222 * var(--u));
    padding-top: calc(12 * var(--u));
    border-top: calc(1 * var(--u)) solid var(--line);
  }
  .side {
    position: absolute;
    inset: calc(12 * var(--u)) 0 calc(44 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .side.on {
    opacity: 1;
    pointer-events: auto;
  }
  h3,
  p {
    margin: 0;
  }
  h3 {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .red {
    color: #ff9c9c;
  }
  p {
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .rest {
    align-items: center;
    justify-content: center;
    font-size: calc(13.5 * var(--u));
    text-align: center;
  }
  .why {
    flex: 1 1 0;
    min-height: 0;
    overflow-y: auto;
    font-size: calc(14 * var(--u));
    line-height: 1.55;
    color: var(--text);
    overflow-wrap: anywhere;
    user-select: text;
  }
  .act {
    flex-shrink: 0;
    margin-top: auto;
  }
  .said {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(39 * var(--u));
    overflow: hidden;
  }
  @media (prefers-reduced-motion: reduce) {
    .side {
      transition: none;
    }
  }
</style>
