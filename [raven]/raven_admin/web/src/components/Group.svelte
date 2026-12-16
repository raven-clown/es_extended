<script>
  import Icon from "./Icon.svelte";
  import Hold from "./Hold.svelte";
  import Stepper from "./Stepper.svelte";
  import Targets from "./Targets.svelte";
  import { call } from "../lib/nui.js";
  import { t, errorText } from "../lib/i18n.js";
  import { aim, targetCount, targetPayload } from "../lib/state.svelte.js";

  let { ctx, say, ongive, active = true } = $props();

  let busy = $state(null);
  let bucket = $state(0);

  const ACTIONS = [
    { op: "bring", icon: "bring", perm: "teleport" },
    { op: "back", icon: "back", perm: "teleport" },
    { op: "heal", icon: "heart", perm: "heal" },
    { op: "revive", icon: "pulse", perm: "heal" },
    { op: "freeze", icon: "snow", perm: "freeze" },
    { op: "unfreeze", icon: "play", perm: "freeze" },
  ];

  const shown = $derived(ACTIONS.filter((a) => ctx.can(a.perm)));
  const count = $derived(targetCount(ctx, true));
  const risky = $derived(aim.mode === "all" || count > 10);
  const dims = $derived(ctx.dimensions ?? []);

  async function run(op, extra = {}) {
    if (busy) return;
    busy = op;
    const { licenses, ...payload } = targetPayload();
    const res = await call("group", { op, confirm: true, ...payload, ...extra });
    busy = null;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    say(res.skipped > 0 ? t("groupSkipped", res.done, res.skipped) : t("groupDone", res.done));
  }
</script>

<div class="view">
  <div class="panel pad group-pick">
    <div class="sec"><span class="cap">{t("groupWho")}</span><span class="rule"></span><span class="cap">{aim.mode === "near" ? t("aboutN", count) : count}</span></div>
    <Targets {ctx} {say} {active} allowOne={false} />
  </div>

  <div class="panel pad scroll" style="flex: 1">
    <div class="stack">
      <div>
        <div class="sec"><span class="cap">{t("groupActions")}</span><span class="rule"></span></div>
        <p class="hint">{t("groupHint")}</p>
        <p class="status" class:warn={count === 0}>{count === 0 ? t("groupNobody") : aim.mode === "all" ? t("groupAll", count) : t("groupReady", count)}</p>
        <div class="grid g3">
          {#each shown as a (a.op)}
            <div class="gcard">
              <div class="top"><span class="glyph"><Icon name={a.icon} size={18} /></span><span class="t">{t(`g_${a.op}`)}</span></div>
              <span class="d">{t(`g_${a.op}_d`)}</span>
              <Hold label={t("holdGroup", count)} danger={risky} ms={risky ? 1400 : 800} disabled={count === 0} ondone={() => run(a.op)} />
            </div>
          {/each}
        </div>
      </div>

      {#if ctx.can("bucket")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("dimension")}</span><span class="rule"></span></div>
          <p class="hint">{t("dimensionHint")}</p>
          <div class="chiprow">
            <button class="chip" class:on={bucket === 0} onclick={() => (bucket = 0)}>{t("dimMain")}</button>
            {#if ctx.myBucket}<button class="chip" class:on={bucket === ctx.myBucket} onclick={() => (bucket = ctx.myBucket)}>{t("dimMine", ctx.myBucket)}</button>{/if}
            {#each dims.filter((d) => d.bucket !== 0) as d (d.name)}
              <button class="chip" class:on={bucket === d.bucket} onclick={() => (bucket = d.bucket)}>{d.label} #{d.bucket}</button>
            {/each}
          </div>
          <div class="inline-field">
            <span class="cap">{t("dimNumber")}</span>
            <Stepper bind:value={bucket} min={0} max={65535} />
            <div style="flex: 1"></div>
            <div style="width: calc(220 * var(--u))">
              <Hold label={t("holdDimension", count)} danger={risky} ms={risky ? 1400 : 900} disabled={count === 0} ondone={() => run("bucket", { bucket })} />
            </div>
          </div>
        </div>
      {/if}

      {#if ctx.can("items.give") || ctx.can("money.edit") || ctx.can("vehicle.give")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("give")}</span><span class="rule"></span></div>
          <button class="btn" disabled={count === 0} onclick={ongive}><Icon name="gift" size={14} />{t("groupGive", count)}</button>
        </div>
      {/if}
    </div>
  </div>
</div>
