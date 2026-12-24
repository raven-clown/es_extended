// Which messages are on screen, which wait, and when each one leaves. Knows nothing about the page, so it runs in plain Node

const same = (a, b) => a.kind === b.kind && a.title === b.title && a.text === b.text && a.icon === b.icon && !a.items && !b.items;
const stays = (note) => !note.duration;
// Of one card that counts up, only this many messages can still be removed on their own
const KEEP = 20;
// How long a message that closes stays on the page, its row has to be folded by then
export const EXIT_TIME = 390;

export function createStack(options) {
  const { changed = () => {}, gone = () => {}, exitTime = EXIT_TIME } = options;
  const clock = options.now || (() => performance.now());
  const later = options.setTimer || ((fn, ms) => setTimeout(fn, ms));
  const cancel = options.clearTimer || ((timer) => clearTimeout(timer));
  let rules = { max: 5, maxWaiting: 20, whenFull: "wait", group: true, items: { max: 6, merge: true } };

  const shown = [];
  const waiting = [];
  let paused = false;
  let nextKey = 1;

  const limitOf = (note) => Math.max(1, Number(note.item ? rules.items?.max : rules.max) || 1);
  const lane = (note) => `${note.position}|${note.item ? "item" : "text"}|${stays(note) ? "stays" : "timed"}`;
  const open = (note) => shown.filter((e) => e.open && lane(e.note) === lane(note));

  function run(entry) {
    cancel(entry.timer);
    entry.timer = null;
    if (stays(entry.note) || paused || !entry.open) return;
    entry.until = clock() + entry.left;
    entry.timer = later(() => close(entry), entry.left);
  }

  function restart(entry) {
    entry.left = entry.note.duration || 0;
    entry.run += 1;
    run(entry);
  }

  function place({ note, serials, ids, own, count }) {
    const entry = { key: nextKey++, note, serials, ids, own, count, open: true, run: 0, left: 0, until: 0, timer: null };
    shown.push(entry);
    restart(entry);
  }

  function fill() {
    for (let i = 0; i < waiting.length; ) {
      const next = waiting[i];
      if (open(next.note).length < limitOf(next.note)) {
        waiting.splice(i, 1);
        place(next);
      } else i += 1;
    }
  }

  function close(entry, silent) {
    if (!entry.open) return;
    entry.open = false;
    cancel(entry.timer);
    if (entry.serials.length) gone(entry.serials);
    entry.serials = [];
    later(() => {
      shown.splice(shown.indexOf(entry), 1);
      fill();
      changed();
    }, exitTime);
    if (!silent) changed();
  }

  function add(entry, note, serial) {
    entry.serials.push(serial);
    entry.ids.push(note.id);
    if (entry.serials.length > KEEP) {
      gone([entry.serials.shift()]);
      entry.ids.shift();
    }
    if (note.item) {
      const count = entry.note.item.count + note.item.count;
      entry.note = { ...note, item: { ...note.item, count } };
    } else {
      entry.count += 1;
      entry.note = note;
    }
  }

  const sameItem = (a, b) =>
    a.item && b.item && a.position === b.position && a.item.label === b.item.label && a.item.name === b.item.name && a.item.count > 0 === b.item.count > 0;

  function matches(note, own) {
    if (own) return () => false;
    if (note.item) return rules.items?.merge ? (e) => sameItem(e.note, note) : () => false;
    if (!rules.group) return () => false;
    return (e) => !e.own && !e.note.item && lane(e.note) === lane(note) && same(e.note, note);
  }

  // own is true for a message with an id of its own, those are never counted together
  function push(note, serial, own = false) {
    const byId = (e) => e.ids.includes(note.id);
    const showing = shown.find((e) => e.open && byId(e));
    if (showing) {
      gone(showing.serials);
      Object.assign(showing, { serials: [serial], ids: [note.id], note, own, count: 1 });
      restart(showing);
      return changed();
    }
    const queued = waiting.find(byId);
    if (queued) {
      gone(queued.serials);
      Object.assign(queued, { serials: [serial], ids: [note.id], note, own, count: 1 });
      return;
    }

    const twin = matches(note, own);
    const there = shown.find((e) => e.open && twin(e));
    if (there) {
      add(there, note, serial);
      restart(there);
      return changed();
    }

    const line = open(note);
    const replace = stays(note) || rules.whenFull === "replace";
    // Room that is already free belongs to the ones that wait
    const others = !replace && waiting.some((e) => lane(e.note) === lane(note));
    if (line.length >= limitOf(note) || others) {
      if (replace) {
        close(line[0], true);
      } else {
        const there = waiting.find((e) => twin(e));
        if (there) {
          return add(there, note, serial);
        }
        waiting.push({ note, serials: [serial], ids: [note.id], own, count: 1 });
        const mine = waiting.filter((e) => lane(e.note) === lane(note));
        if (mine.length > Math.max(0, Number(rules.maxWaiting) || 0)) {
          const dropped = waiting.splice(waiting.indexOf(mine[0]), 1)[0];
          gone(dropped.serials);
        }
        return;
      }
    }
    place({ note, serials: [serial], ids: [note.id], own, count: 1 });
    changed();
  }

  function remove(serial) {
    const queued = waiting.findIndex((e) => e.serials.includes(serial));
    if (queued >= 0) {
      const entry = waiting[queued];
      entry.serials = entry.serials.filter((s) => s !== serial);
      entry.count -= 1;
      if (!entry.serials.length) waiting.splice(queued, 1);
      return gone([serial]);
    }
    const entry = shown.find((e) => e.open && e.serials.includes(serial));
    if (!entry) return gone([serial]);
    if (entry.serials.length > 1 && !entry.note.item) {
      entry.serials = entry.serials.filter((s) => s !== serial);
      entry.count -= 1;
      gone([serial]);
      return changed();
    }
    close(entry);
  }

  function pause(value) {
    if (value === paused) return;
    paused = value;
    for (const entry of shown) {
      if (!entry.open || stays(entry.note)) continue;
      if (value) {
        entry.left = Math.max(0, entry.until - clock());
        cancel(entry.timer);
        entry.timer = null;
      } else run(entry);
    }
    changed();
  }

  return {
    configure: (next) => (rules = { ...rules, ...next }),
    push,
    remove,
    pause,
    waiting: () => waiting.length,
    view: () => shown.map(({ key, note, count, open, run }) => ({ key, note, count, open, run })),
  };
}
