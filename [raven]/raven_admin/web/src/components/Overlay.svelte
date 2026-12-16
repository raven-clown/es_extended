<script>
  import { tick, untrack, flushSync } from "svelte";
  import Icon from "./Icon.svelte";
  import { t } from "../lib/i18n.js";
  import { flip } from "svelte/animate";
  import { ms, flipMotion } from "../lib/motion.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { banner } = $props();

  let stack = $state(null);
  let notes = $state([]);
  let height = $state(0);
  let now = $state(Date.now());
  let hud = $state(null);
  let pills = $state([]);

  const MAX = 3;

  $effect(() => {
    if (banner) untrack(() => push(banner));
  });

  $effect(() => {
    if (!notes.length) return;
    now = Date.now();
    const id = setInterval(() => (now = Date.now()), 1000);
    return () => clearInterval(id);
  });

  function depthOf(note) {
    return notes.filter((x) => x.state !== "is-leaving").findIndex((x) => x.id === note.id);
  }

  function measure() {
    const front = stack?.querySelector('.t-stack-banner[data-depth="0"]');
    height = front ? front.offsetHeight : 0;
  }

  async function push(b) {
    if (notes.some((x) => x.id === b.id)) return;
    notes = [{ ...b, state: "is-enter", end: Date.now() + b.seconds * 1000 }, ...notes];
    await tick();
    measure();
    void stack?.offsetHeight;
    flushSync(() => {
      const fresh = notes.find((x) => x.id === b.id);
      if (fresh) fresh.state = "";
    });
    notes.filter((x) => x.state !== "is-leaving").slice(MAX).forEach((x) => leave(x.id));
    setTimeout(() => leave(b.id), b.seconds * 1000);
  }

  function leave(id) {
    const note = notes.find((x) => x.id === id);
    if (!note || note.state === "is-leaving") return;
    note.state = "is-leaving";
    tick().then(measure);
    setTimeout(() => {
      notes = notes.filter((x) => x.id !== id);
      tick().then(measure);
    }, ms("--stack-close", 250) + 60);
  }

  $effect(() => {
    const want = [...(shared.spectating ? ["watch"] : []), ...shared.tools];
    untrack(() => sync(want));
  });

  async function sync(want) {
    for (const p of pills) {
      if (want.includes(p.key)) {
        p.open = true;
        continue;
      }
      if (!p.open) continue;
      p.open = false;
      const key = p.key;
      setTimeout(() => (pills = pills.filter((x) => x.key !== key || x.open)), ms("--toast-close", 250));
    }
    const added = want.filter((k) => !pills.some((p) => p.key === k));
    if (!added.length) return;
    pills = [...pills, ...added.map((key) => ({ key, open: false }))];
    await tick();
    void hud?.offsetWidth;
    for (const p of pills) if (added.includes(p.key)) p.open = true;
  }
</script>

<div class="hud" bind:this={hud}>
  {#each pills as p (p.key)}
    <div class="hpill t-toast" class:watch={p.key === "watch"} class:is-open={p.open} animate:flip={flipMotion}>
      <i></i>
      {#if p.key === "watch"}
        {t("hud_watch", `#${shared.spectating ?? ""}`)}<small>{t("hud_watchKey")}</small>
      {:else}
        {t(`hud_${p.key}`)}{#if p.key === "noclip"}<small>{t("speed", shared.speed)}</small>{/if}
      {/if}
    </div>
  {/each}
</div>

<div class="announce-dock">
  <div class="t-stack" bind:this={stack} style="--stack-h: {height}px">
    {#each notes as n (n.id)}
      <div class="t-stack-banner {n.state}" data-depth={n.state === "is-leaving" ? null : depthOf(n)} role="status">
        <div class="notice">
          <div class="top">
            <span class="kind"><Icon name="megaphone" size={12} />{t("announceFrom")}</span>
            {#if n.by}<span class="by">{t("announceBy", n.by)}</span>{/if}
            <span class="left">{t("secondsLeft", Math.max(0, Math.ceil((n.end - now) / 1000)))}</span>
          </div>
          <div class="m">{n.text}</div>
          <div class="timer"><i style="animation-duration: {n.seconds}s"></i></div>
        </div>
      </div>
    {/each}
  </div>
</div>
