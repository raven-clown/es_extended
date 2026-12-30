<script>
  import Calendar from "./Calendar.svelte";
  import Close from "./Close.svelte";
  import Icon from "./Icon.svelte";
  import Streak from "./Streak.svelte";
  import Tabs from "./Tabs.svelte";
  import Tip from "./Tip.svelte";
  import Today from "./Today.svelte";
  import { dissolve } from "../lib/motion.js";
  import { date, stateOf } from "../lib/rules.js";
  import { say, t, takeAll, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  let track = $state("normal");
  let over = $state(null);
  let face = $state(false);

  const premium = $derived(ui.rewards.premium.length > 0);
  const tabs = $derived([
    { name: "normal", label: t("normal"), icon: "gift" },
    { name: "premium", label: t("premium"), icon: ui.page.pass ? "crown" : "lock" },
  ]);
  const until = $derived(date(ui.page.first + ui.page.length - 1, ui.months));
  const full = $derived(ui.has.calendar);
  const streak = $derived(ui.has.streak && ui.rewards.steps.length > 0);

  const ready = $derived(
    [
      ...ui.rewards.today.map((entry) => ({ kind: "today", entry, premium: false })),
      ...ui.rewards.normal.map((entry) => ({ kind: "calendar", entry, premium: false })),
      ...ui.rewards.premium.map((entry) => ({ kind: "calendar", entry, premium: true })),
      ...ui.rewards.steps.map((entry) => ({ kind: "streak", entry, premium: false })),
    ].filter((row) => stateOf(row.kind, row.entry, row.premium, ui.page, ui.time) === "ready"),
  );

  // What is under the pointer or has the focus, for the slip that says what it gives
  const hover = (node, kind, entry, isPremium) => (over = { node, kind, entry, premium: isPremium });
  const leave = () => (over = null);
</script>

<section class="r-win r-lit" class:full>
  <header>
    <span class="face">
      <i class="r-disc hole" style="--size:80"><Icon name="me" size={40} /></i>
      {#if ui.face}<img src={ui.face} alt="" class:there={face} onload={() => (face = true)} />{/if}
    </span>
    <div class="who">
      <h2><span class="r-blue">{t("title")}</span> {t("title_accent")}</h2>
      <p class="cut">{#if full}{say("round", ui.page.days, ui.page.length, until)}{:else if ui.page.pass}{t("premium_member")}{/if}</p>
      {#if full && premium}<Tabs items={tabs} value={track} onchange={(name) => (track = name)} label={t("title_accent")} />{/if}
    </div>
    <div class="top">
      <button type="button" class="r-pill all" class:off={ready.length === 0} disabled={ready.length === 0 || !!ui.asked} onclick={() => takeAll(ready)}>
        <Icon name="gift" size={15} />{t("take_all")}<b>{ready.length}</b>
      </button>
      <Close {close} />
    </div>
    <Today {hover} {leave} />
  </header>

  {#if full}
    <!-- Five rows fill it, with and without the line of the days in a row -->
    <div class="well r-well" style="--row:{streak ? 82 : 96.5}">
      <div class="page" class:on={track === "normal"} inert={track !== "normal"}><Calendar list={ui.rewards.normal} {hover} {leave} /></div>
      {#if premium}
        <div class="page right" class:on={track === "premium"} inert={track !== "premium"}><Calendar list={ui.rewards.premium} premium {hover} {leave} /></div>
      {/if}
    </div>
  {/if}

  {#if streak}<Streak {hover} {leave} />{/if}

  {#if ui.word}
    {#key ui.word}
      <p class="word {ui.word.kind}" role="status" in:dissolve={{ duration: 200 }} out:dissolve={{ duration: 150 }}><span>{ui.word.text}</span></p>
    {/key}
  {/if}
</section>

<Tip {over} />

<style>
  section {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    width: calc(908 * var(--u));
    padding: calc(20 * var(--u)) 0 calc(20 * var(--u)) calc(28 * var(--u));
    border-radius: calc(30 * var(--u));
  }
  .full {
    height: calc(732 * var(--u));
  }
  header {
    display: grid;
    grid-template: calc(34 * var(--u)) auto / auto minmax(0, 1fr) auto;
    align-items: center;
    column-gap: calc(18 * var(--u));
    row-gap: calc(9 * var(--u));
  }
  .face {
    position: relative;
    grid-row: 1 / 3;
    padding: calc(5 * var(--u));
    color: var(--text-2);
  }
  .face img {
    position: absolute;
    inset: calc(5 * var(--u));
    width: calc(80 * var(--u));
    height: calc(80 * var(--u));
    border-radius: 50%;
    object-fit: cover;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .face img.there {
    opacity: 1;
  }
  .who {
    grid-row: 1 / 3;
    min-width: 0;
  }
  h2,
  p {
    margin: 0;
  }
  h2 {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  .who p {
    min-height: calc(20 * var(--u));
    margin-bottom: calc(9 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: calc(20 * var(--u));
    color: var(--text-2);
  }
  .top {
    grid-area: 1 / 3;
    display: flex;
    justify-content: flex-end;
    gap: calc(9 * var(--u));
    padding-right: calc(28 * var(--u));
  }
  .all {
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    color: var(--lit);
    transition:
      color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .all b {
    min-width: calc(20 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: 999px;
    background: rgba(var(--accent-rgb), 0.3);
    font-weight: 600;
    line-height: calc(20 * var(--u));
    color: #ffffff;
  }
  .all.off {
    opacity: 0.4;
  }

  .well {
    position: relative;
    flex: 1;
    min-height: 0;
    margin-right: calc(28 * var(--u));
    overflow: hidden;
  }
  .page {
    position: absolute;
    inset: 0;
    opacity: 0;
    transform: translateX(calc(-14 * var(--u)));
    pointer-events: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  .page.right {
    transform: translateX(calc(14 * var(--u)));
  }
  .page.on {
    opacity: 1;
    transform: none;
    pointer-events: auto;
  }

  .word {
    position: absolute;
    right: 0;
    bottom: calc(-30 * var(--u));
    left: 0;
    display: grid;
    justify-items: center;
    pointer-events: none;
  }
  .word span {
    --own: var(--ok-rgb);
    max-width: calc(620 * var(--u));
    padding: calc(9 * var(--u)) calc(22 * var(--u));
    border-radius: calc(22 * var(--u));
    background: linear-gradient(rgba(var(--own), 0.2), rgba(var(--own), 0.32)), #080b12;
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--own), 0.85),
      0 0 0 calc(4 * var(--u)) rgba(5, 7, 12, 0.7);
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    text-align: center;
  }
  .word.bad span {
    --own: var(--red-rgb);
  }
  .word.waits span {
    --own: var(--warn-rgb);
  }
</style>
