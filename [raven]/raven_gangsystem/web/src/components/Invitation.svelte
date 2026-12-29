<script>
  import Badge from "./Badge.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, toneOf, typeOf } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";
  import { send } from "../lib/nui.js";

  const t = $derived(app.t);
  const card = $derived(app.invite);
  let left = $state(0);

  $effect(() => {
    const till = Date.now() + card.seconds * 1000;
    const tick = () => {
      left = Math.ceil((till - Date.now()) / 1000);
      if (left <= 0) app.invite = null;
    };
    tick();
    const timer = setInterval(tick, 250);
    return () => clearInterval(timer);
  });

  function answer(yes) {
    app.sound(yes ? "click" : "back");
    send("answer", { yes });
    app.invite = null;
  }
</script>

{#if card}
  <div class="invitation" style="--tone:{toneOf(card.gang.color)}" in:rise>
    <div>
      <div class="who">
        <Badge gang={card.gang} size={76} />
        <div class="cut">
          <h2 class="cut">{card.gang.name}</h2>
          <div class="cut">{fill(t.type_tier, { type: typeOf(app.config, card.gang.type).label, tier: card.gang.tier })}</div>
          <div class="cut muted">{fill(t.invited_by, { name: card.by })}</div>
        </div>
      </div>
      <div class="two">
        <button type="button" class="btn main-one" onclick={() => answer(true)}>{t.accept} <kbd>{card.yes}</kbd></button>
        <button type="button" class="btn" onclick={() => answer(false)}>{t.decline} <kbd>{card.no}</kbd></button>
      </div>
      <span class="r-bar time" role="timer" aria-label={fill(t.invited_seconds, { seconds: left })}><i style="animation-duration:{card.seconds}s"></i></span>
    </div>
  </div>
{/if}
