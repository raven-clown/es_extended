<script>
  // even gives every digit the same width, for numbers that count: the font has none of its own
  let { value = 0, format = (n) => Number(n).toLocaleString("en-US"), even = false } = $props();

  let number;
  let prevValue = null;
  let prevText = "";

  function piece(tag, text) {
    const span = document.createElement("span");
    span.className = tag;
    if (even && /\d/.test(text)) span.classList.add("t-even");
    span.textContent = text;
    return span;
  }

  $effect(() => {
    const next = Number(value) || 0;
    const str = format(next);
    if (!number || str === prevText) return;
    const prev = prevText;
    const first = prevValue === null;
    const sameLength = prev.length === str.length;
    let head = 0;
    while (head < prev.length && head < str.length && prev[head] === str[head]) head += 1;
    let tail = 0;
    while (tail < prev.length - head && tail < str.length - head && prev[prev.length - 1 - tail] === str[str.length - 1 - tail]) tail += 1;
    number.style.setProperty("--subtle-dir", next >= prevValue ? "1" : "-1");
    number.setAttribute("aria-label", str);
    number.classList.remove("is-animating");
    number.replaceChildren(
      ...[...str].map((ch, i) => {
        if (first || (sameLength ? prev[i] === ch : i < head || i >= str.length - tail)) return piece("t-subtle-still", ch);
        const slot = document.createElement("span");
        slot.className = "t-subtle-slot";
        if (sameLength) {
          const old = piece("t-subtle-old", prev[i]);
          old.setAttribute("aria-hidden", "true");
          slot.append(old);
        }
        slot.append(piece("t-subtle-new", ch));
        return slot;
      }),
    );
    prevValue = next;
    prevText = str;
    if (first) return;
    void number.offsetHeight;
    number.classList.add("is-animating");
  });
</script>

<span class="t-subtle-number" bind:this={number}></span>
