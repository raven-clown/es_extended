<script>
  let { value } = $props();

  let el = $state(null);
  let current = null;

  function render(next) {
    const str = Number(next || 0).toLocaleString("en-US");
    el.setAttribute("aria-label", str);
    if (current === null) {
      el.textContent = str;
      current = next;
      return;
    }
    const prev = Number(current || 0).toLocaleString("en-US");
    if (prev === str) return;
    const sameLength = prev.length === str.length;
    el.style.setProperty("--subtle-dir", next >= current ? "1" : "-1");
    el.classList.remove("is-animating");
    el.replaceChildren();
    [...str].forEach((ch, i) => {
      if (sameLength && prev[i] === ch) {
        el.append(ch);
        return;
      }
      const slot = document.createElement("span");
      slot.className = "t-subtle-slot";
      if (sameLength) {
        const old = document.createElement("span");
        old.className = "t-subtle-old";
        old.setAttribute("aria-hidden", "true");
        old.textContent = prev[i];
        slot.appendChild(old);
      }
      const fresh = document.createElement("span");
      fresh.className = "t-subtle-new";
      fresh.textContent = ch;
      slot.appendChild(fresh);
      el.appendChild(slot);
    });
    current = next;
    void el.offsetHeight;
    el.classList.add("is-animating");
  }

  $effect(() => {
    if (el) render(value);
  });
</script>

<span class="t-subtle-number" bind:this={el}></span>
