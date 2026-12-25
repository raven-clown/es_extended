<script>
  import Badge from "./Badge.svelte";
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // A logo that waits for the council, beside the one the gang has now
  let { gang, may } = $props();

  const t = $derived(app.t);
  const next = $derived({ ...gang, logo: gang.asks.logo });
</script>

<div class="asks">
  <Badge {gang} size={62} />
  <Icon name="next" />
  <Badge gang={next} size={104} />
  <Badge gang={next} size={62} />
  <Badge gang={next} size={38} />
  <div class="cut">
    <strong>{t.logo_waits}</strong>
    <div class="muted cut">{fill(t.logo_from, { name: gang.asks.by || "", date: app.dates.stamp(gang.asks.at) })}</div>
  </div>
  {#if may}
    <div class="right">
      <button type="button" class="btn slim bad" disabled={app.busy} onclick={() => app.act("o_logo", gang.id, false, gang.asks.logo)}>{t.logo_refuse}</button>
      <button type="button" class="btn slim main-one" disabled={app.busy} onclick={() => app.act("o_logo", gang.id, true, gang.asks.logo)}>{t.logo_allow}</button>
    </div>
  {/if}
</div>

<style>
  .asks {
    display: flex;
    flex: none;
    align-items: center;
    gap: 1.6rem;
    margin-bottom: 1.4rem;
    padding: 1.2rem 2.4rem;
    background: rgba(0, 0, 0, 0.2);
    box-shadow: inset 0 -1px 0 var(--line);
  }

  .asks strong {
    font: 600 1.7rem/1.4 var(--font-ui);
  }

  .right {
    display: flex;
    flex: none;
    gap: 1rem;
    margin-left: auto;
  }
</style>
