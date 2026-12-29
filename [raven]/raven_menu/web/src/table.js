import { el, hint, pixels, units } from "./dom.js";
import { cell, mayPress, plain, write } from "./markup.js";
import { fits, shares, span } from "./view.js";

const ROW = 54;
const HEAD = 62;
const COLUMNS = 45;
const FOOT = 44;
// Rows whose texts decide how wide a column is
const SAMPLE = 200;

const pen = document.createElement("canvas").getContext("2d");

function wish(texts, buttons) {
  let most = 0;
  for (const text of texts) {
    let width = 36;
    for (const part of cell(text, buttons)) {
      pen.font = part.button === undefined ? '400 16px "Noto Sans Thai"' : '600 14.5px "Bai Jamjuree"';
      width += pen.measureText(plain(part.button ?? part.text)).width + (part.button === undefined ? 6 : 36);
    }
    most = Math.max(most, width);
  }
  return most;
}

export function createTable(message, setup, send, room) {
  const root = el("div", "view table");
  const head = el("div", "mh", root);
  const title = el("div", "tt", head);
  const names = el("div", "tr th", root);
  const box = el("div", "tb r-well", root);
  const list = el("div", "tl", box);
  const more = el("div", "te", box);
  const none = el("div", "mn", box, setup.texts.empty);
  const foot = el("div", "mf", root);
  hint(["ESCAPE"], setup.texts.close, foot);
  foot.hidden = !setup.on.hints;
  box.tabIndex = -1;

  let rows = [];
  let shown = 1;
  let scrolled = 0;
  const nodes = new Map();

  const fillCell = (node, text, buttons) => {
    node.textContent = "";
    for (const part of cell(text, buttons)) {
      if (part.button === undefined) {
        write(el("span", "", node), part.text, setup.on.colors);
        continue;
      }
      const button = el("button", "btn", node);
      write(button, part.button, setup.on.colors);
      button.addEventListener("click", () => send("button", { id: message.id, row: node.parentNode.index + 1, value: part.value, turn: message.turn }));
    }
  };

  const paint = (node, cells) => {
    while (node.childElementCount > cells.length) node.lastElementChild.remove();
    cells.forEach((text, i) => {
      const one = node.children[i] ?? el("div", "td", node);
      const buttons = node !== names && mayPress(message.buttons, i);
      if (one.source === text && one.buttons === buttons) return;
      one.source = text;
      one.buttons = buttons;
      fillCell(one, text, buttons);
    });
  };

  const draw = () => {
    const top = Math.floor(box.scrollTop / pixels(ROW));
    const [from, to] = span([top], shown + 1, rows.length, 2);
    for (const [i, node] of nodes) if (i < from || i >= to) node.remove(), nodes.delete(i);
    for (let i = from; i < to; i++) {
      if (nodes.has(i)) continue;
      const node = el("div", "tr", list);
      node.index = i;
      node.style.top = units(i * ROW);
      paint(node, rows[i]);
      nodes.set(i, node);
    }
    more.classList.toggle("on", box.scrollTop + pixels(shown * ROW) < pixels(rows.length * ROW) - 2);
  };

  const measure = () => {
    const rest = 20 + COLUMNS + (head.hidden ? 0 : HEAD) + (foot.hidden ? 0 : FOOT);
    shown = Math.max(1, Math.min(fits(message.shown, room, rest, ROW), rows.length));
    box.style.height = units(shown * ROW);
    list.style.height = units(rows.length * ROW);
    none.classList.toggle("on", rows.length === 0);
  };

  const columns = (next) => {
    const many = Math.max(next.length, ...rows.slice(0, SAMPLE).map((row) => row.length));
    paint(names, Array.from({ length: many }, (_, i) => next[i] ?? ""));
    if (root.many === many) return;
    root.many = many;
    const wishes = Array.from({ length: many }, (_, i) => wish([next[i], ...rows.slice(0, SAMPLE).map((row) => row[i])], mayPress(message.buttons, i)));
    root.style.setProperty("--columns", shares(wishes).map((share) => `minmax(0, ${share}fr)`).join(" "));
  };

  const setTitle = (text) => {
    write(title, text, setup.on.colors);
    head.hidden = !text;
  };

  const scroll = () => {
    if (!box.isConnected) return;
    scrolled = box.scrollTop;
    draw();
  };
  box.addEventListener("scroll", scroll, { passive: true });

  const view = {
    root,
    height: () => root.offsetHeight - box.offsetHeight + pixels(shown * ROW),
    set(next) {
      message = next;
      setTitle(next.title);
      rows = next.rows;
      columns(next.head);
      measure();
    },
    again(next) {
      message = next;
      view.refresh({ ...next, count: next.rows.length, rows: next.rows.map((row, i) => [i + 1, row]) });
    },
    refresh(change) {
      if (change.title !== undefined) setTitle(change.title);
      message.turn = change.turn;
      message.buttons = change.buttons;
      rows = rows.slice(0, change.count);
      for (const [i, row] of change.rows) rows[i - 1] = row;
      columns(change.head);
      measure();
      for (const [i, node] of nodes) {
        if (i >= rows.length) node.remove(), nodes.delete(i);
        else paint(node, rows[i]);
      }
      draw();
    },
    // Heights are only known once it is on the page, and a table that was taken out of it starts at the top
    shown() {
      box.scrollTop = scrolled;
      draw();
    },
    focus() {
      box.focus({ preventScroll: true });
    },
    key(event) {
      if (event.key === "Escape") {
        event.preventDefault();
        if (!event.repeat) send("cancel", { id: message.id });
      } else if (event.repeat && event.key === "Enter") {
        event.preventDefault();
      }
    },
  };
  view.set(message);
  return view;
}
