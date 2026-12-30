<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { glide } from "../lib/motion.js";
  import { sideways } from "../lib/scroll.js";
  import { discsOf, hms } from "../lib/rules.js";
  import { passed, press, say, t, ui } from "../lib/ui.svelte.js";

  let { wide = false } = $props();

  let row = $state();
  let faced = $state(false);

  const me = $derived(ui.parts.me);
  const show = $derived(ui.profile || {});
  const page = $derived(ui.page ?? {});
  const duty = $derived(ui.services.map((service, i) => ({ ...service, count: page.duty?.[i] })).filter((service) => typeof service.count === "number"));
  const seconds = $derived(page.rewards ? page.rewards.seconds + (page.rewards.still ? 0 : passed()) : (page.session ?? 0) + passed());
  const discs = $derived(discsOf(page.rewards, passed()));
  const label = (minutes) => (minutes < 60 ? say("minute", minutes) : say("hour", Math.round(minutes / 6) / 10));

  let side = $state();
  let hint = $state({ on: false, x: 0, y: 0, text: "" });

  function tip(e, text) {
    if (!text) return;
    const own = e.currentTarget.getBoundingClientRect();
    const box = side.getBoundingClientRect();
    hint = { on: true, text, x: Math.min(Math.max(own.left + own.width / 2 - box.left, box.width * 0.24), box.width * 0.76), y: own.top - box.top };
  }
  const leave = () => (hint.on = false);

  // More of them than fit: the first one that is still open comes into view
  const first = $derived(discs.findIndex((disc) => disc.state !== "taken" && disc.state !== "locked"));
  $effect(() => {
    const node = row?.children[Math.max(0, first)];
    if (node && row.scrollWidth > row.clientWidth) row.scrollTo({ left: node.offsetLeft - row.offsetLeft - 8, behavior: glide() });
  });
</script>

