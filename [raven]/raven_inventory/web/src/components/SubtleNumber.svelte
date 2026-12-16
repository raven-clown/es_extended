<script>
  let { value = 0, format = (n) => Number(n).toLocaleString("en-US") } = $props();

  let number;
  let prevValue = null;
  let prevText = "";

  $effect(() => {
    const next = Number(value) || 0;
    const str = format(next);
    if (!number) return;
    if (prevValue === null) {
      number.textContent = str;
      number.setAttribute("aria-label", str);
      prevValue = next;
      prevText = str;
      return;
    }
    if (str === prevText) return;
    const prev = prevText;
    const sameLength = prev.length === str.length;
    number.style.setProperty("--subtle-dir", next >= prevValue ? "1" : "-1");
    number.setAttribute("aria-label", str);
    number.classList.remove("is-animating");
    number.replaceChildren();
    [...str].forEach((ch, i) => {
      if (sameLength && prev[i] === ch) {
        number.append(ch);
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
      number.appendChild(slot);
    });
    prevValue = next;
    prevText = str;
    void number.offsetHeight;
    number.classList.add("is-animating");
  });
</script>

<span class="t-subtle-number" bind:this={number}></span>
