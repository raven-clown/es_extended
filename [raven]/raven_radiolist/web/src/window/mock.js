// Browser preview of the window: a server in the page that answers like the real one
import { fill } from "../dom.js";

const NAMES = ["Nora Vance", "Ryan Cole", "ปิ่นมณี ที่อยู่ไกลมากจนชื่อยาวเกินแถว", "Mali Johnson", "Devil Hunter", "Alexander Montgomery-Smithson", "ก้อง", "เล็ก ใจดี", "Lena Park", "Tom Reed"];
const FREQUENCIES = ["67.67", "999", "12.50", "455.05", "88.80", "300", "5.25", "71"];
const LABELS = { 999: "Police", 455.05: "โรงพยาบาลกลางแห่งเมืองลอสซานโตส" };
const FIXED = [[1, "Police", 12], [2, "Police 2", 0], [4, "Emergency", 5]];
const BASE = 1000000;

const wait = (ms) => new Promise((done) => setTimeout(done, ms));
const channelOf = (text) => BASE + Math.round(Number(text) * 100);
const textOf = (channel) => (channel < BASE ? String(channel) : (channel - BASE) % 100 ? ((channel - BASE) / 100).toFixed(2) : String((channel - BASE) / 100));
const folk = (count, from) => Array.from({ length: count }, (_, i) => ({ id: from + i, name: NAMES[(from + i) % NAMES.length], muted: i % 5 === 2, deaf: i % 7 === 5, picture: (from + i) % 4 === 0 ? 0 : ((from + i) % 12) + 1 }));

