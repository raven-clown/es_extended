import { chevron, el, fill, hint, pixels, units } from "./dom.js";
import { write } from "./markup.js";
import { fits, follow, recent, span } from "./view.js";

const ROW = 48;
const HEAD = 62;
const FOOT = 34;
const AROUND = 12;
// A row that left the list is still seen while the list glides
const GONE_MS = 320;

const kindOf = (row) => (row.value !== undefined ? (row.fill !== undefined ? "bar" : "pick") : row.right !== undefined ? "right" : "none");

export function createRows(message, setup, room) {
  const root = el("div", "view");
  const head = el("div", "mh", root);
  const title = el("div", "tt", head);
  const count = el("span", "ct", head);
  const box = el("div", "ml", root);
  const slide = el("div", "mv", box);
  const plate = el("div", "mp", slide);
  const list = el("div", "mr", slide);
  const none = el("div", "mn", box, setup.texts.empty);
  const foot = el("div", "mf", root);
  hint([message.keys.left, message.keys.right], setup.texts.adjust, foot);
  hint([message.keys.enter], setup.texts.choose, foot);
  hint([message.keys.back], setup.texts.back, foot);
  count.hidden = !setup.on.counter;

  let rows = [];
  let at = -1;
  let top = 0;
  let shown = 1;
  let tops = [{ top: 0 }];
  let timer = 0;
  const nodes = new Map();
  const gone = GONE_MS * Math.max(1, setup.motion);

  const setValue = (node, row, by) => {
    const { slot, bar } = node.parts;
    if (bar) bar.style.setProperty("--v", row.fill);
    node.parts.less.classList.toggle("no", !row.less);
    node.parts.more.classList.toggle("no", !row.more);
    if (node.row && node.row.value === row.value) return;
    slot.querySelectorAll(".old").forEach((one) => one.remove());
    const old = slot.lastElementChild;
    const now = el("span", "", slot);
    write(now, row.value, setup.on.colors);
    if (!old) return;
    if (!by || root.classList.contains("held")) return old.remove();
    slot.style.setProperty("--d", by);
    old.className = "old";
    old.addEventListener("animationend", () => old.remove());
    now.className = "new";
  };

  const build = (node, row) => {
    const kind = kindOf(row);
    if (node.kind === kind) return;
    node.kind = kind;
    node.parts?.end?.remove();
    node.parts = {};
    node.row = null;
    if (kind === "bar" || kind === "pick") {
      const end = el("div", `sl ${kind}`, node);
      const less = chevron("l", end);
      const bar = kind === "bar" ? el("i", "", end) : null;
      const slot = kind === "pick" ? el("u", "", end) : null;
      const more = chevron("r", end);
      node.parts = { end, less, more, bar, slot: slot ?? el("u", "", end) };
    } else if (kind === "right") {
      node.parts = { end: el("span", "mt", node) };
    }
  };

  const paint = (node, row, by = 0) => {
    build(node, row);
    if (!node.row || node.row.label !== row.label) write(node.label, row.label, setup.on.colors);
    if (row.value !== undefined) setValue(node, row, by);
    else if (row.right !== undefined) {
      node.parts.end.classList.toggle("strong", row.strong === true);
      if (!node.row || node.row.right !== row.right) write(node.parts.end, row.right, setup.on.colors);
    }
    node.row = row;
  };

  const make = (i) => {
    const node = el("div", "mi", list);
    node.style.top = units(i * ROW);
    node.label = el("div", "lb", node);
    paint(node, rows[i]);
    nodes.set(i, node);
    return node;
  };

  const cut = () => {
    const [from, to] = span(tops.map((one) => one.top), shown, rows.length);
    for (const [i, node] of nodes) {
      if (i < from || i >= to) {
        node.remove();
        nodes.delete(i);
      }
    }
    for (let i = from; i < to; i++) if (!nodes.has(i)) make(i);
  };

  const settle = () => {
    clearTimeout(timer);
    timer = setTimeout(() => {
      tops = [{ top }];
      cut();
    }, gone);
  };

  const quiet = (work) => {
    box.classList.add("still");
    work();
    box.offsetHeight;
    box.classList.remove("still");
  };

  const draw = () => {
    const next = follow(top, at, shown, rows.length);
    tops = recent(tops, next, performance.now(), gone);
    if (next !== top) {
      top = next;
      settle();
    }
    cut();
    plate.hidden = at < 0;
    none.classList.toggle("on", rows.length === 0);
    plate.style.transform = `translateY(${units(Math.max(at, 0) * ROW)})`;
    slide.style.transform = `translateY(${units(-top * ROW)})`;
    for (const [i, node] of nodes) node.classList.toggle("on", i === at);
    count.textContent = rows.length ? fill(setup.texts.count, at + 1, rows.length) : "";
  };

  const jump = () => {
    top = follow(top, at, shown, rows.length);
    tops = [{ top }];
    quiet(draw);
  };

  // Gliding past thousands of rows would mean building all of them
  const leap = () => {
    jump();
    if (!setup.still()) slide.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 250 * setup.motion, easing: "cubic-bezier(0.22, 1, 0.36, 1)" });
  };

  const measure = () => {
    const slider = rows.some((row) => row.value !== undefined);
    foot.hidden = !setup.on.hints || !slider || !foot.childElementCount;
    const fit = fits(message.shown, room, HEAD + AROUND + (setup.on.hints ? FOOT : 0), ROW);
    shown = Math.max(1, Math.min(fit, rows.length));
    box.style.height = units(shown * ROW);
    // The bars of all rows stand under each other, so the widest number decides
    const digits = rows.reduce((most, row) => Math.max(most, row.digits ?? 0), 3);
    root.style.setProperty("--digits", Math.max(digits, Number(root.style.getPropertyValue("--digits")) || 0));
  };

  const view = {
    root,
    // The list may still be on its way to its new height
    height: () => root.offsetHeight - box.offsetHeight + pixels(shown * ROW),
    set(next) {
      message = next;
      write(title, next.title, setup.on.colors);
      rows = next.rows;
      at = next.at - 1;
      nodes.forEach((node) => node.remove());
      nodes.clear();
      measure();
      jump();
    },
    // The same menu was closed and opened again: it stays and only shows what is different
    again(next) {
      message = next;
      view.refresh({ title: next.title, count: next.rows.length, at: next.at, rows: next.rows.map((row, i) => [i + 1, row]) });
    },
    refresh(change) {
      if (change.title !== undefined) write(title, change.title, setup.on.colors);
      if (change.count === undefined) return;
      const before = shown;
      rows = rows.slice(0, change.count);
      for (const [i, row] of change.rows) rows[i - 1] = row;
      for (const [i, node] of nodes) if (i >= rows.length) node.remove(), nodes.delete(i);
      at = change.at - 1;
      measure();
      for (const [i] of change.rows) {
        const node = nodes.get(i - 1);
        if (node) paint(node, rows[i - 1], (rows[i - 1].fill ?? 0) < (node.row.fill ?? 0) ? -1 : 1);
      }
      if (Math.abs(follow(top, at, shown, rows.length) - top) > shown) return leap();
      if (before !== shown) settle();
      draw();
    },
    move(change) {
      root.classList.toggle("held", change.quick === true);
      const to = change.at - 1;
      const around = Math.abs(to - at) > 1 && rows.length > shown;
      at = to;
      if (around) leap();
      else draw();
    },
    turn(change) {
      root.classList.toggle("held", change.quick === true);
      rows[change.at - 1] = change.row;
      const node = nodes.get(change.at - 1);
      if (!node) return;
      paint(node, change.row, change.by);
      const arrow = change.by > 0 ? node.parts.more : node.parts.less;
      arrow?.classList.add("hit");
      setTimeout(() => arrow?.classList.remove("hit"), 150);
    },
    press() {
      plate.classList.add("press");
      setTimeout(() => plate.classList.remove("press"), 120);
    },
  };
  view.set(message);
  return view;
}
