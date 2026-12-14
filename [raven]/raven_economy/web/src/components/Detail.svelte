<script>
  import Icon from "./Icon.svelte";
  import ItemImg from "./ItemImg.svelte";
  import Num from "./Num.svelte";
  import Stepper from "./Stepper.svelte";
  import { ui, t, serverNow } from "../lib/state.svelte.js";
  import { primary, held, maxTimes, stateOf, entryLabel, accountIcon } from "../lib/offers.js";
  import { fill, num, span } from "../lib/format.js";
  import { rise, fade } from "../lib/motion.js";

  let { offer, ontrade } = $props();

  let times = $state(1);
  let busy = $state(false);
  let flash = $state(false);
  let error = $state("");
  let clock = $state(serverNow());
  let lastId = null;

  const view = $derived(ui.view);
  const max = $derived(offer ? maxTimes(offer, view) : 0);
  const state = $derived(offer ? stateOf(offer, view) : "ok");
  const main = $derived(offer ? primary(offer) : null);
  const canTrade = $derived(!!offer && state === "ok" && max >= 1 && !busy);
  const confirmText = $derived.by(() => {
    if (!offer) return "";
    if (state === "done") return t("done");
    if (state === "sold_out") return t("sold_out");
    if (state === "missing" || max < 1) return t("not_ready");
    return offer.max > 1 ? `${t("confirm_" + offer.kind)} x${num(times)}` : t("confirm_" + offer.kind);
  });
  const countdown = $derived(offer?.reset ? fill(t("resets"), span(offer.reset - clock)) : "");
  const leftText = $derived.by(() => {
    if (!offer || offer.left == null) return "";
    const key = offer.period === "weekly" ? "left_week" : offer.period === "never" ? "left" : "left_today";
    return fill(t(key), num(offer.left));
  });

  $effect(() => {
    const id = offer?.id ?? null;
    if (id !== lastId) {
      lastId = id;
      times = 1;
      error = "";
      flash = false;
    }
  });

  $effect(() => {
    if (times > Math.max(1, max)) times = Math.max(1, max);
  });

  $effect(() => {
    if (!ui.shown || !offer?.reset) return;
    clock = serverNow();
    const id = setInterval(() => (clock = serverNow()), 1000);
    return () => clearInterval(id);
  });

  async function confirm() {
    if (!canTrade) return;
    busy = true;
    error = "";
    let res;
    try {
      res = await ontrade(offer.id, times);
    } catch {
      res = { ok: false };
    }
    busy = false;
    if (res?.ok) {
      flash = true;
      setTimeout(() => (flash = false), 1200);
    } else {
      error = res?.message ?? "";
    }
  }
</script>

<aside class="detail">
  {#if !offer}
    <div class="detail-empty" in:fade>
      <span class="ring"><Icon name="tag" size={26} /></span>
      <span>{t("pick")}</span>
    </div>
  {:else}
    {#key offer.id}
      <div class="detail-body" in:rise={{ y: 8, blur: 3 }}>
        <div class="hero">
          <span class="well big">
            <ItemImg base={ui.images} name={main.name} kind={main.t} label={entryLabel(main, view, ui.accounts)} icon={accountIcon(main.name, ui.accounts)} />
          </span>
          <div class="hero-text">
            <span class="kind {offer.kind}">{t("kind_" + offer.kind)}</span>
            <h2>{offer.label}</h2>
            {#if offer.description}<p>{offer.description}</p>{/if}
          </div>
        </div>

        <div class="flow">
          <section class="give">
            <h3>{t("you_give")}</h3>
            {#each offer.give as e (e.t + e.name)}
              {@const need = e.count * times}
              {@const have = held(view, e)}
              <div class="row" class:short={have < need}>
                <span class="mini"><ItemImg base={ui.images} name={e.name} kind={e.t} label={entryLabel(e, view, ui.accounts)} icon={accountIcon(e.name, ui.accounts)} /></span>
                <span class="row-text">
                  <span class="row-label">{entryLabel(e, view, ui.accounts)}</span>
                  <span class="row-have">{t("have").split("%s")[0]}<Num value={have} />{t("have").split("%s")[1] ?? ""}</span>
                </span>
                <span class="row-need"><Num value={need} /></span>
              </div>
            {/each}
          </section>
          <div class="flow-arrow"><Icon name="down" size={14} stroke={2.2} /></div>
          <section>
            <h3>{t("you_get")}</h3>
            {#each offer.get as e (e.t + e.name)}
              <div class="row get" class:dirty={e.name === "black_money"}>
                <span class="mini"><ItemImg base={ui.images} name={e.name} kind={e.t} label={entryLabel(e, view, ui.accounts)} icon={accountIcon(e.name, ui.accounts)} /></span>
                <span class="row-label">{entryLabel(e, view, ui.accounts)}</span>
                <span class="row-need">+<Num value={e.count * times} /></span>
              </div>
            {/each}
          </section>
        </div>

        {#if leftText || offer.stock != null || countdown}
          <div class="meta">
            {#if leftText}<span class="meta-chip"><Icon name="user" size={12} />{leftText}</span>{/if}
            {#if offer.stock != null}<span class="meta-chip"><Icon name="stack" size={12} />{offer.stock === 0 ? t("sold_out") : fill(t("stock"), num(offer.stock))}</span>{/if}
            {#if countdown}<span class="meta-chip soft"><Icon name="clock" size={12} />{countdown}</span>{/if}
          </div>
        {/if}

        <div class="action">
          {#if state === "locked"}
            <div class="notice"><Icon name="lock" size={15} />{offer.locked}</div>
          {:else}
            {#if offer.max > 1}
              <div class="action-row">
                <span class="caption">{t("times")}</span>
                <Stepper bind:value={times} min={1} max={Math.max(1, max)} disabled={max < 1 || busy} maxLabel={t("max")} />
              </div>
            {/if}
            <button type="button" class="confirm" class:flash disabled={!canTrade} onclick={confirm}>
              <span class="confirm-face" class:hide={busy || flash}>{confirmText}</span>
              <span class="confirm-face alt" class:show={busy}><span class="spinner"></span></span>
              <span class="confirm-face alt" class:show={flash}><Icon name="check" size={16} stroke={2.4} />{t("traded")}</span>
            </button>
          {/if}
          <div class="error" class:show={!!error}>{error}</div>
        </div>
      </div>
    {/key}
  {/if}
</aside>
