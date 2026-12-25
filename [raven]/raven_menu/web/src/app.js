import { createDialog } from "./dialog.js";
import { reduced } from "./dom.js";
import { createFrame } from "./frame.js";
import { createRows } from "./rows.js";
import { createTable } from "./table.js";
import { cross } from "./view.js";

export function createApp(root, send) {
  const menus = [];
  const frames = new Map();
  let setup = null;
  let active = null;
  let planned = false;

  const slotOf = (message) => `${message.kind} ${message.align} ${message.width}`;

  // What is in front of each kind shows. A list of rows stays visible behind a field, unless the field covers it
  const arrange = () => {
    planned = false;
    const front = menus[menus.length - 1] ?? null;
    const shown = new Map();
    for (const menu of menus) shown.set(menu.kind, menu);
    const wanted = new Map([...shown.values()].map((menu) => [menu.slot, menu]));

    const show = (menu) => {
      const frame = frames.get(menu.slot) ?? createFrame(root, menu, setup);
      frames.set(menu.slot, frame);
      const last = frame.current;
      frame.show(menu.view, !last || !(last.id > menu.id));
      frame.panel.classList.toggle("behind", menu !== front);
      return frame;
    };

    if (front) {
      const box = show(front).panel.getBoundingClientRect();
      for (const [slot, menu] of wanted) {
        if (menu === front) continue;
        const frame = show(menu);
        if (cross(frame.panel.getBoundingClientRect(), box)) frame.hide(true);
      }
    }
    for (const [slot, frame] of frames) if (!wanted.has(slot)) frame.hide();

    if (front?.view !== active) {
      active = front?.view ?? null;
      if (active?.focus) active.focus();
      else document.activeElement?.blur?.();
    }
  };

  const plan = () => {
    if (planned) return;
    planned = true;
    requestAnimationFrame(arrange);
  };

  const make = (message) => {
    const margin = setup.margin.places?.[message.align] ?? setup.margin;
    const room = 1080 / setup.scale - margin.y - (/^(top|bottom)/.test(message.align) ? setup.margin.y : margin.y);
    if (message.kind === "dialog") return createDialog(message, setup, send);
    if (message.kind === "list") return createTable(message, setup, send, room);
    return createRows(message, setup, room);
  };

  const find = (id) => menus.find((menu) => menu.id === id);

  const actions = {
    setup(message) {
      setup = { ...message, still: () => reduced() || message.motion === 0 };
      const style = document.documentElement.style;
      style.setProperty("--scale", message.scale);
      style.setProperty("--motion", message.motion);
      for (const frame of frames.values()) frame.panel.parentNode.remove();
      frames.clear();
      menus.length = 0;
      active = null;
    },
    open(message) {
      const slot = slotOf(message);
      const last = frames.get(slot)?.current;
      const same = last && last.name === message.key && last.fits?.(message) !== false && !menus.some((menu) => menu.view === last);
      const view = same ? last : make(message);
      if (same) view.again(message);
      view.id = message.id;
      view.name = message.key;
      if (same && view === active) active = null;
      menus.push({ id: message.id, kind: message.kind, align: message.align, width: message.width, slot, view });
      plan();
    },
    refresh(message) {
      const menu = find(message.id);
      if (!menu) return;
      menu.view.refresh(message);
      plan();
    },
    move: (message) => find(message.id)?.view.move(message),
    turn: (message) => find(message.id)?.view.turn(message),
    press: (message) => find(message.id)?.view.press(),
    close(message) {
      const i = menus.findIndex((menu) => menu.id === message.id);
      if (i < 0) return;
      menus.splice(i, 1);
      plan();
    },
  };

  document.addEventListener("keydown", (event) => active?.key?.(event), true);
  // A click beside the field must not take the cursor out of it
  document.addEventListener("mousedown", (event) => {
    if (!event.target.closest?.("input, textarea")) event.preventDefault();
  });
  window.addEventListener("resize", () => {
    for (const frame of frames.values()) frame.size();
  });

  return {
    handle(message) {
      if (message && (setup || message.action === "setup")) actions[message.action]?.(message);
    },
  };
}
