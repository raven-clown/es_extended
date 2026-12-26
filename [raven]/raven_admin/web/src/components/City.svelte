<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import Skel from "./Skel.svelte";
  import Icon from "./Icon.svelte";
  import Hold from "./Hold.svelte";
  import { call, copyText } from "../lib/nui.js";
  import { t, ago, date, duration, num, errorText } from "../lib/i18n.js";
  import { tip } from "../lib/tip.js";
  import { cardIn, cardOut, flipMotion } from "../lib/motion.js";

  // stamp changes when the profile was loaded again, own is the character of whoever looks
  let { ctx, license, identifier, stamp, canAct = false, own = false, say } = $props();

  let data = $state(null);
  let loading = $state(true);
  let broken = $state(false);
  let busy = $state(false);
  let copied = $state(null);
  let copyTimer;

  $effect(() => {
    stamp;
    untrack(load);
  });

  $effect(() => () => clearTimeout(copyTimer));

  async function load() {
    busy = true;
    const res = await call("city", { license, identifier });
    busy = loading = false;
    broken = !res || !res.ok;
    if (broken) return say(errorText(res?.error), true);
    data = res.city;
  }

  async function act(name, extra = {}) {
    if (busy) return;
    busy = true;
    const res = await call("cityDo", { license, identifier, act: name, ...extra });
    busy = false;
    if (!res || !res.ok) {
      say(errorText(res?.error), true);
      if (res?.error === "city_gone") load();
      return;
    }
    data = res.city;
    if (res.waits) return say(t("city_waits"));
    say(t(name === "bills" && data.bills?.open?.length ? "city_done_some" : `city_done_${name}`));
  }

  function glide(node, { from, to }) {
    return { ...flipMotion, css: (t, u) => `transform: translateY(${u * (from.top - to.top)}px)` };
  }

  function copy(value) {
    copyText(String(value));
    copied = value;
    clearTimeout(copyTimer);
    copyTimer = setTimeout(() => (copied = null), 1400);
  }

  const free = $derived(canAct && ctx.can("city.free"));
  const mayBill = $derived(canAct && !own && ctx.can("city.bills"));
  const OTHERS = ["jail", "service"];

  const states = $derived.by(() => {
    if (!data) return [];
    const { medic, police, service, match, hold } = data;
    const now = Math.floor(Date.now() / 1000);
    return [
      medic?.since && { key: "down", icon: "pulse", text: t("city_down"), note: `${duration(now - medic.since)}${medic.called ? `, ${t("city_called")}` : ""}` },
      police?.cuffed && { key: "uncuff", icon: "key", text: t("city_cuffed"), act: "uncuff" },
      police?.jail > 0 && { key: "jail", icon: "door", text: t("city_jailed"), note: t("city_left", duration(police.jail + 59)), act: "jail" },
      police?.wanted && { key: "wanted", icon: "radar", text: t(`city_${police.wanted}`) },
      service?.left > 0 && { key: "service", icon: "tree", text: t("city_service"), note: `${t("city_tasks", num(service.left), num(service.total))}${service.reason ? `, ${service.reason}` : ""}`, act: "service" },
      match?.code && { key: "match", icon: "target", text: t(match.running ? "city_match" : "city_room"), note: match.code, act: "match" },
      (hold?.carries || hold?.carried) && { key: "hold", icon: "users", text: t(hold.carries ? "city_carries" : "city_carried"), act: "hold" },
    ].filter(Boolean);
  });

  const unread = $derived(Boolean(data && [data.medic, data.police, data.service, data.match, data.hold].some((part) => part?.failed)));
  const debts = $derived(data?.bills?.open ?? []);
  const lines = $derived(data?.police?.lines ?? []);
  const watches = $derived(Boolean(data && (data.medic || data.police || data.service || data.match || data.hold)));
  const blocks = $derived(
    !data ? [] : [facts && "facts", watches && "now", (data.bank || data.bills) && "money", data.police && "record"].filter(Boolean),
  );
  const facts = $derived(!data ? 0 : ["phone", "gang", "duty", "shop"].filter((k) => data[k]).length);
</script>

