<script>
  import { money } from "../lib/vehicles.js";

  let { v, t, rent, onsend, oncancel } = $props();

  let target = $state("");
  let hours = $state(24);
  let price = $state("");
  let first = $state(null);

  const priceNum = $derived(Math.floor(Number(price) || 0));
  const hoursNum = $derived(Math.floor(Number(hours) || 0));
  const fee = $derived(Math.max(0, Math.floor((rent?.fee || 0) + (priceNum * (rent?.feePercent || 0)) / 100)));
  const valid = $derived(
    Number(target) > 0 && hoursNum >= 1 && hoursNum <= (rent?.maxHours || 168) && priceNum >= 1 && priceNum <= (rent?.maxPrice || 10000000)
  );

  $effect(() => {
    queueMicrotask(() => first?.focus());
  });

  function submit() {
    if (valid) onsend(v, { target: Number(target), hours: hoursNum, price: priceNum });
  }

  function key(e) {
    e.stopPropagation();
    if (e.key === "Enter") submit();
    else if (e.key === "Escape") oncancel();
  }
</script>

<div class="modal-back" onclick={oncancel} oncontextmenu={(e) => e.preventDefault()}>
  <div class="modal" onclick={(e) => e.stopPropagation()}>
    <div class="modal-title">{t.rent_title.replace("%s", v.name || v.label)}</div>
    <div class="modal-sub">{v.plate}</div>
    <label>
      <span>{t.rent_target}</span>
      <input bind:this={first} bind:value={target} type="number" min="1" onkeydown={key} />
    </label>
    <label>
      <span>{t.rent_hours}</span>
      <input bind:value={hours} type="number" min="1" max={rent?.maxHours} onkeydown={key} />
    </label>
    <label>
      <span>{t.rent_price}</span>
      <input bind:value={price} type="number" min="1" max={rent?.maxPrice} onkeydown={key} />
    </label>
    <div class="modal-rows">
      <div><span>{t.rent_fee}</span><b class="cost">{fee > 0 ? "-" + money(fee) : t.free}</b></div>
      <div><span>{t.rent_get}</span><b class="gain">{money(priceNum)}</b></div>
    </div>
    <div class="modal-actions">
      <button class="ghost" onclick={oncancel}>{t.cancel}</button>
      <button class="primary" disabled={!valid} onclick={submit}>{t.rent_send}</button>
    </div>
  </div>
</div>
