export function cssMs(name, fallback) {
  if (typeof document === "undefined") return fallback;
  const v = parseFloat(getComputedStyle(document.documentElement).getPropertyValue(name));
  return Number.isFinite(v) ? v : fallback;
}

export class Presence {
  mounted = $state(false);
  open = $state(false);
  closing = $state(false);
  #timer = 0;
  #raf = 0;

  constructor(closeVar, fallback = 150) {
    this.closeVar = closeVar;
    this.fallback = fallback;
  }

  show() {
    clearTimeout(this.#timer);
    cancelAnimationFrame(this.#raf);
    this.closing = false;
    if (this.open) return;
    this.mounted = true;
    this.#raf = requestAnimationFrame(() => {
      this.#raf = requestAnimationFrame(() => (this.open = true));
    });
  }

  hide() {
    cancelAnimationFrame(this.#raf);
    if (!this.mounted) return;
    this.open = false;
    this.closing = true;
    clearTimeout(this.#timer);
    this.#timer = setTimeout(() => {
      this.closing = false;
      this.mounted = false;
    }, cssMs(this.closeVar, this.fallback));
  }

  set(v) {
    if (v) this.show();
    else this.hide();
  }
}