export function create(app, setup, params) {
  const texts = setup.texts;
  const civilian = params.has("civilian");
  const job = civilian ? null : texts.kind_open === "Open" ? "Police" : "ตำรวจ";
  const slow = params.has("slow") ? 1600 : 60;
  const many = params.get("rooms") === "none" ? 0 : Number(params.get("rooms")) || 8;
  const rooms = new Map();
  const me = { id: 1, name: "Nora Vance", muted: false, deaf: false, picture: 3 };
  let on = 0;
  let at = 0;
  let own = [];
  const off = new Set((params.get("without") || "").split(","));
  const features = Object.fromEntries(["window", "create", "password", "jobRooms", "settings", "search", "people", "talking", "fixed", "mute", "deafen", "avatars", "phonePicture", "ownPicture"].map((name) => [name, !off.has(name)]));

  for (let i = 0; i < many; i += 1) {
    const text = FREQUENCIES[i] ?? (100 + i * 7.31).toFixed(2);
    const label = LABELS[text];
    rooms.set(channelOf(text), { password: i % 3 === 2 && "abc", job: !!label, label, people: folk([3, 1, 0, 24, 6, 2, 1, 4][i % 8], 10 + i * 30) });
  }
  if (!civilian && !params.has("nofixed")) for (const [number, label, count] of FIXED) rooms.set(number, { label, people: folk(count, 700 + number * 20), fixed: true });

  const row = (channel) => {
    const room = rooms.get(channel);
    return { channel, text: textOf(channel), count: room.people.length, password: !!room.password, job: !!room.job, label: room.label };
  };
  const tell = (message) => setTimeout(() => app.handle(message), slow);
  const counts = (...channels) => tell({ action: "some", rooms: [], counts: channels.filter((c) => rooms.has(c)).map((c) => ({ channel: c, count: rooms.get(c).people.length })), gone: [] });

  function tune(channel) {
    const before = on;
    if (rooms.has(on)) {
      const room = rooms.get(on);
      room.people = room.people.filter((one) => one.id !== me.id);
      if (at === on) tell({ action: "person", channel: on, people: [], gone: [me.id] });
    }
    on = channel;
    if (on) {
      rooms.get(on).people.push({ ...me });
      if (at === on) tell({ action: "person", channel: on, people: [{ ...me }], gone: [] });
    }
    app.handle({ action: "tuned", channel: on, text: textOf(on), room: on >= BASE, label: on ? rooms.get(on).label : null });
    counts(before, on);
  }

  const no = (key, ...values) => ({ why: fill(texts[key], ...values), code: key });
  const asked = {
    look({ channel }) {
      at = channel;
      if (channel) tell({ action: "people", channel, people: rooms.get(channel).people.map((one) => ({ ...one })), talking: rooms.get(channel).people.filter((_, i) => i % 3 === 0).map((one) => one.id) });
      return {};
    },
    create({ frequency, password, lock }) {
      const channel = channelOf(frequency);
      if (rooms.has(channel)) return no("room_taken");
      if (own.length) return no("room_yours");
      rooms.set(channel, { password, job: lock, label: lock ? job : undefined, people: [] });
      own = [channel];
      tell({ action: "some", rooms: [row(channel)], counts: [], gone: [] });
      tell({ action: "own", channels: own });
      tune(channel);
      return {};
    },
    enter({ frequency, password }) {
      const room = rooms.get(channelOf(frequency));
      if (!room) return no("room_none");
      if (room.password && !own.includes(channelOf(frequency)) && password !== room.password) return password ? no("room_wrong") : no("room_password");
      tune(channelOf(frequency));
      return {};
    },
    change({ channel, frequency, password, lock }) {
      const room = rooms.get(channel);
      if (password !== undefined) room.password = password;
      if (lock !== undefined) Object.assign(room, { job: lock, label: lock ? job : undefined });
      const to = frequency ? channelOf(frequency) : channel;
      if (to !== channel) {
        if (rooms.has(to)) return no("room_taken");
        rooms.delete(channel);
        rooms.set(to, room);
        if (at === channel) {
          at = to;
          app.handle({ action: "moved", from: channel, to, text: textOf(to) });
        }
        if (on === channel) on = to;
        app.handle({ action: "tuned", channel: on, text: textOf(on), room: true, label: room.label });
      }
      own = [to];
      tell({ action: "some", rooms: [row(to)], counts: [], gone: to === channel ? [] : [channel] });
      tell({ action: "own", channels: own });
      return {};
    },
    delete({ channel }) {
      if (on === channel) tune(0);
      rooms.delete(channel);
      own = [];
      tell({ action: "some", rooms: [], counts: [], gone: [channel] });
      return {};
    },
    picture({ value }) {
      me.picture = value;
      return { value };
    },
    link: () => no("link_host"),
  };

  function open() {
    app.handle({ action: "window", id: me.id, job, channel: on, text: textOf(on), room: on >= BASE, label: rooms.get(on)?.label, muted: me.muted, deaf: me.deaf, clicks: true, phone: params.has("phone") });
    tell({ action: "me", name: me.name, picture: me.picture });
    const list = [...rooms.keys()].sort((a, b) => a - b);
    tell({ action: "rooms", rooms: list.filter((c) => c >= BASE).map(row), fixed: list.filter((c) => c < BASE).map(row) });
    tell({ action: "own", channels: own });
  }

  app.configure({ ...setup, window: { features, min: "1", max: "999.99", decimals: 2, password: { min: 1, max: 24 }, avatars: 12, side: 192, size: 32, api: "" } });
  if (!params.has("off") && many > 1) {
    on = channelOf(FREQUENCIES[1]);
    own = [on];
    rooms.get(on).people = [{ ...me }];
  }
  if (params.has("open")) document.fonts.ready.then(open);
  window.addEventListener("keydown", (event) => event.key === "F3" && !document.querySelector(".walkie.in") && open());

  return {
    async answer(name, data) {
      if (name === "close") return app.handle({ action: "close" });
      if (name === "leave") return tune(0);
      if (name === "join") return tune(data.channel);
      if (name === "quiet") {
        Object.assign(me, data);
        app.handle({ action: "quiet", muted: me.muted, deaf: me.deaf });
        const room = rooms.get(on);
        const one = room?.people.find((person) => person.id === me.id);
        if (one) Object.assign(one, me);
        if (at === on && one) tell({ action: "person", channel: on, people: [{ ...me }], gone: [] });
        return null;
      }
      if (name === "ask") {
        await wait(slow);
        return asked[data.action](data);
      }
      return null;
    },
  };
}
