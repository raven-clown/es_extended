<script>
  import { untrack, onMount } from "svelte";
  import Icon from "./Icon.svelte";
  import Seg from "./Seg.svelte";
  import Picker from "./Picker.svelte";
  import Stepper from "./Stepper.svelte";
  import Hold from "./Hold.svelte";
  import { t, errorText, num } from "../lib/i18n.js";
  import { call } from "../lib/nui.js";
  import { pushLayer } from "../lib/layers.js";
  import { ms } from "../lib/motion.js";

  let { dialog, ctx, onclose, ondone } = $props();

  const d = untrack(() => dialog);
  const kind = d.kind;
  let reason = $state("");
  let hours = $state(24);
  let account = $state(d.account ?? d.accounts?.[0]?.name ?? "");
  let mode = $state("add");
  let amount = $state(1000);
  let role = $state(d.role ?? "");
  let job = $state(d.job ?? "");
  let grade = $state(d.grade ?? 0);
  let bucket = $state(d.bucket ?? 0);
  let to = $state("here");
  let busy = $state(false);
  let error = $state("");
  let lastError = $state("");

  $effect(() => {
    if (error) lastError = error;
  });

  const TITLES = { ban: "ban", kick: "door", warn: "alert", note: "note", money: "cash", unban: "check", role: "crown", job: "briefcase", kill: "skull", bucket: "layers", place: "bring" };
  const placeOpts = $derived([
    { value: "here", label: t("placeHere") },
    { value: "spawn", label: t("placeSpawn") },
  ]);
  const QUICK = [1000, 10000, 100000, 1000000];
  const dims = $derived((ctx.dimensions ?? []).filter((x) => x.bucket !== 0));

  function bump(n) {
    amount = Math.min(ctx.limits.money, amount + n);
  }

  function short(n) {
    return n >= 1000000 ? `${n / 1000000}M` : `${n / 1000}K`;
  }
  const red = kind === "ban" || kind === "kick" || kind === "kill";

  const durations = $derived(
    [
      { key: "h1", h: 1 },
      { key: "h6", h: 6 },
      { key: "d1", h: 24 },
      { key: "d3", h: 72 },
      { key: "d7", h: 168 },
      { key: "d30", h: 720 },
    ].filter((x) => ctx.canPermanent || x.h <= ctx.maxDays * 24),
  );

  const accountOpts = $derived((d.accounts ?? []).map((a) => ({ value: a.name, label: a.label })));
  const modeOpts = $derived([
    { value: "add", label: t("add") },
    { value: "remove", label: t("remove") },
    { value: "set", label: t("set") },
  ]);
  const balance = $derived((d.accounts ?? []).find((a) => a.name === account)?.money ?? 0);
  const after = $derived(mode === "add" ? balance + amount : mode === "remove" ? Math.max(0, balance - amount) : amount);

  const roleOpts = $derived([{ value: "", label: t("noRole") }, ...ctx.roles.filter((r) => r.rank < ctx.me.rank).map((r) => ({ value: r.name, label: r.label, hint: String(r.rank) }))]);
  const jobOpts = $derived(ctx.jobs.map((j) => ({ value: j.name, label: j.label, hint: j.name })));
  const gradeOpts = $derived((ctx.jobs.find((j) => j.name === job)?.grades ?? []).map((g) => ({ value: g.grade, label: g.label, hint: String(g.grade) })));
  const reasons = $derived(kind === "ban" || kind === "kick" ? ctx.reasons ?? [] : []);
  const needsReason = ["ban", "kick", "warn", "note", "money", "unban"].includes(kind);
  const valid = $derived(!needsReason || reason.trim().length >= 3);

  function request() {
    const license = d.license;
    const identifier = d.identifier;
    switch (kind) {
      case "ban":
        return ["ban", { license, reason: reason.trim(), hours: Number(hours) }];
      case "kick":
        return ["kick", { license, reason: reason.trim() }];
      case "warn":
        return ["warn", { license, text: reason.trim() }];
      case "note":
        return ["note", { license, text: reason.trim() }];
      case "money":
        return ["money", { license, identifier, account, mode, amount, reason: reason.trim() }];
      case "unban":
        return ["unban", { id: d.id, reason: reason.trim() }];
      case "role":
        return ["staff", { license, role: role || false }];
      case "job":
        return ["setJob", { license, identifier, job, grade: Number(grade) }];
      case "place":
        return ["place", { license, identifier, to }];
      case "kill":
        return ["kill", { license }];
      case "bucket":
        return ["bucket", { license, bucket: Number(bucket) }];
    }
  }

  async function submit() {
    if (busy || !valid) return;
    busy = true;
    error = "";
    const [name, payload] = request();
    const res = await call(name, payload);
    busy = false;
    if (res && res.ok) dismiss(() => ondone(kind, res, d));
    else error = errorText(res?.error);
  }

  let phase = $state("");
  let closing = false;
  let closeTimer;

  function dismiss(after = onclose) {
    if (closing) return;
    closing = true;
    phase = "is-closing";
    closeTimer = setTimeout(after, ms("--modal-close-dur", 150));
  }

  onMount(() => {
    const pop = pushLayer(() => dismiss());
    void document.body.offsetWidth;
    phase = "is-open";
    return () => {
      pop();
      clearTimeout(closeTimer);
    };
  });
