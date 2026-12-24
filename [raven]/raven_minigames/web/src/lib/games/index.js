import { balance } from "./balance.js";
import { breach, print, signal, terminal } from "./hack.js";
import { dial, drill, pins, tension } from "./locks.js";
import { route, targets, wires } from "./puzzle.js";
import { align, pressure, weld } from "./steer.js";
import { pulse, stack } from "./timing.js";
import { createZone } from "./zone.js";

// Every game: next(fresh) begins a round, fresh is false after a mistake. tick(ms), press(key), release(key), click(what), aim(degrees) and view() for the picture.
// play has random, speed(), round(), held(key), step(), hit(perfect) and miss()

const pick = (list, random) => list[Math.min(list.length - 1, Math.floor(random() * list.length))];
const lengthOf = (note, play) => Math.min(10, note.length + (note.grow || 0) * play.round());
const EDGE = 0.02;

function bar(note, play) {
  const zone = createZone(note, play.random);
  let at = 0;
  let way = 1;
  return {
    next: (fresh) => fresh && zone.move(EDGE, 1 - EDGE, at),
    tick(ms) {
      at += (way * ms * play.speed()) / note.pass;
      if (at > 1) [at, way] = [Math.max(0, 2 - at), -1];
      else if (at < 0) [at, way] = [Math.min(1, -at), 1];
    },
    press: () => (zone.has(at, zone.from) ? play.hit(zone.perfect(at, zone.from)) : play.miss()),
    view: () => ({ at, from: zone.from, size: zone.size, best: zone.best }),
  };
}

function ring(note, play) {
  const zone = createZone(note, play.random);
  let at = 0;
  let key = note.keys[0];
  let back = false;
  return {
    next() {
      at = 0;
      zone.move(note.first, 1 - EDGE);
      key = pick(note.keys, play.random);
      back = !!note.reverse && play.random() < 0.5;
    },
    tick(ms) {
      at += (ms * play.speed()) / note.pass;
      if (at > zone.from + zone.size) play.miss();
    },
    press: (pressed) => (pressed === key && zone.has(at, zone.from) ? play.hit(zone.perfect(at, zone.from)) : play.miss()),
    view: () => ({ at, key, back, from: zone.from, size: zone.size, best: zone.best }),
  };
}

function hold(note, play) {
  const zone = createZone(note, play.random);
  let at = 0;
  let holding = null;
  return {
    next(fresh) {
      at = 0;
      holding = null;
      if (fresh) zone.move(note.first, 1 - EDGE);
    },
    tick(ms) {
      if (!holding) return;
      at = Math.min(1, at + (ms * play.speed()) / note.pass);
      if (at >= 1) play.miss();
    },
    press(key) {
      holding ||= key;
    },
    release(key) {
      if (key !== holding) return;
      holding = null;
      // Too short to be meant
      if (at < 0.06) at = 0;
      else if (zone.has(at, zone.from)) play.hit(zone.perfect(at, zone.from));
      else play.miss();
    },
    view: () => ({ at, holding: !!holding, from: zone.from, size: zone.size, best: zone.best }),
  };
}

function twobuttons(note, play) {
  let fill = 0;
  let turn = 0;
  return {
    next() {
      fill = 0;
      turn = 0;
    },
    tick(ms) {
      fill = Math.max(0, fill - ((note.drain / 100) * play.speed() * ms) / 1000);
    },
    press(key) {
      if (key !== note.keys[turn]) {
        fill = Math.max(0, fill - note.power / 100);
        return;
      }
      turn = (turn + 1) % note.keys.length;
      fill = Math.min(1, fill + note.power / 100);
      if (fill > 0.999) play.hit();
    },
    view: () => ({ fill, key: note.keys[turn] }),
  };
}

function keys(note, play) {
  let row = [];
  let at = 0;
  return {
    next(fresh) {
      if (!fresh && !note.restart) return;
      row = Array.from({ length: lengthOf(note, play) }, () => pick(note.keys, play.random));
      at = 0;
    },
    tick() {},
    press(key) {
      if (key !== row[at]) return play.miss();
      at += 1;
      if (at === row.length) play.hit();
      else play.step();
    },
    view: () => ({ row, at }),
  };
}

function memory(note, play) {
  let row = [];
  let at = 0;
  let shown = 0;
  let watching = true;
  let good = null;
  let glow = 0;
  const each = () => note.show / play.speed();
  return {
    next() {
      row = [];
      // Not the same pad three times in a row
      for (let i = lengthOf(note, play); i > 0; i -= 1) {
        const twice = row.length > 1 && row.at(-1) === row.at(-2) ? row.at(-1) : null;
        row.push(pick(note.keys.filter((key) => key !== twice), play.random));
      }
      at = 0;
      shown = 0;
      watching = true;
      good = null;
    },
    tick(ms) {
      if (watching) {
        shown += ms / each();
        if (shown >= row.length) watching = false;
      } else if (good) {
        glow -= ms;
        if (glow <= 0) good = null;
      }
    },
    press(key) {
      if (watching) return;
      good = key;
      glow = 180;
      if (key !== row[at]) return play.miss();
      at += 1;
      if (at === row.length) play.hit();
      else play.step();
    },
    view() {
      const now = Math.min(row.length - 1, Math.floor(shown));
      const lit = watching ? (shown % 1 > 0.12 && shown % 1 < 0.82 ? row[now] : null) : good;
      return { lit, watching, at: watching ? now + 1 : at, length: row.length };
    },
  };
}

function code(note, play) {
  let target = [];
  let at = 0;
  let digit = 0;
  let shown = 0;
  // Never right at once
  const roll = () => {
    digit = (target[at] + 3 + Math.floor(play.random() * 6)) % 10;
    shown = 0;
  };
  return {
    next(fresh) {
      if (!fresh) return;
      target = Array.from({ length: lengthOf(note, play) }, () => pick([0, 1, 2, 3, 4, 5, 6, 7, 8, 9], play.random));
      at = 0;
      roll();
    },
    tick(ms) {
      shown += (ms * play.speed()) / note.pass;
      if (shown < 1) return;
      digit = (digit + Math.floor(shown)) % 10;
      shown %= 1;
    },
    press() {
      if (digit !== target[at]) return play.miss();
      at += 1;
      if (at === target.length) return play.hit();
      play.step();
      roll();
    },
    view: () => ({ target, at, digit, shown }),
  };
}

export const GAMES = { bar, ring, hold, twobuttons, keys, memory, code, balance, pulse, stack, weld, align, pressure, route, wires, targets, pins, tension, dial, drill, terminal, breach, signal, print };
