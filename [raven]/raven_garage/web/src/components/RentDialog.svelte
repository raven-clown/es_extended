<script>
  import { tick } from "svelte";
  import Modal from "./Modal.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Icon from "./Icon.svelte";
  import { sc } from "../lib/vehicles.js";

  let { open, v, t, rent, onsend, oncancel } = $props();

  let target = $state("");
  let hours = $state(24);
  let price = $state(1000);
  let first = $state(null);

  const maxHours = $derived(rent?.maxHours || 168);
  const maxPrice = $derived(rent?.maxPrice || 10000000);
  const fee = $derived(Math.max(0, Math.floor((rent?.fee || 0) + (price * (rent?.feePercent || 0)) / 100)));
  const valid = $derived(Number(target) > 0 && hours >= 1 && hours <= maxHours && price >= 1 && price <= maxPrice);

  $effect(() => {
    if (!open) return;
    target = "";
    hours = Math.min(24, maxHours);
    price = Math.min(1000, maxPrice);
    tick().then(() => setTimeout(() => first?.focus(), 30));
  });

  function submit() {
    if (valid && v) onsend(v, { target: Number(target), hours, price });
  }

  function key(e) {
    e.stopPropagation();
    if (e.key === "Enter") submit();
    else if (e.key === "Escape") oncancel();
  }

  function stepKey(e) {
    e.stopPropagation();
    if (e.key === "Escape") oncancel();
  }
</script>

<Modal {open} kind="rent" onscrim={oncancel}>
  {#if v}
    <div class="dlg-head">
      <i class="r-disc"><Icon name="key" /></i>
      <div class="dlg-titles">
        <div class="dlg-title">{sc(t.rent_title).replace("%s", v.name || v.label)}</div>
        <div class="dlg-sub"><span class="plate-tag">{v.plate}</span></div>
      </div>
    </div>
    <label class="field">
      <span>{sc(t.rent_target)}</span>
      <input class="text-input" bind:this={first} bind:value={target} type="number" min="1" placeholder="0" onkeydown={key} />
    </label>
    <div class="field">
      <span>{sc(t.rent_hours)}</span>
      <Stepper bind:value={hours} min={1} max={maxHours} step={1} big={24} onkey={stepKey} />
    </div>
    <div class="field">
      <span>{sc(t.rent_price)}</span>
      <Stepper bind:value={price} min={1} max={maxPrice} step={1000} big={10000} prefix="$" onkey={stepKey} />
    </div>
    <div class="r-tear"></div>
    <div class="dlg-rows">
      <div>
        <span>{sc(t.rent_fee)}</span>
        {#if fee > 0}<b class="cost">-$<SubtleNumber value={fee} /></b>{:else}<b>{sc(t.free)}</b>{/if}
      </div>
      <div><span>{sc(t.rent_get)}</span><b class="gain">$<SubtleNumber value={price} /></b></div>
    </div>
    <div class="dlg-actions">
      <button class="r-pill" onclick={oncancel}>{sc(t.cancel)}</button>
      <button class="r-go" class:off={!valid} onclick={submit}>{sc(t.rent_send)}</button>
    </div>
  {/if}
</Modal>
