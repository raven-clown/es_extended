<script>
  import { tick } from "svelte";
  import Icon from "./Icon.svelte";

  let { value = $bindable(1), min = 1, max = 1000, step = 1, big = 10, prefix = "", onkey } = $props();

  let group = $state(null);
  let input = $state(null);
  let editing = $state(false);
  let draft = $state("");
  let current = "";

  const fmt = (n) => prefix + Number(n).toLocaleString("en-US");

  function clamp(n) {
    n = Math.floor(Number(n));
    if (!Number.isFinite(n)) n = min;
    return Math.min(max, Math.max(min, n));
  }

  function setDigits(str) {
    if (!group) return;
    if (!current) {
      group.textContent = str;
      current = str;
      return;
    }
    if (str === current) return;
    let same = 0;
    while (same < current.length && same < str.length && current[same] === str[same]) same++;
    group.classList.remove("is-animating");
    group.replaceChildren();
    [...str].forEach((ch, i) => {
      const fresh = document.createElement("span");
      fresh.className = "t-digit";
      fresh.textContent = ch;
      if (i < same || !/\d/.test(ch)) {
        fresh.dataset.same = "";
        group.appendChild(fresh);
        return;
      }
      const slot = document.createElement("span");
      slot.className = "t-digit-slot";
      const fromEnd = str.length - 1 - i;
      if (fromEnd === 1) slot.dataset.stagger = "1";
      else if (fromEnd === 0) slot.dataset.stagger = "2";
      const oldCh = current[current.length - (str.length - i)];
      if (oldCh && /\d/.test(oldCh)) {
        const old = document.createElement("span");
        old.className = "t-digit-old";
        old.setAttribute("aria-hidden", "true");
        old.textContent = oldCh;
        slot.appendChild(old);
      }
      slot.appendChild(fresh);
      group.appendChild(slot);
    });
    current = str;
    void group.offsetHeight;
    group.classList.add("is-animating");
  }

  $effect(() => {
    if (group) setDigits(fmt(value));
  });

  function bump(dir, e) {
    value = clamp(value + dir * (e.shiftKey ? big : step));
  }

  async function edit() {
    draft = String(value);
    editing = true;
    current = "";
    await tick();
    input?.focus();
    input?.select();
  }

  function commit() {
    if (!editing) return;
    value = clamp(String(draft).replace(/[^\d]/g, "") || min);
    editing = false;
  }

  function key(e) {
    if (e.key === "Enter") commit();
    else if (e.key === "ArrowUp") {
      e.preventDefault();
      bump(1, e);
      draft = String(value);
    } else if (e.key === "ArrowDown") {
      e.preventDefault();
      bump(-1, e);
      draft = String(value);
    }
    onkey?.(e);
  }
</script>

<div class="stepper r-pill">
  <button type="button" class="r-knob" class:limit={value <= min} aria-label="Decrease" onclick={(e) => bump(-1, e)}>
    <Icon name="minus" />
  </button>
  <div class="step-value">
    {#if editing}
      <input bind:this={input} bind:value={draft} inputmode="numeric" onblur={commit} onkeydown={key} />
    {:else}
      <button type="button" class="step-read" onclick={edit}><span class="t-digit-group" bind:this={group}></span></button>
    {/if}
  </div>
  <button type="button" class="r-knob" class:limit={value >= max} aria-label="Increase" onclick={(e) => bump(1, e)}>
    <Icon name="plus" />
  </button>
</div>
