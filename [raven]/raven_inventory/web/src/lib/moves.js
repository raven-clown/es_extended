import { favOf, refusal } from "./items.js";

// The bag is "primary", the containers next to it are "second" and "third"
export const PANES = ["primary", "second", "third"];

export const boxOf = (boxes, pane) => boxes[PANES.indexOf(pane) - 1] || null;

export const paneOf = (slot) => PANES[slot] || null;

export const mayPut = (box) => !!box && box.access?.put !== false && box.info?.rights?.put !== false;

export const mayTake = (box) => !!box && box.info?.rights?.take !== false;

// Where a click with a key sends an item: the chosen place, and from there back
export function destination(from, sendTo, boxes) {
  if (!boxes.length) return null;
  const chosen = sendTo === "primary" || boxOf(boxes, sendTo) ? sendTo : "primary";
  if (chosen !== from) return chosen;
  return from === "primary" ? "second" : "primary";
}

// The chosen place after a container is taken off the screen: the second one moves up when the first one goes
export function sendToAfter(sendTo, slot) {
  const at = PANES.indexOf(sendTo);
  if (at < 1 || at === slot) return "primary";
  return PANES[at > slot ? at - 1 : at];
}

export function actionOf(from, to) {
  if (!from || !to || from === to) return null;
  if (from === "primary") return "put";
  return to === "primary" ? "take" : "pass";
}

// Why an item cannot go from one place to another, null when it can
export function moveRefusal(boxes, bound, item, from, to) {
  const act = actionOf(from, to);
  if (!act) return "put";
  if (act !== "put") {
    const source = boxOf(boxes, from);
    if (!mayTake(source)) return "take";
    const why = refusal(source.access, source.block, bound, item, "second");
    if (why) return why;
  }
  if (act !== "take") {
    const target = boxOf(boxes, to);
    if (!mayPut(target)) return "put";
    return refusal(target.access, target.block, bound, item, "primary");
  }
  return null;
}

// How a tile looks: refused when it can go nowhere at all
export function tileRefusal(boxes, bound, item, from) {
  if (!boxes.length) return null;
  if (from !== "primary") return moveRefusal(boxes, bound, item, from, "primary");
  if (boxes.every((box) => box.access)) return null;
  let first = null;
  for (let i = 0; i < boxes.length; i++) {
    const why = moveRefusal(boxes, bound, item, from, paneOf(i + 1));
    if (!why) return null;
    first = first || why;
  }
  return first;
}

// True when the player has no right to move anything from here. Such a list is dimmed as a whole, nothing in it is wrong
export function noRight(boxes, from) {
  if (from === "primary") return boxes.length > 0 && boxes.every((box) => box.info && !mayPut(box));
  const box = boxOf(boxes, from);
  return !!box?.info && !mayTake(box);
}

export function amountFor(item, how) {
  if (item.type === "weapon") return 1;
  const count = Math.floor(Number(item.count) || 0);
  if (count < 1) return 0;
  if (how === "half") return Math.max(1, Math.floor(count / 2));
  return how === "one" ? 1 : count;
}

export function clickOf(e, clicks) {
  if (e.shiftKey) return clicks?.shift || null;
  if (e.ctrlKey || e.metaKey) return clicks?.ctrl || null;
  if (e.altKey) return clicks?.alt || null;
  return null;
}

// What goes when everything of a list goes: once each, without what stays in the bag or is not allowed there
export function allOf(list, { boxes, bound, from, to, favorites = [], rules = null }) {
  const seen = new Map();
  const out = [];
  for (const item of list) {
    const type = item.type || "items";
    const id = `${type}:${item.name}`;
    if (seen.has(id)) {
      // Pieces that do not stack have a tile each
      if (type === "items") seen.get(id).count += Math.floor(Number(item.count) || 0);
      continue;
    }
    if (!["items", "accounts", "weapon"].includes(type)) continue;
    if (from === "primary" && rules) {
      if (rules[type] === false) continue;
      if (rules.favorites !== true && favorites.includes(favOf(item))) continue;
    }
    if (moveRefusal(boxes, bound, item, from, to)) continue;
    const entry = { type, name: item.name, count: Math.floor(Number(item.count) || 0) };
    seen.set(id, entry);
    out.push(entry);
  }
  return out;
}

// Slots a container counts: every different item and every different weapon
export function slotsUsed(list) {
  const names = new Set();
  for (const item of list) if (item.type === "items" || item.type === "weapon") names.add(`${item.type}:${item.name}`);
  return names.size;
}

export const keyIs = (e, key) => !!key && (e.key.toLowerCase() === String(key).toLowerCase() || e.code === `Key${String(key).toUpperCase()}` || e.code === `Digit${key}`);
