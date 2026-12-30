import { SERVICES } from "./mockdesk.js";

// The other people of the phone in the browser. It is not part of the build
const START = 1767225600000;

export function talk({ thai, pictures, push, empty, people }) {
  let turn = 0;
  const id = (minutes) => (Math.floor(Date.now() - minutes * 60000) - START) * 256 + (turn = (turn + 1) % 256);
  const pick = (th, en) => (thai ? th : en);
  const at = (i) => `${pictures[i][1]} 900 1200`;
  const who = {
    2: ["0867719902", pick("ธีร์", "T."), pictures[0]?.[1]], 3: ["0812245518", pick("เมย์", "May"), pictures[3]?.[1]], 4: ["0825570148", pick("พลอยใส", "Ploysai"), pictures[4]?.[1]],
    5: ["0844410037", pick("กาย", "Guy"), false], 6: ["0851190774", pick("ตั้ม เต็นท์รถ", "Tum, used cars"), pictures[1]?.[1]], 7: ["0890063321", pick("ณัฐ", "Nat"), false],
  };
  const pair = (uid) => [[1, "0891127743", people.me, people.picture, 0], [uid, ...who[uid], 0]];
  const rooms = empty ? [] : [
    { id: 11, kind: 2, name: pick("แก๊งท้ายซอย", "End of the road"), picture: pictures[2][1], flags: 2, unread: 0, members: [[1, "0891127743", people.me, people.picture, 1], ...[2, 3, 4, 5].map((uid) => [uid, ...who[uid], uid === 2 ? 1 : 0])], nicks: { 5: pick("พี่ใหญ่", "Big G") }, messages: [
      [id(1500), 2, 5, "made"], [id(1498), 2, 1, pick("คืนนี้ออกกี่โมง", "When do we leave tonight?")], [id(1490), 3, 1, pick("ปิดร้านสามทุ่ม แล้วตามไป", "I close at nine, then I follow")], [id(1489), 3, 1, pick("ใครมีรถว่างบ้าง", "Who has a car?")],
      [id(64), 1, 5, `name ${pick("แก๊งท้ายซอย", "End of the road")}`], [id(41), 4, 2, `${at(4)} ${pick("ท่าเรือตอนนี้ สวยมาก", "The harbour right now")}`], [id(38), 5, 1, pick("เอารถพี่ไปก็ได้ เติมน้ำมันแล้ว", "Take mine, the tank is full")], [id(35), 1, 1, pick("งั้นเจอกันหน้าอู่สองทุ่มครึ่ง เดี๋ยวแวะรับเมย์ก่อน", "Then half past eight at the garage. I pick up May first"), 0], [id(31), 3, 1, pick("โอเค ขอบใจนะ", "Great, thank you")],
    ] },
    { id: 12, kind: 1, uid: 2, flags: 0, unread: 2, messages: [
      [id(190), 1, 1, pick("รถเสียอยู่แถวทะเลทราย มาได้ไหม", "My car broke down in the desert, can you come?")], [id(189), 1, 3, "1702.4 3583.1"], [id(186), 2, 1, pick("ได้ รอสิบนาที", "Sure, ten minutes")], [id(120), 1, 2, at(1)], [id(119), 1, 1, pick("ยางเส้นหลังเป็นแบบนี้", "This is the rear tyre")],
      [id(12), 2, 1, pick("เปลี่ยนให้แล้วนะ", "It is changed")], [id(11), 2, 1, pick("พรุ่งนี้แวะมาเช็กเบรกอีกที ผ้าเบรกเริ่มบางแล้ว", "Come by tomorrow for the brakes, the pads are getting thin")],
    ] },
    { id: 13, kind: 1, uid: 3, flags: 0, unread: 0, messages: [[id(420), 3, 1, pick("กุญแจอยู่ใต้กระถางนะ", "The key is under the pot")], [id(418), 1, 1, pick("เจอแล้ว", "Found it")]] },
    { id: 14, kind: 1, uid: 6, flags: 1, unread: 4, messages: [[id(2900), 6, 1, pick("สนใจรถคันไหนทักได้เลยครับ", "Tell me which car you like")], [id(2890), 6, 2, at(6)]] },
    { id: 15, kind: 3, name: pick("เทศบาลเมือง", "City hall"), picture: false, flags: 0, unread: 0, messages: [[id(4300), 0, 1, pick("บ้านเลขที่ 412 จ่ายค่าน้ำแล้ว ขอบคุณที่ชำระตรงเวลา", "Number 412 paid for water. Thank you for being on time")]] },
    { id: 16, kind: 1, uid: 5, flags: 0, unread: 0, messages: [[id(8700), 5, 4, `0838874410 ${pick("ทนายวิทย์", "Wit, lawyer")}`]] },
  ];
  // Appointments: today, tomorrow and some that come again
  const day = (days, hour, min = 0) => Math.floor(new Date().setHours(24 * days + hour, min, 0, 0) / 1000);
  const zone = -new Date().getTimezoneOffset();
  let plans = empty ? [] : [
    [1, 2, 11, pick("แข่งรถที่ท่าเรือ", "Race at the harbour"), pick("เติมน้ำมันให้เต็ม\nเอาชุดซ่อมมาคันละ 2", "Fill the tank\nTwo repair kits for each car"), day(2, 20, 30), 30, 0, zone],
    [2, 1, false, pick("ตรวจเครื่องรถ", "Car check"), "", day(0, 23, 15), 15, 0, zone],
    [3, 1, false, pick("จ่ายค่าเช่าบ้าน", "Pay the rent"), pick("ตึกฝั่งทะเล ห้อง 412", "Seaside tower, 412"), day(5, 9), 1440, 3, zone],
    [4, 1, false, pick("กินข้าวกับเมย์", "Dinner with May"), "", day(0, 19), 60, 0, zone],
    [5, 1, 11, pick("ประชุมแก๊ง", "Crew meeting"), "", day(-6, 21), 15, 2, zone],
  ];
  if (!empty) {
    rooms[0].messages.push([id(28), 2, 6, `1 ${plans[0][5]} ${plans[0][3]}`]);
    rooms[0].pins = [rooms[0].messages[1][0], rooms[0].messages[7][0], rooms[0].messages.at(-1)[0]];
  }
  const plan = {
    list: () => plans,
    save: (n, room, title, note, at, remind, again, of) => {
      const row = [n || 100 + plans.length, 1, room, title, note, at, remind, again, of];
      plans = [...plans.filter((p) => p[0] !== n), row];
      if (room && !n) {
        find(room).messages.push([id(0), 1, 6, `${row[0]} ${at} ${title}`]);
        setTimeout(() => push({ action: "live", what: "room", args: [room] }), 30);
      }
      return row;
    },
    drop: (n) => ((plans = plans.filter((p) => p[0] !== n)), true),
  };
  const reactions = {};
  if (!empty) {
    rooms[0].messages[7][4] = rooms[0].messages[1][0];
    reactions[rooms[0].messages[5][0]] = [[2, 1], [3, 1], [5, 4]];
    reactions[rooms[0].messages[6][0]] = [[1, 2]];
  }
  // Chats with a service: somebody takes it after a while and answers. ?nobody has nobody on duty, ?names shows who writes
  const asks = new URLSearchParams(location.search);
  const atDesk = (number) => SERVICES.findIndex((s) => s.number === number) + 1;
  const medic = pick("หมอปอ", "Doctor Paul");
  const answered = (r) => {
    r.state = 1;
    if (asks.has("nobody")) return setTimeout(() => incoming(r.id, 0, 5, "desknobody"), 200);
    setTimeout(() => ((r.state = 2), incoming(r.id, 0, 5, asks.has("names") ? `desktaken ${medic}` : "desktaken")), 1800);
    setTimeout(() => incoming(r.id, 0, 1, pick("รับเรื่องแล้วครับ กำลังไป อยู่ตรงนั้นก่อนนะ", "We have it and are on our way. Stay where you are")), 3200);
  };
  const find = (n) => rooms.find((r) => r.id === n);
  const members = (r) => (r.kind >= 3 ? [[1, "0891127743", people.me, people.picture, 0]] : r.members || pair(r.uid)).map((m) => [...m.slice(0, 5), r.messages.at(-1)?.[0] - 1 || 0, r.messages.at(-1)?.[0] || 0, r.nicks?.[m[0]] || false]);
  const unread = () => rooms.reduce((n, r) => n + (r.flags & 1 ? 0 : r.unread), 0);
  const head = (r) => [r.kind, r.kind === 1 ? who[r.uid][1] : r.name, r.kind === 1 ? who[r.uid][2] : r.picture, r.kind === 1 ? who[r.uid][0] : false];
  const incoming = (room, sender, kind, body, ref) => {
    const r = find(room);
    const m = [id(0), sender, kind, body, ref];
    r.messages.push(m);
    if (kind !== 5) r.unread += 1;
    const h = r.kind === 4 ? [4, r.name, false, false, asks.has("names") && kind !== 5 ? medic : false] : r.kind === 1 ? [1, false, false, who[sender][0], who[sender][1], who[sender][2], r.nicks?.[sender] || false] : [2, r.name, r.picture, who[sender][0], who[sender][1], who[sender][2], r.nicks?.[sender] || false];
    push({ action: "live", what: "message", args: [room, m, h, unread(), r.flags], has: true });
  };

  const chat = {
    rooms: () => rooms.map((r) => {
      const last = r.messages.at(-1);
      const [kind, name, picture, number] = head(r);
      return [r.id, kind, name, picture, last?.[0] || 0, last?.[1] || 0, last ? last[2] : false, last?.[3] || "", r.unread, r.flags, r.members?.[0][4] || 0, r.uid || false, number, r.nicks?.[r.uid] || false, r.quiet || 0];
    }),
    room: (n) => {
      const r = find(n);
      return { messages: r.messages.slice().reverse(), refs: [], pins: (r.pins || []).map((p) => [...r.messages.find((m) => m[0] === p).slice(0, 4), false]), reactions: r.messages.flatMap((m) => (reactions[m[0]] || []).map(([uid, kind]) => [m[0], uid, kind])), people: [], more: false, room: { id: n, kind: r.kind, name: r.name || false, picture: r.picture || false, theme: r.theme || false, flags: r.flags, quiet: r.quiet || 0, unread: r.unread, members: members(r), blocks: false, last: 0, desk: r.kind === 4 ? [r.place, r.state || false, r.state === 2 && asks.has("names") ? medic : false, true] : undefined } };
    },
    find: (number) => {
      const place = atDesk(number);
      if (place) return [rooms.find((r) => r.kind === 4 && r.place === place)?.id || false, 0, number, SERVICES[place - 1].name, false, place];
      const uid = Object.keys(who).find((k) => who[k][0] === number);
      return uid ? [rooms.find((r) => r.uid === Number(uid))?.id || false, Number(uid), ...who[uid]] : [false, "number_none"];
    },
    send: (to, kind, body, ref) => {
      let r = find(to);
      if (!r && atDesk(to)) rooms.push((r = { id: 20 + rooms.length, kind: 4, place: atDesk(to), name: SERVICES[atDesk(to) - 1].name, flags: 0, unread: 0, messages: [] }));
      if (!r) rooms.push((r = { id: 20 + rooms.length, kind: 1, uid: Number(Object.keys(who).find((k) => who[k][0] === to)), flags: 0, unread: 0, messages: [] }));
      const clean = kind === 2 ? `${body.slice(0, 12)} 900 1200 ${body.slice(12)}` : body;
      const m = [id(0), 1, kind, clean, ref];
      r.messages.push(m);
      if (r.kind === 4 && !r.state) answered(r);
      if (r.kind === 1) {
        setTimeout(() => push({ action: "live", what: "read", args: [r.id, r.uid, m[0]] }), 900);
        setTimeout(() => push({ action: "live", what: "typing", args: [r.id, r.uid] }), 1300);
        setTimeout(() => incoming(r.id, r.uid, 1, pick("โอเค เดี๋ยวไป", "All right, on my way")), 3800);
      }
      return [r.id, m[0], clean, true];
    },
    read: (n) => ((find(n).unread = 0), unread()),
    typing: () => true,
    react: (_, m, kind) => ((reactions[m] = [...(reactions[m] || []).filter((v) => v[0] !== 1), ...(kind ? [[1, kind]] : [])]), true),
    unsend: () => true,
    hide: () => true,
    clear: () => unread(),
    flags: (n, flags, minutes) => (Object.assign(find(n), { flags, quiet: minutes ? Math.floor(Date.now() / 1000) + minutes * 60 : 0 }), unread()),
    pin: (n, message, on) => {
      const r = find(n);
      r.pins = [...(r.pins || []).filter((p) => p !== message), ...(on ? [message] : [])];
      if (on) r.messages.push([id(0), 1, 5, "pin"]);
      setTimeout(() => push({ action: "live", what: "room", args: [n] }), 30);
      return true;
    },
    search: (n, text) => find(n).messages.filter((m) => m[2] === 1 && m[3].includes(text)).reverse(),
    group: (name, picture, numbers) => {
      const n = 20 + rooms.length;
      rooms.push({ id: n, kind: 2, name, picture, flags: 0, unread: 0, members: [[1, "0891127743", people.me, people.picture, 1], ...Object.keys(who).filter((k) => numbers.includes(who[k][0])).map((k) => [Number(k), ...who[k], 0])], messages: [[id(0), 1, 5, "made"]] });
      return n;
    },
    nick: (n, uid, nick) => {
      const r = find(n);
      r.nicks = { ...r.nicks, [uid]: nick };
      r.messages.push([id(0), 1, 5, `nick ${uid === 1 ? people.me : who[uid][1]}\t${nick}`]);
      setTimeout(() => push({ action: "live", what: "room", args: [n] }), 30);
      return true;
    },
    theme: (n, theme) => {
      const r = find(n);
      r.theme = theme;
      r.messages.push([id(0), 1, 5, `theme ${theme}`]);
      setTimeout(() => push({ action: "live", what: "room", args: [n] }), 30);
      return true;
    },
    look: () => true, add: () => true, kick: () => true, admin: () => true, leave: () => unread(), block: () => true, report: () => true,
    blocked: () => [[7, ...who[7]]],
  };

  let now = [];
  const tell = (why) => push({ action: "calls", calls: now.map((c) => [c.id, c.state, Date.now() - c.at, c.people, c.muted, c.service || false, !!c.speaker, c.work]), why, has: true });
  const leg = (uid, state = 3, muted = false) => [uid, ...who[uid], state, muted];
  const call = {
    dial: (number) => {
      const uid = Number(Object.keys(who).find((k) => who[k][0] === number));
      const service = { 191: "police", 1669: "ambulance", 1137: "mechanic" }[number];
      if (!uid && !service) return [false, "number_none"];
      for (const c of now) c.state = 4;
      const c = { id: ++turn, state: 1, at: Date.now(), people: uid ? [leg(uid, 2)] : [], muted: false, service };
      now.push(c);
      setTimeout(tell, 30);
      setTimeout(() => {
        if (!now.includes(c) || !uid) return;
        Object.assign(c, { state: 3, at: Date.now(), people: [leg(uid)] });
        tell();
      }, 2500);
      return c.id;
    },
    ring: (person) => {
      for (const c of now) c.state = 4;
      const c = { id: ++turn, state: 1, at: Date.now(), people: [person], muted: false };
      now.push(c);
      setTimeout(tell, 30);
      setTimeout(() => {
        if (!now.includes(c)) return;
        Object.assign(c, { state: 3, at: Date.now(), people: [person.with(4, 3)] });
        tell();
      }, 2500);
      return c.id;
    },
    answer: (n) => {
      for (const c of now) Object.assign(c, c.id === n ? { state: 3, at: Date.now() } : { state: 4 });
      tell();
      return true;
    },
    hang: (n) => ((now = now.filter((c) => c.id !== n)), tell("call_ended"), true),
    hold: (n, on) => {
      for (const c of now) c.state = (c.id === n) === on ? 4 : 3;
      tell();
      return true;
    },
    mute: (n, on) => ((now.find((c) => c.id === n).muted = on), tell(), true),
    speaker: (n, on) => ((now.find((c) => c.id === n).speaker = on), tell(), true),
    merge: () => ((now = [{ ...now[0], state: 3, people: now.flatMap((c) => c.people) }]), tell(), true),
    now: () => true,
    list: () => (empty ? [] : [[id(22), who[3][0], 2, 184, who[3][1], who[3][2]], [id(75), who[2][0], 4, 0, who[2][1], who[2][2]], [id(77), who[2][0], 4, 0, who[2][1], who[2][2]], [id(240), "191", 1, 63, false, false], [id(410), false, 3, 0, false, false], [id(1600), who[6][0], 1, 0, who[6][1], who[6][2]], [id(1800), who[4][0], 1, 1312, who[4][1], who[4][2]], [id(3300), who[5][0], 2, 47, who[5][1], false]]),
    forget: () => true,
  };
  // uid is a number of who, nothing for a hidden one, or the number of a service that calls back
  window.phoneRing = (uid, service, work) => {
    now.push({ id: ++turn, state: 2, at: Date.now(), people: [typeof uid === "string" ? [-1, uid, false, false, 1, false] : uid ? leg(uid, 1) : [-1, false, false, false, 1, false]], muted: false, service, work });
    tell();
  };
  chat.write = (n, sender, kind, body, minutes = 0) => {
    const m = [id(minutes), sender, kind, body, false];
    const r = find(n);
    r.messages.push(m);
    r.messages.sort((x, y) => x[0] - y[0]);
    return m;
  };
  window.phoneSay = incoming;
  return { chat, call, plan, badges: empty ? {} : { messages: 2, calls: 2 } };
}
