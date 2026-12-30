<script>
  // transitions.dev, number subtle change
  let { value } = $props();
  let node = $state(null);
  let before = null;

  $effect(() => {
    const text = String(value);
    if (!node || before === value) return;
    if (before === null) node.textContent = text;
    else {
      node.style.setProperty("--subtle-dir", value > before ? "1" : "-1");
      const slot = document.createElement("span");
      slot.className = "t-subtle-slot";
      const old = document.createElement("span");
      old.className = "t-subtle-old";
      old.textContent = String(before);
      const fresh = document.createElement("span");
      fresh.className = "t-subtle-new";
      fresh.textContent = text;
      slot.append(old, fresh);
      node.classList.remove("is-animating");
      node.replaceChildren(slot);
      void node.offsetHeight;
      node.classList.add("is-animating");
    }
    before = value;
  });
</script>

<span class="t-subtle-number" bind:this={node}></span>