</script>

<div class="modal-back {phase}" role="presentation" onpointerdown={(e) => e.target === e.currentTarget && dismiss()}>
  <div class="modal r-cap t-modal {phase}">
    <div class="head">
      <span class="glyph" class:red><Icon name={TITLES[kind]} size={17} /></span>
      <div style="min-width: 0">
        <div class="modal-title">{t(`d_${kind}`)}</div>
        <div class="modal-sub">{d.subject}{d.label ? `, ${d.label}` : ""}</div>
      </div>
    </div>

    {#if kind === "ban"}
      <div class="field">
        <span class="cap">{t("length")}</span>
        <div class="chiprow">
          {#each durations as x (x.key)}
            <button class="chip" class:on={Number(hours) === x.h} onclick={() => (hours = x.h)}>{t(x.key)}</button>
          {/each}
          {#if ctx.canPermanent}<button class="chip" class:on={Number(hours) === 0} onclick={() => (hours = 0)}>{t("perm")}</button>{/if}
        </div>
        <div style="display: flex; align-items: center; gap: calc(8 * var(--u))">
          <span class="cap">{t("custom")}</span>
          <Stepper bind:value={hours} min={ctx.canPermanent ? 0 : 1} max={ctx.canPermanent ? 87600 : ctx.maxDays * 24} />
        </div>
      </div>
    {/if}

    {#if kind === "place"}
      <div class="field"><Seg options={placeOpts} bind:value={to} /></div>
      <p class="hint">{to === "here" ? t("placeHereHint") : t("placeSpawnHint")}</p>
    {/if}

    {#if (kind === "money" || kind === "job") && d.offline}
      <div class="note-line"><Icon name="clock" size={14} />{t("savedOnly")}</div>
    {/if}

    {#if kind === "money"}
      <div class="field"><span class="cap">{t("account")}</span><Seg options={accountOpts} bind:value={account} /></div>
      <div class="field"><Seg options={modeOpts} bind:value={mode} /></div>
      <div class="field">
        <span class="cap">{t("amount")}</span>
        <Stepper bind:value={amount} min={mode === "set" ? 0 : 1} max={ctx.limits.money} step={1000} wide />
        <div class="quickadd">
          {#each QUICK as n (n)}
            <button class="chip" onclick={() => bump(n)}>+{short(n)}</button>
          {/each}
        </div>
        <span class="hint">{t("moneyAfter", num(after))}</span>
      </div>
    {/if}

    {#if kind === "bucket"}
      <div class="field">
        <span class="cap">{t("dimension")}</span>
        <div class="chiprow">
          <button class="chip" class:on={bucket === 0} onclick={() => (bucket = 0)}>{t("dimMain")}</button>
          {#if ctx.myBucket}<button class="chip" class:on={bucket === ctx.myBucket} onclick={() => (bucket = ctx.myBucket)}>{t("dimMine", ctx.myBucket)}</button>{/if}
          {#each dims as x (x.name)}
            <button class="chip" class:on={bucket === x.bucket} onclick={() => (bucket = x.bucket)}>{x.label} #{x.bucket}</button>
          {/each}
        </div>
        <div class="inline-field">
          <span class="cap">{t("dimNumber")}</span>
          <Stepper bind:value={bucket} min={0} max={65535} />
        </div>
        <span class="hint">{t("dimNow", d.bucket ?? 0)}</span>
      </div>
    {/if}

    {#if kind === "role"}
      <div class="field"><span class="cap">{t("role")}</span><Picker options={roleOpts} bind:value={role} /></div>
    {/if}

    {#if kind === "job"}
      <div class="field"><span class="cap">{t("job")}</span><Picker options={jobOpts} bind:value={job} placeholder={t("pickJob")} searchable onchange={() => (grade = gradeOpts[0]?.value ?? 0)} /></div>
      <div class="field"><span class="cap">{t("grade")}</span><Picker options={gradeOpts} bind:value={grade} /></div>
    {/if}

    {#if kind === "kill"}
      <p class="hint warn">{t("killHint")}</p>
    {/if}

    {#if needsReason}
      <div class="field">
        <span class="cap">{kind === "warn" || kind === "note" ? t("text") : t("reason")}</span>
        {#if reasons.length}
          <div class="chiprow">
            {#each reasons as r (r)}
              <button class="chip" class:on={reason === r} onclick={() => (reason = r)}>{r}</button>
            {/each}
          </div>
        {/if}
        <!-- svelte-ignore a11y_autofocus -->
        <textarea class="input" bind:value={reason} maxlength="250" autofocus={!reasons.length} placeholder={t("reasonHint")}></textarea>
      </div>
    {/if}

    {#if kind === "ban" && d.hwid !== undefined}
      <div class="note-line" class:warn={!d.hwid}><Icon name="key" size={14} />{d.hwid > 0 ? t("hwid", d.hwid) : t("noHwid")}</div>
    {/if}

    <div class="t-acc errbox" data-open={error ? "true" : "false"}>
      <div class="t-acc-panel">
        <div class="t-acc-panel-inner">
          <div class="errpad"><div class="err">{error || lastError}</div></div>
        </div>
      </div>
    </div>

    <div class="foot">
      <button type="button" class="btn" onclick={() => dismiss()}>{t("cancel")}</button>
      {#if kind === "ban"}
        <Hold label={t("holdBan")} danger ms={1200} disabled={!valid || busy} ondone={submit} />
      {:else if kind === "kick"}
        <Hold label={t("holdKick")} danger disabled={!valid || busy} ondone={submit} />
      {:else if kind === "kill"}
        <Hold label={t("holdKill")} danger disabled={busy} ondone={submit} />
      {:else if kind === "place"}
        <Hold label={t("holdPlace")} ms={800} disabled={busy} ondone={submit} />
      {:else if kind === "money"}
        <Hold label={t("holdMoney")} danger={amount >= 1000000 || mode !== "add"} disabled={!valid || busy} ondone={submit} />
      {:else}
        <button type="button" class="btn primary" disabled={!valid || busy || (kind === "job" && !job) || (kind === "bucket" && bucket === (d.bucket ?? 0))} onclick={submit}>
          {t(kind === "warn" ? "confirmWarn" : kind === "note" ? "confirmNote" : kind === "unban" ? "confirmUnban" : kind === "role" ? "confirmRole" : kind === "bucket" ? "confirmBucket" : "confirmJob")}
        </button>
      {/if}
    </div>
  </div>
</div>

<style>
  .errbox {
    margin-top: calc(-12 * var(--u));
  }

  .errpad {
    padding-top: calc(12 * var(--u));
  }

  .foot :global(.hold) {
    width: auto;
    min-width: calc(150 * var(--u));
    height: calc(30 * var(--u));
  }
</style>
