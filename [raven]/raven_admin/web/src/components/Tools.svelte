<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import Hold from "./Hold.svelte";
  import Purge from "./Purge.svelte";
  import { call, copyText } from "../lib/nui.js";
  import { t, errorText } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { ctx, say, onwatchend, onleave, active = true } = $props();

  const LIST = [
    { name: "noclip", icon: "fly" },
    { name: "god", icon: "shield" },
    { name: "invisible", icon: "ghost" },
    { name: "superjump", icon: "jump" },
    { name: "fastrun", icon: "run" },
    { name: "fastswim", icon: "swim" },
    { name: "stamina", icon: "lungs" },
    { name: "names", icon: "tag" },
  ];

  let busy = $state({});
  let model = $state("");
  let text = $state("");

  async function run(name, payload, after) {
    if (busy[name]) return;
    busy[name] = true;
    const res = await call(name, payload);
    busy[name] = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    after ? after(res) : say(t("done"));
  }

  let flipping = $state({});

  async function toggle(tool) {
    if (flipping[tool]) return;
    const before = shared.tools;
    const on = !before.includes(tool);
    shared.tools = on ? [...before, tool] : before.filter((x) => x !== tool);
    flipping[tool] = true;
    const res = await call("tool", { name: tool, on });
    flipping[tool] = false;
    if (!res || !res.ok) {
      shared.tools = on ? shared.tools.filter((x) => x !== tool) : [...new Set([...shared.tools, tool])];
      return say(errorText(res?.error), true);
    }
    if (Array.isArray(res.tools)) shared.tools = res.tools;
  }

  function coords() {
    run("coords", {}, (res) => {
      copyText(res.text);
      say(t("coordsCopied", res.text));
    });
  }

  function vehicle(op) {
    if (op === "spawn" && !/^[\w]{1,32}$/.test(model.trim())) return say(errorText("model"), true);
    run("vehicle", op === "spawn" ? { op, model: model.trim() } : { op });
  }

  function announce() {
    if (text.trim().length < 3) return say(errorText("reason"), true);
    run("announce", { text: text.trim() }, () => {
      text = "";
      say(t("sent"));
    });
  }

  let radius = $state(50);
  let swept = $state(null);
  let lastSwept = $state(null);

  $effect(() => {
    radius;
    swept = null;
  });

  $effect(() => {
    if (swept) lastSwept = swept;
  });

  function sweep(go) {
    const r = Math.max(1, Math.min(ctx.limits?.sweep ?? 300, Math.floor(Number(radius) || 0)));
    run("sweep", { radius: r, run: go }, (res) => {
      if (!go) return (swept = res);
      swept = null;
      say(res.failed > 0 ? t("vehPartly", res.store + res.delete, res.failed) : t("sweepDone", res.store, res.delete), res.failed > 0);
    });
  }

  let restart = $state(null);
  let minutes = $state(10);
  let restartNow = $state(Math.floor(Date.now() / 1000));
  let restartSkew = 0;

  function showRestart(res) {
    restart = res.plan ?? null;
    restartNow = Math.floor(Date.now() / 1000);
    if (typeof res.plan?.now === "number") restartSkew = res.plan.now - restartNow;
  }

  const canRestart = untrack(() => ctx.can("restart"));

  if (canRestart) call("restart", { op: "status" }).then((res) => res && res.ok && showRestart(res));

  $effect(() => {
    if (!canRestart || !active) return;
    restartNow = Math.floor(Date.now() / 1000);
    const tick = setInterval(() => (restartNow = Math.floor(Date.now() / 1000)), 1000);
    return () => clearInterval(tick);
  });

  const restartLeft = $derived(restart ? Math.max(0, restart.at - (restartNow + restartSkew)) : 0);

  function clockText(s) {
    const m = Math.floor(s / 60);
    const h = Math.floor(m / 60);
    const ss = String(s % 60).padStart(2, "0");
    return h > 0 ? `${h}:${String(m % 60).padStart(2, "0")}:${ss}` : `${m}:${ss}`;
  }

  function planRestart() {
    const m = Math.floor(Number(minutes) || 0);
    if (m < 1 || m > 240) return say(errorText("bad"), true);
    run("restart", { op: "plan", minutes: m }, (res) => {
      showRestart(res);
      say(t("restartPlanned", m));
    });
  }

  function cancelRestart() {
    run("restart", { op: "cancel" }, (res) => {
      showRestart(res);
      say(t("restartCancelled"));
    });
  }

  function everyone(name) {
    run(name, { confirm: true }, (res) => say(t("healedAll", res.given ?? 0)));
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: 1">
    <div class="stack">
      <div>
        <div class="sec"><span class="cap">{t("self")}</span><span class="rule"></span>{#if ctx.noclipKey}<span class="kbd">{ctx.noclipKey}</span><span class="cap">{t("t_noclip")}</span>{/if}</div>
        <p class="hint" style="margin-bottom: calc(10 * var(--u))">{t("selfHint")}</p>
        <div class="grid g4">
          {#each LIST as tool (tool.name)}
            {@const on = shared.tools.includes(tool.name)}
            <button class="tool" class:on class:pending={flipping[tool.name]} disabled={!ctx.can("self.tools")} onclick={() => toggle(tool.name)}>
              <div class="top"><span class="glyph"><Icon name={tool.icon} size={18} /></span><span class="switch" class:on></span></div>
              <span class="t">{t(`t_${tool.name}`)}</span>
              <span class="d">{t(`t_${tool.name}_d`)}</span>
            </button>
          {/each}
        </div>
      </div>

      <div>
        <div class="sec"><span class="cap">{t("quick")}</span><span class="rule"></span></div>
        <div class="chiprow" style="gap: calc(8 * var(--u))">
          {#if ctx.can("teleport")}<button class="btn" onclick={() => run("waypoint", {})}><Icon name="marker" size={14} />{t("waypoint")}</button>{/if}
          <button class="btn" onclick={coords}><Icon name="coords" size={14} />{t("coords")}</button>
          {#if ctx.can("heal")}
            <button class="btn" onclick={() => run("heal", { license: ctx.me.license })}><Icon name="heart" size={14} />{t("healMe")}</button>
            <button class="btn" onclick={() => run("revive", { license: ctx.me.license })}><Icon name="pulse" size={14} />{t("reviveMe")}</button>
          {/if}
          {#if ctx.can("clothes") && ctx.boxes?.clothes}<button class="btn" class:pending={busy.clothes} onclick={() => run("clothes", {}, onleave)}><Icon name="shirt" size={14} />{t("clothesMenu")}</button>{/if}
          {#if shared.spectating}<button class="btn primary" onclick={onwatchend}><Icon name="eye" size={14} />{t("stopWatch")}</button>{/if}
        </div>
      </div>

      {#if ctx.can("purge")}
        <Purge {ctx} {say} />
      {/if}
    </div>
  </div>

  <div class="panel pad scroll" style="flex: none; width: calc(400 * var(--u))">
    <div class="stack">
      {#if ctx.can("vehicle")}
        <div>
          <div class="sec"><span class="cap">{t("vehicle")}</span><span class="rule"></span></div>
          <div style="display: flex; gap: calc(8 * var(--u))">
            <input class="input" bind:value={model} maxlength="32" placeholder={t("model")} spellcheck="false" onkeydown={(e) => e.key === "Enter" && vehicle("spawn")} />
            <button class="btn primary" class:pending={busy.vehicle} disabled={!model.trim()} onclick={() => vehicle("spawn")}><Icon name="car" size={14} />{t("spawn")}</button>
          </div>
          <div class="money-add" style="grid-template-columns: repeat(3, minmax(0, 1fr)); margin-top: calc(8 * var(--u))">
            <button class="btn" onclick={() => vehicle("fix")}><Icon name="wrench" size={13} />{t("v_fix")}</button>
            <button class="btn" onclick={() => vehicle("tune")}><Icon name="bolt" size={13} />{t("v_tune")}</button>
            <button class="btn" onclick={() => vehicle("clean")}><Icon name="drop" size={13} />{t("v_clean")}</button>
          </div>
          <div style="margin-top: calc(8 * var(--u))">
            <Hold danger ms={700} ondone={() => vehicle("delete")}><Icon name="trash" size={13} />{t("v_holdDelete")}</Hold>
          </div>
        </div>
      {/if}

      {#if ctx.can("vehicle.sweep")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("sweep")}</span><span class="rule"></span></div>
          <p class="hint">{t("sweepHint")}</p>
          <div style="display: flex; gap: calc(8 * var(--u))">
            <input class="input" type="number" min="1" max={ctx.limits?.sweep ?? 300} bind:value={radius} />
            <button class="btn" class:pending={busy.sweep} onclick={() => sweep(false)}><Icon name="search" size={13} />{t("sweepCheck", Math.floor(Number(radius) || 0))}</button>
          </div>
          <div class="t-acc" data-open={swept ? "true" : "false"} inert={!swept}>
            <div class="t-acc-panel">
              <div class="t-acc-panel-inner">
                <div class="accbody">
                  {#if lastSwept}
                    <p class="hint">{t("sweepFound", lastSwept.store, lastSwept.delete, lastSwept.busy)}</p>
                    <Hold danger ms={1200} disabled={!swept || swept.store + swept.delete === 0} ondone={() => sweep(true)}>
                      <Icon name="car" size={13} />{t("sweepRun", Math.floor(Number(radius) || 0))}
                    </Hold>
                  {/if}
                </div>
              </div>
            </div>
          </div>
        </div>
      {/if}

      {#if ctx.can("restart")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("restart")}</span><span class="rule"></span></div>
          <p class="hint">{restart ? t(restart.kind === "auto" ? "restartAuto" : "restartManual", clockText(restartLeft), restart.by ?? "") : t("restartNone")}</p>
          <div class="t-acc" data-open={restart ? "true" : "false"} inert={!restart}>
            <div class="t-acc-panel">
              <div class="t-acc-panel-inner">
                <div class="accbody">
                  <Hold ms={1000} ondone={cancelRestart}><Icon name="x" size={13} />{t("restartCancel")}</Hold>
                </div>
              </div>
            </div>
          </div>
          <div style="display: flex; gap: calc(8 * var(--u))">
            <input class="input" type="number" min="1" max="240" bind:value={minutes} />
            <button class="btn" class:pending={busy.restart} onclick={planRestart}><Icon name="clock" size={13} />{t("restartPlan", Math.floor(Number(minutes) || 0))}</button>
          </div>
        </div>
      {/if}

      {#if ctx.can("announce")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("announce")}</span><span class="rule"></span></div>
          <textarea class="input" bind:value={text} maxlength="300" placeholder={t("announceHint", ctx.announceSeconds ?? 10)}></textarea>
          <button class="btn primary" class:pending={busy.announce} disabled={text.trim().length < 3} onclick={announce}><Icon name="megaphone" size={14} />{t("send")}</button>
        </div>
      {/if}

      {#if ctx.can("everyone")}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("server")}</span><span class="rule"></span></div>
          <Hold label={t("healAll")} ms={1200} ondone={() => everyone("healAll")} />
          <Hold label={t("reviveAll")} ms={1200} ondone={() => everyone("reviveAll")} />
        </div>
      {/if}

      {#if ctx.can("everyone") && ctx.can("vehicle.store") && ctx.boxes?.garage !== false}
        <div class="field">
          <div class="sec" style="margin: 0"><span class="cap">{t("garage")}</span><span class="rule"></span></div>
          <p class="hint">{t("lostHint")}</p>
          <Hold danger ms={1400} ondone={() => run("lostVehicles", { confirm: true }, (res) => say(res.failed > 0 ? t("vehPartly", res.done, res.failed) : t("lostDone", res.done), res.failed > 0))}>
            <Icon name="garage" size={13} />{t("lostAll")}
          </Hold>
        </div>
      {/if}
    </div>
  </div>
</div>
