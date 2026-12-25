<script>
  import Icon from "../Icon.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import { bank } from "../../lib/bank.svelte.js";
  import { t } from "../../lib/phone.svelte.js";

  // How often a transfer repeats. times 0 goes on until it is ended
  let { every = $bindable(), times = $bindable(), onclose } = $props();
  const ways = [null, ...["daily", "weekly", "monthly"].filter((way) => bank.schedule[way])];
  const MOST = 99;
  // From no end to two times and back
  const step = (by) => (times = by > 0 ? Math.min(MOST, times ? times + 1 : 2) : times > 2 ? times - 1 : 0);
</script>

<Sheet title={t("repeat_it")} {onclose}>
  <div class="group">
    {#each ways as way (way)}<Row label={t(way ? `repeat_${way}` : "repeat_never")} check={every === way} onclick={() => (every = way)} />{/each}
  </div>
  <div class="times" class:off={!every} aria-hidden={!every}>
    <span><b>{t("repeat_times")}</b><small>{t(times ? "repeat_times_text" : "repeat_always_text", times)}</small></span>
    <button class="rnd press" onclick={() => step(-1)} disabled={!every || !times} aria-label={t("repeat_less")}><Icon name="minus" size={20} width={2.2} /></button>
    <em>{times || t("repeat_always")}</em>
    <button class="rnd press" onclick={() => step(1)} disabled={!every || times >= MOST} aria-label={t("repeat_more")}><Icon name="plus" size={20} width={2.2} /></button>
  </div>
  <p class="hint">{t("repeat_text")}</p>
  <button class="btn main press" onclick={onclose}>{t("done")}</button>
</Sheet>

<style>
  .times {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-top: 12px;
    padding: 12px 14px 12px 16px;
    border-radius: 20px;
    background: var(--card);
    box-shadow: var(--card-hi);
    transition: opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0.4;
  }
  span {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  em {
    min-width: 72px;
    text-align: center;
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .rnd {
    flex: none;
    width: 40px;
    height: 40px;
    background: var(--card2);
  }
  .btn {
    width: 100%;
    margin-top: 16px;
  }
</style>
