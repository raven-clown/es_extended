<script>
  import Icon from "./Icon.svelte";

  let { value = $bindable(1), min = 1, max = 1, format = (n) => String(n) } = $props();

  let group;
  let current = null;

  function clamp(n) {
    n = Math.floor(Number(n));
    if (!Number.isFinite(n)) n = min;
    return Math.min(max, Math.max(min, n));
  }

  function bump(dir, e) {
    value = clamp(value + dir * (e.shiftKey ? 10 : 1));
  }

  function setDigits(str) {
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
    const str = format(value);
    if (!group) return;
    if (current === null) {
      group.textContent = str;
      current = str;
      return;
    }
    if (str !== current) setDigits(str);
  });
</script>

<div class="stepper">
  <button type="button" class="step" class:dim={value <= min} disabled={value <= min} onclick={(e) => bump(-1, e)} aria-label="Less">
    <Icon name="minus" size={16} />
  </button>
  <div class="digits"><span class="t-digit-group" bind:this={group}></span></div>
  <button type="button" class="step" class:dim={value >= max} disabled={value >= max} onclick={(e) => bump(1, e)} aria-label="More">
    <Icon name="plus" size={16} />
  </button>
</div>

<style>
  .stepper {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(6 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .step {
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--surface-3);
    color: var(--text);
    cursor: pointer;
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    transition:
      transform 150ms var(--ease),
      opacity 150ms var(--ease),
      background-color 150ms var(--ease);
  }
  .step:hover:not(:disabled) {
    background: #262c3c;
  }
  .step:active:not(:disabled) {
    transform: scale(0.95);
  }
  .step.dim {
    opacity: 0.35;
    cursor: default;
  }
  .digits {
    flex: 1;
    min-width: 0;
    display: flex;
    justify-content: center;
    overflow: hidden;
    font-family: var(--font-head);
    font-weight: 600;
    font-size: calc(28 * var(--u));
    line-height: 1.2;
    font-variant-numeric: tabular-nums;
    color: var(--text);
  }
  @media (prefers-reduced-motion: reduce) {
    .step {
      transition: none;
    }
    .step:active:not(:disabled) {
      transform: none;
    }
  }
</style>