<aside class:wide bind:this={side}>
  {#if ui.profile}
    <div class="who">
      <p class="hello cut">{say("welcome", ui.city)}</p>
      <div class="card">
        {#if show.picture}
          <div class="face">
            <svg viewBox="0 0 80 80" class:gone={faced} aria-hidden="true"><circle cx="40" cy="31" r="14" /><path d="M12 80c0-20 11-29 28-29s28 9 28 29z" /></svg>
            {#if ui.face}<img src={ui.face} alt="" class:there={faced} onload={() => (faced = true)} />{/if}
          </div>
        {/if}
        <div class="facts">
          <strong class="cut r-shine">{me.name ?? ""}</strong>
          {#if show.job && me.label}<span aria-label={t("job")}><i><Icon name="briefcase" size={13} /></i><b class="cut">{me.label}{me.rank ? `, ${me.rank}` : ""}</b></span>{/if}
          <div class="pair">
            {#if show.phone && page.number}<span aria-label={t("phone")}><i><Icon name="call" size={13} /></i><b class="cut">{page.number}</b></span>{/if}
            {#if show.id}<span class="id" aria-label={t("id")}><i><Icon name="id" size={13} /></i><b>{ui.id}</b></span>{/if}
          </div>
        </div>
      </div>
    </div>
  {/if}

  <div class="numbers">
    {#if page.players != null || duty.length}
      <div class="online">
        {#if page.players != null}
          <span class="all">
            <Icon name="globe" size={27} />
            <span><b><SubtleNumber value={page.players} /> / {Number(page.most).toLocaleString("en-US")}</b><small class="cut">{t("online")}</small></span>
          </span>
        {/if}
        {#each duty as service (service.name)}
          <span class="service" role="img" aria-label={`${service.label} ${service.count}`} onpointerenter={(e) => tip(e, service.label)} onpointerleave={leave}><i><Icon name={service.icon} size={14} /></i><b><SubtleNumber value={service.count} /></b></span>
        {/each}
      </div>
    {/if}

    {#if ui.has.rewards}
      <button type="button" class="time r-on" disabled={!page.rewards} onclick={() => press("own:rewards")} aria-label={t("rewards")}>
        <span class="cut">{page.rewards ? (page.rewards.still ? t("standing") : t("today")) : t("session")}</span>
        <strong class="r-shine" class:still={page.rewards?.still}>{hms(seconds)}</strong>
      </button>
      {#if discs.length}
        <div class="row" class:full={discs.length > 4} bind:this={row} use:sideways>
          {#each discs as disc, i (disc.minutes)}
            <button type="button" class={disc.state} onclick={() => press("own:rewards")} aria-label={`${label(disc.minutes)} ${disc.label ?? ""}`} onpointerenter={(e) => tip(e, disc.label && `${disc.label}${disc.count > 1 ? ` x${disc.count.toLocaleString("en-US")}` : ""}`)} onpointerleave={leave}>
              {#if i > 0}<i class="line"></i>{/if}
              <i class="disc">
                <svg viewBox="0 0 48 48" aria-hidden="true"><circle cx="24" cy="24" r="22" /><circle class="part" cx="24" cy="24" r="22" pathLength="100" style="stroke-dashoffset:{100 - disc.part * 100}" /></svg>
                <span><Thing thing={disc} /></span>
                {#if disc.state === "taken"}<em><Icon name="check" size={11} /></em>{:else if disc.state === "locked"}<em class="shut"><Icon name="lock" size={11} /></em>{/if}
              </i>
              <small>{label(disc.minutes)}</small>
            </button>
          {/each}
        </div>
      {/if}
    {/if}
  </div>
  <span class="tip" class:seen={hint.on} style="left:{hint.x}px;top:{hint.y}px"><span class="cut">{hint.text}</span></span>
</aside>

<style>
  .tip {
    position: absolute;
    z-index: 2;
    max-width: 48%;
    padding: calc(5 * var(--u)) calc(13 * var(--u));
    border-radius: 999px;
    background: #0a0d15;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.2);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    white-space: nowrap;
    opacity: 0;
    transform: translate(-50%, calc(-100% - 2 * var(--u)));
    pointer-events: none;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .tip span {
    display: block;
  }
  .seen {
    opacity: 1;
    transform: translate(-50%, calc(-100% - 6 * var(--u)));
  }
  aside {
    position: relative;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    min-width: 0;
    padding: calc(14 * var(--u)) calc(16 * var(--u)) calc(12 * var(--u));
    border-radius: calc(16 * var(--u));
    background: radial-gradient(circle at 50% 110%, rgba(var(--accent-rgb), 0.13), transparent 62%), rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge);
  }
  .wide {
    flex-direction: row;
    align-items: center;
    gap: calc(48 * var(--u));
    padding: calc(28 * var(--u)) calc(56 * var(--u));
  }
  .wide > div {
    flex: 1 1 0;
    min-width: 0;
  }
  .who {
    display: grid;
    gap: calc(11 * var(--u));
  }
  .hello {
    font-size: calc(13.5 * var(--u));
    line-height: 1.4;
    text-align: center;
    color: var(--text-2);
  }
  .card {
    display: flex;
    align-items: center;
    gap: calc(13 * var(--u));
    height: calc(100 * var(--u));
    padding: calc(11 * var(--u));
    border-radius: calc(20 * var(--u));
    background: linear-gradient(180deg, rgba(50, 58, 76, 0.5), rgba(14, 17, 25, 0.75));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.1);
  }
  .face {
    position: relative;
    flex: none;
    overflow: hidden;
    width: calc(74 * var(--u));
    height: calc(76 * var(--u));
    border-radius: calc(12 * var(--u));
    background: radial-gradient(circle at 50% 20%, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.1) 80%) var(--deep);
  }
  .face svg,
  .face img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .face svg {
    fill: rgba(215, 238, 255, 0.24);
  }
  .face img {
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .face .there {
    opacity: 1;
  }
  .face .gone {
    opacity: 0;
  }
  .facts {
    display: grid;
    flex: 1;
    gap: calc(5 * var(--u));
    min-width: 0;
  }
  .facts strong {
    font-family: var(--font-head);
    font-size: calc(15.5 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  .facts span {
    display: flex;
    align-items: center;
    gap: calc(5 * var(--u));
    min-width: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.4;
  }
  .facts b {
    font-weight: 500;
    color: var(--text-2);
  }
  .facts i,
  .service i {
    display: grid;
    flex: none;
    place-items: center;
    width: calc(21 * var(--u));
    height: calc(21 * var(--u));
    border-radius: 50%;
    background: #090c13;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.15);
    color: var(--text-2);
  }
  .pair {
    display: flex;
    gap: calc(8 * var(--u));
    min-width: 0;
  }
  .id {
    flex: none;
  }
  .numbers {
    display: grid;
    gap: calc(14 * var(--u));
  }
  .online {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(8 * var(--u));
    padding-top: calc(12 * var(--u));
    border-top: calc(1 * var(--u)) solid rgba(255, 255, 255, 0.1);
    font-family: var(--font-head);
  }
  .wide .online {
    padding-top: 0;
    border-top: 0;
  }
  .all {
    display: flex;
    flex: 0 1 auto;
    align-items: center;
    gap: calc(8 * var(--u));
    min-width: 0;
    color: var(--accent);
  }
  .all > span {
    display: grid;
    min-width: 0;
  }
  .all b {
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    white-space: nowrap;
  }
  .all small {
    font-size: calc(11.5 * var(--u));
    line-height: 1.35;
    color: var(--text-2);
  }
  .service {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(6 * var(--u));
    font-size: calc(13.5 * var(--u));
  }
  .service i {
    color: var(--accent);
  }
  .service b {
    font-weight: 600;
  }
  .time {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    height: calc(42 * var(--u));
    padding: 0 calc(24 * var(--u));
    border: 0;
    border-radius: 999px;
    color: var(--lit);
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    cursor: pointer;
  }
  .time:disabled {
    cursor: default;
  }
  .time:hover:not(:disabled) {
    color: #ffffff;
  }
  .time strong {
    font-size: calc(17.5 * var(--u));
    font-weight: 600;
    transition: opacity var(--dur) var(--ease);
  }
  .still {
    opacity: 0.55;
  }
  .row {
    display: flex;
    justify-content: space-around;
    margin: calc(-3 * var(--u)) calc(-8 * var(--u)) 0;
    padding-top: calc(3 * var(--u));
    overflow-x: auto;
  }
  .full {
    justify-content: flex-start;
  }
  .row button {
    position: relative;
    display: grid;
    flex: 1 0 calc(59 * var(--u));
    justify-items: center;
    gap: calc(4 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    font-family: var(--font-head);
    color: var(--text-2);
    cursor: pointer;
  }
  .row button:focus-visible {
    outline-offset: calc(-2 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .row small {
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  .line {
    position: absolute;
    top: calc(21 * var(--u));
    right: calc(50% + 22 * var(--u));
    width: calc(100% - 44 * var(--u));
    height: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.14);
  }
  .taken .line,
  .ready .line {
    background: rgba(var(--accent-rgb), 0.6);
  }
  .disc {
    position: relative;
    display: grid;
    place-items: center;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
  }
  .disc svg {
    position: absolute;
    inset: 0;
    transform: rotate(-90deg);
  }
  circle {
    fill: none;
    stroke: rgba(255, 255, 255, 0.17);
    stroke-width: 2.6;
  }
  .face circle {
    fill: inherit;
    stroke: none;
  }
  .part {
    stroke: var(--accent);
    stroke-dasharray: 100;
    transition: stroke-dashoffset var(--dur) var(--ease);
  }
  .disc > span {
    position: relative;
    width: calc(25 * var(--u));
    height: calc(25 * var(--u));
  }
  .ready .disc {
    background: radial-gradient(circle at 50% 12%, var(--accent), rgba(var(--accent-rgb), 0.34) 95%) var(--deep);
    box-shadow: 0 0 calc(15 * var(--u)) rgba(var(--accent-rgb), 0.5);
  }
  .ready small {
    color: #ffffff;
  }
  .taken .disc > span,
  .locked .disc > span {
    opacity: 0.4;
  }
  em {
    position: absolute;
    right: calc(-3 * var(--u));
    bottom: calc(-2 * var(--u));
    display: grid;
    place-items: center;
    width: calc(17 * var(--u));
    height: calc(17 * var(--u));
    border-radius: 50%;
    background: var(--accent);
    box-shadow: 0 0 0 calc(2 * var(--u)) #080b12;
    color: #ffffff;
  }
  .shut {
    background: #3a4152;
  }
</style>