{#snippet failed()}<span class="big small mute">{t("city_failed")}</span>{/snippet}

<Skel ready={!loading} count={5} height={54} scroll={false}>
  {#if data}
    <div class="city">
      {#each blocks as block (block)}
        <div animate:glide>
          {#if block === "facts"}
            <div class="tiles" style="grid-template-columns: repeat({facts}, minmax(0, 1fr))">
              {#if data.phone}
                <div class="tile">
                  <span class="cap">{t("city_phone")}</span>
                  {#if data.phone.failed}{@render failed()}{:else}<span class="big small">{data.phone.number ?? "-"}</span>{/if}
                  {#if data.phone.number}
                    <span class="edit"><button class="btn small icon" use:tip={copied === data.phone.number ? t("copied") : t("copy")} onclick={() => copy(data.phone.number)}><Icon name="copy" size={13} /></button></span>
                  {/if}
                </div>
              {/if}
              {#if data.gang}
                <div class="tile">
                  <span class="cap">{data.gang.rank ? t("city_gangRank", data.gang.rank) : t("city_gang")}</span>
                  {#if data.gang.failed}{@render failed()}{:else}<span class="big small">{data.gang.name ?? t("none")}</span>{/if}
                </div>
              {/if}
              {#if data.duty}
                <div class="tile">
                  <span class="cap">{data.duty.since ? t("city_dutySince", ago(data.duty.since)) : t("city_duty")}</span>
                  {#if data.duty.failed}{@render failed()}{:else}<span class="big small">{data.duty.week == null ? "-" : duration(data.duty.week)}</span>{/if}
                </div>
              {/if}
              {#if data.shop}
                <div class="tile">
                  <span class="cap">{t("city_points")}</span>
                  {#if data.shop.failed}{@render failed()}{:else}<span class="big small">{data.shop.points == null ? "-" : num(data.shop.points)}</span>{/if}
                </div>
              {/if}
            </div>
          {:else if block === "now"}
            <div class="sec"><span class="cap">{t("city_now")}</span><span class="rule"></span></div>
            {#if unread}
              <p class="hint warn" style="margin-bottom: calc(8 * var(--u))">{t("city_unread")}</p>
            {:else if states.length === 0}
              <p class="hint" in:cardIn>{t("city_free")}</p>
            {/if}
            {#if watches}
              <div class="rows">
                {#each states as s (s.key)}
                  <div class="rec state" animate:flip={flipMotion} in:cardIn out:cardOut>
                    <Icon name={s.icon} size={15} />
                    <span class="n">{s.text}</span>
                    <span class="meta grow">{s.note ?? ""}</span>
                    {#if s.act && free && !(own && OTHERS.includes(s.act))}<Hold label={t(`city_do_${s.act}`)} disabled={busy} ondone={() => act(s.act)} />{/if}
                  </div>
                {/each}
              </div>
            {/if}
          {:else if block === "money"}
            <div class="cols2">
              {#if data.bank}
                <div>
                  <div class="sec"><span class="cap">{t("city_accounts")}</span><span class="rule"></span></div>
                  {#if data.bank.failed}
                    <p class="hint warn">{t("city_failed")}</p>
                  {:else if !data.bank.accounts?.length}
                    <p class="hint">{t("city_noAccounts")}</p>
                  {:else}
                    <div class="rows">
                      {#each data.bank.accounts as a (a.number)}
                        <button class="rec account" onclick={() => copy(a.number)} use:tip={copied === a.number ? t("copied") : t("copy")}>
                          <span class="n grow">{a.name}</span>
                          <span class="meta">{a.number}</span>
                          <b class="sum">{a.balance == null ? "-" : num(a.balance)}</b>
                        </button>
                      {/each}
                    </div>
                  {/if}
                </div>
              {/if}
              {#if data.bills}
                <div>
                  <div class="sec">
                    <span class="cap">{t("city_bills")}</span><span class="rule"></span>
                    {#if data.bills.debt > 0}<span class="pill warn">{t("city_owes", num(data.bills.debt))}</span>{/if}
                  </div>
                  {#if data.bills.failed}
                    <p class="hint warn">{t("city_failed")}</p>
                  {:else}
                    {#if !debts.length}<p class="hint" in:cardIn>{t("city_noBills")}</p>{/if}
                    <div class="rows">
                      {#each debts as b (b.id)}
                        <div class="rec" animate:flip={flipMotion} in:cardIn out:cardOut>
                          <span class="top">
                            <span class="n">{b.reason ?? t("city_bill", b.id)}{b.more > 0 ? ` +${b.more}` : ""}</span>
                            <b class="sum" class:mute={b.state}>{num(b.state ? b.amount : b.owed)}</b>
                          </span>
                          <span class="top">
                            <span class="meta grow">{[b.state && t(`city_${b.state}`), `#${b.id}`, b.by ?? b.agency, ago(b.created)].filter(Boolean).join(", ")}</span>
                            {#if mayBill && b.state !== "cancelling"}<Hold label={t("city_do_bill")} disabled={busy} ondone={() => act("bill", { bill: b.id })} />{/if}
                          </span>
                        </div>
                      {/each}
                      {#if mayBill && debts.filter((b) => b.state !== "cancelling").length > 1}
                        <div class="end"><Hold label={t("city_do_bills")} danger ms={1200} disabled={busy} ondone={() => act("bills")} /></div>
                      {/if}
                    </div>
                  {/if}
                </div>
              {/if}
            </div>
          {:else}
            <div class="sec">
              <span class="cap">{t("city_record")}</span><span class="rule"></span>
              {#if data.police.lines}<span class="totals">{t("city_totals", num(data.police.times), num(data.police.jailed), num(data.police.fines))}</span>{/if}
            </div>
            {#if !data.police.lines}
              <p class="hint warn">{t("city_failed")}</p>
            {:else if !lines.length}
              <p class="hint">{t("city_clean")}</p>
            {:else}
              <div class="rows">
                {#each lines as l (l.id)}
                  <div class="rec state">
                    <span class="n">{l.free ? t("city_let") : t(l.charges === 1 ? "city_charge" : "city_charges", l.charges)}</span>
                    <span class="meta grow">{[!l.free && l.fine > 0 && t("city_fine", num(l.fine)), l.minutes > 0 && t(l.free ? "city_less" : "city_minutes", num(l.minutes)), l.note, l.by && t("by", l.by)].filter(Boolean).join(", ")}</span>
                    <span class="when">{date(l.at)}</span>
                  </div>
                {/each}
              </div>
            {/if}
          {/if}
        </div>
      {/each}
    </div>
  {:else if broken}
    <p class="hint warn">{t("city_failed")}</p>
  {/if}
</Skel>

<style>
  .city {
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
  }

  .n {
    min-width: 0;
    overflow: hidden;
    font-size: calc(12 * var(--u));
    font-weight: 600;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: #fff;
  }

  .state,
  .account {
    display: flex;
    flex-direction: row;
    align-items: center;
    gap: calc(10 * var(--u));
  }

  .state {
    min-height: calc(46 * var(--u));
    padding-top: calc(8 * var(--u));
    padding-bottom: calc(8 * var(--u));
  }

  .state > :global(svg) {
    flex: none;
    color: var(--accent);
  }

  .state > .n {
    flex: none;
  }

  .grow {
    flex: 1;
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .city .sec {
    min-height: calc(19 * var(--u));
  }

  .account {
    width: 100%;
    text-align: left;
    cursor: pointer;
    transition: background var(--dur) var(--ease);
  }

  .account:hover {
    background: var(--surface-3);
  }

  .sum {
    margin-left: auto;
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    color: #fff;
  }

  .totals {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }

  .city :global(.hold) {
    flex: none;
    width: auto;
    min-width: calc(128 * var(--u));
    height: calc(28 * var(--u));
    font-size: calc(10.5 * var(--u));
  }

  .city :global(.hold.primary) {
    color: var(--text);
    background: var(--surface-3);
    box-shadow: var(--ring), var(--highlight);
  }

  .city :global(.hold.primary > .fill) {
    background: rgba(var(--accent-rgb), 0.55);
  }

  .mute {
    color: var(--muted);
  }

  .end {
    display: flex;
    justify-content: flex-end;
  }
</style>
