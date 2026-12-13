<script>
  import { onMount } from "svelte";
  import { money, imageList, formatDate } from "../lib/vehicles.js";

  let { offer, t, images, onanswer } = $props();

  let attempt = $state(0);
  let left = $state(offer.timeout || 30);
  const sources = $derived(imageList(images, offer));
  const src = $derived(sources[Math.min(attempt, sources.length - 1)]);

  onMount(() => {
    const timer = setInterval(() => {
      left = Math.max(0, left - 1);
      if (left === 0) clearInterval(timer);
    }, 1000);
    return () => clearInterval(timer);
  });
</script>

<div class="offer" oncontextmenu={(e) => e.preventDefault()}>
  <div class="offer-head">
    <iconify-icon icon="mdi:key-chain-variant"></iconify-icon>
    <span>{t.rent_offer}</span>
    <span class="offer-timer">{left}s</span>
  </div>
  <div class="offer-body">
    <img {src} alt="" onerror={() => attempt++} />
    <div class="offer-info">
      <div class="offer-name">{offer.name || offer.label}</div>
      <div class="offer-plate">{offer.plate}</div>
      <div class="offer-from">{t.rent_from.replace("%s", offer.from)}</div>
    </div>
  </div>
  <div class="modal-rows">
    <div><span>{t.rent_hours}</span><b>{offer.hours}</b></div>
    <div><span>{t.rent_until}</span><b>{formatDate(offer.untilUnix)}</b></div>
    <div><span>{t.rent_price}</span><b class="cost">{money(offer.price)}</b></div>
  </div>
  <div class="modal-actions">
    <button class="ghost" onclick={() => onanswer(false)}>{t.decline}</button>
    <button class="primary" onclick={() => onanswer(true)}>{t.accept}</button>
  </div>
</div>
