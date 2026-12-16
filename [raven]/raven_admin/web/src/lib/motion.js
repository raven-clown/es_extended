export function ms(name, fallback) {
  const v = parseFloat(getComputedStyle(document.documentElement).getPropertyValue(name));
  return Number.isFinite(v) ? v : fallback;
}

function bezier(x1, y1, x2, y2) {
  const cx = 3 * x1;
  const bx = 3 * (x2 - x1) - cx;
  const ax = 1 - cx - bx;
  const cy = 3 * y1;
  const by = 3 * (y2 - y1) - cy;
  const ay = 1 - cy - by;
  const sx = (t) => ((ax * t + bx) * t + cx) * t;
  const sy = (t) => ((ay * t + by) * t + cy) * t;
  const dx = (t) => (3 * ax * t + 2 * bx) * t + cx;
  return (x) => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 6; i++) {
      const d = dx(t);
      if (Math.abs(d) < 1e-6) break;
      t -= (sx(t) - x) / d;
    }
    return sy(Math.min(1, Math.max(0, t)));
  };
}

export const smooth = bezier(0.22, 1, 0.36, 1);
export const reduced = typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
export const flipMotion = { duration: reduced ? 0 : 250, easing: smooth };

function card(duration) {
  return () => ({
    duration: reduced ? 0 : duration,
    easing: smooth,
    css: (t) => `opacity: ${t}; transform: scale(${0.96 + 0.04 * t}); filter: blur(${2 * (1 - t)}px);`,
  });
}

export const cardIn = card(250);
export const cardOut = card(150);

export function tabsPill(bar, index) {
  let current = index;
  const pill = () => bar.querySelector(":scope > .t-tabs-pill");
  const tabs = () => [...bar.querySelectorAll(":scope > .t-tab")];

  function moveTo(animate) {
    const p = pill();
    const tab = tabs()[current];
    if (!p) return;
    if (!tab) {
      p.style.opacity = "0";
      return;
    }
    p.style.opacity = "";
    if (!animate) {
      const prev = p.style.transition;
      p.style.transition = "none";
      p.style.transform = `translateX(${tab.offsetLeft}px)`;
      p.style.width = `${tab.offsetWidth}px`;
      void p.offsetWidth;
      p.style.transition = prev;
    } else {
      p.style.transform = `translateX(${tab.offsetLeft}px)`;
      p.style.width = `${tab.offsetWidth}px`;
    }
  }

  const ro = new ResizeObserver(() => moveTo(false));
  ro.observe(bar);
  const frame = requestAnimationFrame(() => {
    moveTo(false);
    tabs().forEach((t) => ro.observe(t));
  });

  return {
    update(next) {
      if (next === current) return moveTo(false);
      current = next;
      moveTo(true);
    },
    destroy() {
      cancelAnimationFrame(frame);
      ro.disconnect();
    },
  };
}

export function digits(group, text) {
  let current = String(text ?? "");
  group.textContent = current;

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

  return {
    update(next) {
      const str = String(next ?? "");
      if (str !== current) setDigits(str);
    },
  };
}

export function subtle(number, value) {
  let prevValue = Number(value) || 0;
  let prevText = prevValue.toLocaleString("en-US");
  number.textContent = prevText;

  function setValue(next) {
    const str = next.toLocaleString("en-US");
    const sameLength = prevText.length === str.length;
    number.style.setProperty("--subtle-dir", next >= prevValue ? "1" : "-1");
    number.setAttribute("aria-label", str);
    number.classList.remove("is-animating");
    number.replaceChildren();
    [...str].forEach((ch, i) => {
      if (sameLength && prevText[i] === ch) {
        number.append(ch);
        return;
      }
      const slot = document.createElement("span");
      slot.className = "t-subtle-slot";
      if (sameLength) {
        const old = document.createElement("span");
        old.className = "t-subtle-old";
        old.setAttribute("aria-hidden", "true");
        old.textContent = prevText[i];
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
  }

  return {
    update(next) {
      const n = Number(next) || 0;
      if (n !== prevValue) setValue(n);
    },
  };
}
