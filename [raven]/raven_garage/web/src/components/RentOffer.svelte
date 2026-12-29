<script>
  import Modal from "./Modal.svelte";
  import CarImage from "./CarImage.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Icon from "./Icon.svelte";
  import { money, imageList, formatDate, sc } from "../lib/vehicles.js";
  import { kindOf } from "../lib/art.js";

  let { open, offer, t, images, onanswer } = $props();

  let left = $state(30);
  const sources = $derived(offer ? imageList(images, offer) : []);

  $effect(() => {
    if (!open || !offer) return;
    left = offer.timeout || 30;
    const timer = setInterval(() => {
      left = Math.max(0, left - 1);
      if (left === 0) clearInterval(timer);
    }, 1000);
    return () => clearInterval(timer);
  });
</script>

<Modal {open} scrim={false} kind="offer">
  {#if offer}
    <div class="dlg-head">
      <i class="r-disc"><Icon name="key" /></i>
      <div class="dlg-titles">
        <div class="dlg-title">{sc(t.rent_offer)}</div>
        <div class="dlg-sub">{sc(t.rent_from).replace("%s", offer.from)}</div>
      </div>
      <div class="offer-timer" class:low={left <= 10}><SubtleNumber value={left} />s</div>
    </div>
    <div class="offer-car">
      <div class="offer-pic r-well"><i class="r-floor"></i><CarImage {sources} kind={kindOf(offer)} /></div>
      <div class="offer-info">
        <div class="offer-name">{offer.name || offer.label}</div>
        <div class="offer-model">{offer.label}</div>
        <span class="plate-tag">{offer.plate}</span>
      </div>
    </div>
    <div class="r-tear"></div>
    <div class="dlg-rows">
      <div><span>{sc(t.rent_hours)}</span><b>{offer.hours}</b></div>
      <div><span>{sc(t.rent_until)}</span><b>{formatDate(offer.untilUnix)}</b></div>
      <div><span>{sc(t.rent_price)}</span><b class="cost">{money(offer.price)}</b></div>
    </div>
    <div class="dlg-actions">
      <button class="r-pill" onclick={() => onanswer(false)}>{sc(t.decline)}</button>
      <button class="r-go" onclick={() => onanswer(true)}>{sc(t.accept)}</button>
    </div>
  {/if}
</Modal>
