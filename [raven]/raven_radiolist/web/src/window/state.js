// What the window knows. Every message of the client script goes through here, nothing touches the page

// Every room has a key of its own, so its row stays the same one when it gets another frequency
let last = 0;
const keyed = (room, before) => ({ label: undefined, ...room, key: before?.key ?? (last += 1) });

export const create = () => ({
  open: false,
  ready: false,
  rooms: [],
  fixed: [],
  own: [],
  // The room that is folded open: people is null until the server sent them
  at: 0,
  people: null,
  talking: [],
  here: { channel: 0, text: "0", room: false, label: null },
  me: { id: 0, name: "", picture: 0 },
  job: null,
  phone: false,
  muted: false,
  deaf: false,
  clicks: true,
  mode: "all",
});

const put = (list, items, key) => {
  for (const item of items) {
    const at = list.findIndex((one) => one[key] === item[key]);
    if (at < 0) list.push(item);
    else Object.assign(list[at], item);
  }
};

const fold = (state) => {
  state.at = 0;
  state.people = null;
  state.talking = [];
};

const here = (message) => ({ channel: message.channel || 0, text: message.text, room: message.room === true, label: message.label || null });

const list = (value) => (Array.isArray(value) ? value : []);

export function handle(state, message) {
  switch (message?.action) {
    case "window":
      fold(state);
      Object.assign(state, { open: true, here: here(message), job: message.job || null, phone: message.phone === true, muted: message.muted === true, deaf: message.deaf === true, clicks: message.clicks !== false });
      state.me.id = message.id;
      return;
    case "close":
      state.open = false;
      return;
    case "me":
      state.me.name = message.name;
      state.me.picture = message.picture;
      return;
    case "failed":
      state.ready = true;
      return;
    case "rooms": {
      // A room that is still there keeps its row
      const before = new Map(state.rooms.map((room) => [room.channel, room]));
      state.rooms = list(message.rooms).map((room) => keyed(room, before.get(room.channel)));
      state.fixed = list(message.fixed);
      state.ready = true;
      return;
    }
    case "some":
      state.rooms = state.rooms.filter((room) => !list(message.gone).includes(room.channel));
      put(state.rooms, list(message.rooms).map((room) => keyed(room, state.rooms.find((one) => one.channel === room.channel))), "channel");
      for (const { channel, count } of list(message.counts)) {
        const row = state.rooms.find((one) => one.channel === channel) || state.fixed.find((one) => one.channel === channel);
        if (row) row.count = count;
      }
      return;
    case "people":
      if (message.channel !== state.at) return;
      state.people = list(message.people);
      state.talking = list(message.talking);
      return;
    case "person":
      if (message.channel !== state.at || !state.people) return;
      state.people = state.people.filter((one) => !list(message.gone).includes(one.id));
      put(state.people, list(message.people), "id");
      return;
    case "talking":
      if (message.channel === state.at) state.talking = list(message.ids);
      return;
    case "own":
      state.own = list(message.channels);
      return;
    case "fold":
      if (message.channel === state.at) fold(state);
      return;
    case "moved": {
      const room = state.rooms.find((one) => one.channel === message.from);
      if (room) Object.assign(room, { channel: message.to, text: message.text });
      if (state.at === message.from) state.at = message.to;
      return;
    }
    case "tuned":
      state.here = here(message);
      return;
    case "job":
      state.job = message.job || null;
      return;
    case "quiet":
      state.muted = message.muted === true;
      state.deaf = message.deaf === true;
      return;
    case "mode":
      state.mode = message.mode;
  }
}

/** Folds a room open, or folds it again. Returns the channel the server has to be asked for */
/** Whether this key is the one that opened the window. A letter still belongs to the field somebody types in */
export function closes(event, own) {
  const same = Boolean(own) && event.key.toUpperCase() === String(own).toUpperCase();
  return same && !(event.key.length === 1 && event.target?.tagName === "INPUT");
}

export function toggle(state, channel) {
  const next = state.at === channel ? 0 : channel;
  fold(state);
  state.at = next;
  return next;
}

const plain = (text) => String(text ?? "").toLowerCase().replace(/,/g, ".").trim();

/** The rooms that fit the search, the own ones first and then by frequency */
export function sorted(rooms, own, search) {
  const wanted = plain(search);
  return rooms
    .filter((room) => !wanted || plain(room.text).includes(wanted) || plain(room.label).includes(wanted))
    .sort((a, b) => own.includes(b.channel) - own.includes(a.channel) || a.channel - b.channel);
}

export const people = (list, id) => [...list].sort((a, b) => (b.id === id) - (a.id === id) || a.name.localeCompare(b.name) || a.id - b.id);

// How many rows a room that folds open needs, also before the server said who is in it
export const rows = (state, count) => Math.max(1, state.people ? state.people.length : Math.min(count, 8));

const LEADING = /^[เแโใไ]/;

/** The first letter of a name for who has no picture. A Thai vowel that is written in front takes its letter along */
export function initial(name) {
  const letters = [...String(name ?? "").trim().replace(/^[^\p{L}\p{N}]+/u, "")];
  if (!letters.length) return "?";
  return (LEADING.test(letters[0]) ? letters.slice(0, 2).join("") : letters[0]).toUpperCase();
}
