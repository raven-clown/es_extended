import texts from "virtual:mock-locale";
import { bankOf } from "./mockbank.js";
import { shopsOf } from "./mockshops.js";
import { duesOf } from "./mockdues.js";
import { handOf } from "./mockhand.js";
import { feedOf } from "./mockfeed.js";
import { SERVICES, deskOf } from "./mockdesk.js";
import { coverOf, musicOf } from "./mockmusic.js";
import { gameOf, seeGame, shelfOf } from "./mockphotos.js";
import { talk } from "./mocktalk.js";
import { setTube } from "./tube.js";

// A phone in the browser, for working on the page. It is not part of the build
const paint = (from, to, sun) => {
  const c = document.createElement("canvas");
  Object.assign(c, { width: 900, height: 1200 });
  const g = c.getContext("2d");
  const sky = g.createLinearGradient(0, 0, 0, 1200);
  sky.addColorStop(0, from);
  sky.addColorStop(1, to);
  g.fillStyle = sky;
  g.fillRect(0, 0, 900, 1200);
  g.fillStyle = "rgba(255,244,214,.9)";
  g.beginPath();
  g.arc(sun * 900, 480, 80, 0, 7);
  g.fill();
  for (let i = 0; i < 5; i++) {
    g.fillStyle = `rgba(12,16,34,${0.22 + i * 0.14})`;
    g.beginPath();
    g.moveTo(0, 1200);
    for (let x = 0; x <= 900; x += 10) g.lineTo(x, 620 + i * 110 + Math.sin(x / (130 - i * 12) + i * 2 + sun * 9) * (60 - i * 6));
    g.lineTo(900, 1200);
    g.fill();
  }
  return c.toDataURL("image/webp", 0.85);
};

export function start(setMock, push) {
  const q = new URLSearchParams(location.search);
  const thai = /[\u0e00-\u0e7f]/.test(texts.app_contacts);
  const files = {};
  const pictures = [];
  const keep = (url) => {
    const name = Math.random().toString(36).slice(2, 14).padEnd(12, "0");
    files[name] = url;
    pictures.unshift([pictures.length + 1, name, 900, 1200, Math.floor(Date.now() / 1000) - pictures.length * 7000]);
    return name;
  };
  if (!q.has("empty")) [["#26355f", "#ffbf7d", 0.66], ["#0d2a2b", "#a9c7a6", 0.3], ["#34466b", "#f1b98a", 0.5], ["#111a3c", "#8a62b8", 0.75], ["#1d5f9e", "#bfe0f5", 0.2], ["#4a1d27", "#e79aa0", 0.55], ["#2c2f3a", "#b9bfca", 0.4]].forEach((p) => keep(paint(...p)));
  // The page asks for a file by its name, here the names lead to pictures made above
  const Real = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, "src");
  const swap = (v) => {
    const song = /mock:\/\/covers\/(\w{11})/.exec(v);
    if (song) return (files[song[1]] ||= coverOf(song[1]));
    const m = /mock:\/\/files\/(\w{12})/.exec(v);
    return m ? files[m[1]] : v;
  };
  Object.defineProperty(HTMLImageElement.prototype, "src", { ...Real, set(v) { Real.set.call(this, swap(v)); } });
  const attr = HTMLImageElement.prototype.setAttribute;
  HTMLImageElement.prototype.setAttribute = function (k, v) {
    attr.call(this, k, k === "src" ? swap(v) : v);
  };

  let contacts = q.has("empty") ? [] : (thai
    ? [["0812245518", "เมย์", "ร้านกาแฟหน้าหาด", pictures[3][1], 1], ["0867719902", "ธีรภัทร", "", false, 1, "ธีร์", "รับซ่อมรถ 24 ชม.", pictures[0][1]], ["0844410037", "กาย อู่เบนนี่", "", false, 0], ["0890063321", "ณัฐ", "", false, 0], ["0825570148", "พลอย", "", false, 1, "พลอยใส", "ว่างหลังสองทุ่ม", pictures[4][1]], ["0838874410", "ทนายวิทย์", "", false, 0]]
    : [["0812245518", "May", "Coffee shop at the beach", pictures[3][1], 1], ["0867719902", "Theo", "", false, 1, "T.", "Repairs around the clock", pictures[0][1]], ["0844410037", "Guy, garage", "", false, 0], ["0890063321", "Nat", "", false, 0], ["0825570148", "Ploy", "", false, 1, "Ploysai", "Free after eight", pictures[4][1]], ["0838874410", "Wit, lawyer", "", false, 0]]
  ).map((c) => [...c, false, false, false].slice(0, 8));
  let day = Math.floor(Date.now() / 1000);
  let notes = q.has("empty") ? [] : thai
    ? [[1, "ของที่ต้องซื้อ", "น้ำมันเครื่อง 2\nชุดซ่อม 5\nขนมปัง", 1, day], [2, "เบอร์ห้อง", "ตึกฝั่งทะเล ชั้น 4 ห้อง 412", 0, day - 90000], [3, "", "นัดเมย์สองทุ่มหน้าอู่ อย่าลืมเอากุญแจไปคืน", 0, day - 200000], [4, "เป้าเดือนนี้", "เก็บเงินดาวน์รถให้ครบ แล้วค่อยย้ายบ้าน", 0, day - 400000]]
    : [[1, "To buy", "2 motor oil\n5 repair kits\nBread", 1, day], [2, "The flat", "Seaside tower, floor 4, number 412", 0, day - 90000], [3, "", "May at eight in front of the garage. Bring the key back", 0, day - 200000], [4, "This month", "Save for the car first, then the house", 0, day - 400000]];
  let code = q.get("code");
  const addons = [
    { id: "taxi", label: thai ? "แท็กซี่" : "Taxi", about: thai ? "เรียกรถถึงที่ เห็นราคาก่อนขึ้น" : "A ride to where you are, with the price before you get in.", by: "raven_phone_example", category: "city", color: ["#ffc93c", "#c77d00"], icon: "M4 16v-4l2-5h12l2 5v4zM4 12h16M6.500 16v2M17.500 16v2M9.500 7V4.500h5V7" },
    { id: "races", label: thai ? "สนามแข่ง" : "Races", about: thai ? "ตารางแข่งและเวลาที่ดีที่สุดของเมือง" : "What runs tonight and the best times of the city.", by: "raven_phone_example", category: "fun", color: ["#ff6a5c", "#8e1838"], icon: "M6 21V4M6 5h12l-3 4 3 4H6" },
  ];
  const tone = (name, voice, notesText) => ({ name, voice, notes: notesText });
  const config = {
    apps: [["calls", 1, "people"], ["messages", 1, "people"], ["contacts", 1, "people"], ["photos", 1, "people"], ["camera", 1, "people"], ["feed", 0, "city"], ["music", 0, "fun"], ["clock", 1, "tools"], ["calendar", 0, "tools"], ["bank", 0, "money"], ["bills", 0, "money"], ["weather", 0, "tools"], ["notes", 0, "tools"], ["calculator", 0, "tools"], ["store", 1, "tools"], ["settings", 1, "tools"]].map(([id, k, category]) => ({ id, keep: !!k, preinstalled: !k, category })),
    categories: ["people", "city", "money", "work", "fun", "tools"], store: true, wallpapers: ["wine", "dawn", "forest", "violet", "sand", "graphite"],
    defaults: { size: Number(q.get("size")) || 100, side: q.get("side") || "right", volume: 60, brightness: 100 },
    finishes: [{ name: "wine", edge: "#54222d", light: "#d79aa4", dark: "#3b151e" }, { name: "steel", edge: "#86837c", light: "#f1efe9", dark: "#5d5a54" }, { name: "ink", edge: "#2b2f38", light: "#8f96a5", dark: "#14161b" }, { name: "tide", edge: "#24465f", light: "#93bdd6", dark: "#122635" }],
    tones: { rings: [tone("drift", "bell", "E5:180 G#5:180 B5:360 -:600"), tone("harbor", "soft", "C4+G4:420 E4+B4:840"), tone("signal", "pluck", "A5:90 -:60 E6:180 -:700"), tone("lantern", "bell", "D5:240 A5:240 D6:480 -:800")], pings: [tone("drop", "bell", "B5:70 E6:200"), tone("tap", "pluck", "G5:60 -:40 G5:90"), tone("glass", "bell", "E6+G#6:260"), tone("low", "soft", "A3+E4:260")], line: [tone("wait", "soft", "A4+C#5:1000 -:3000"), tone("busy", "soft", "A4+C#5:300 -:300 A4+C#5:300 -:300 A4+C#5:300")] },
    weather: { hours: 24, days: 7, every: 10, types: { EXTRASUNNY: { sky: "sun", low: 24, high: 36 }, CLOUDS: { sky: "cloud", low: 20, high: 29 }, RAIN: { sky: "rain", low: 17, high: 24 }, THUNDER: { sky: "storm", low: 16, high: 23 }, FOGGY: { sky: "fog", low: 14, high: 21 }, XMAS: { sky: "snow", low: -5, high: 2 } } },
    share: { wait: 45, minutes: 10 }, bills: { note: 60 }, shops: { name: 24 }, envelopes: { wish: 60, designs: ["wave", "sun", "leaf", "night"] }, feed: { length: 280, pictures: 4 }, stories: { length: 160, seconds: Number(q.get("seconds")) || 7, papers: 8, hours: 24 },
    music: { clips: [10, 15, 30], player: "https://www.youtube.com/embed/%s", cover: "mock://covers/%s", large: "mock://covers/%s", name: 30, volume: 0.7 },
    limits: { contacts: 200, contactName: 40, contactNote: 200, notes: 100, noteTitle: 80, noteBody: 2000, profileName: 30, profileAbout: 120, alarms: 20, timers: 5 },
    notices: { duration: 5000, keep: 30, peek: true, title: 60, text: 200 }, number: "08#-###-####", nameHours: 24, lockAfter: 60, model: "R18 Pro Max", key: "F1",
    camera: { fps: 40, front: true, timers: [0, 3, 10], shapes: ["1:1", "4:3", "3:4", "16:9", "9:16", "full"], shape: q.get("shape") || "4:3", grid: true, blur: true, flash: true, keys: { take: "ENTER", leave: "ESCAPE", higher: "UP", lower: "DOWN", shape: "G", blur: "F", timer: "V", flash: "H", left: "Q", right: "E", grid: "Z", look: "R", front: "C", pose: "Y" }, poses: ["peace", "coast", "chest", "point", "chin", "neck"], looks: [["vivid", 1.03, 1.12, 1.35, 0, 0], ["golden", 1.04, 1.02, 1.1, 0.45, 0.05], ["cold", 1, 1.08, 0.9, -0.4, 0], ["film", 1.05, 0.9, 0.82, 0.15, 0.35], ["night", 0.86, 1.25, 0.75, -0.25, 0], ["mono", 1.02, 1.12, 0, 0, 0], ["chalk", 1.1, 0.85, 0, 0.1, 0.3]].map(([name, light, contrast, colour, warm, fade]) => ({ name, light, contrast, colour, warm, fade })) },
    pictures: { albums: 20, albumName: 40, days: 7, enable: true, ways: { link: !q.has("noways"), paste: !q.has("noways"), file: !q.has("noways") }, hosts: ["imgur.com", "discordapp.com", "discordapp.net", "ibb.co", "unsplash.com"], side: 2048, size: 2048, linkSize: 8192, quality: 92, smallSide: 512, smallSize: 96, most: 60, api: "", files: "mock://files" },
    messages: { length: 500, page: 30, pins: 10, mute: [60, 480, 10080], unsend: 600, people: 30, groupName: 30, nick: 20, themes: [["sea", "#19b5b0", "#0a7f8c"], ["leaf", "#3fb56f", "#1c8450"], ["gold", "#d9992b", "#a86a0c"], ["sunset", "#f5814e", "#cf4a35"], ["rose", "#ea5f8f", "#bf2f66"], ["grape", "#9a74f2", "#6a3fd0"], ["night", "#66738c", "#3d485e"]].map(([name, ...colors]) => ({ name, colors })) },
    plans: { most: 200, room: 50, title: 60, note: 2000, remind: [-1, 0, 5, 15, 30, 60, 1440], keep: 180 },
    features: { camera: true, ...Object.fromEntries((q.get("off") || "").split(",").filter(Boolean).map((name) => [name, false])) },
    vibrate: { enable: !q.has("novibrate"), volume: 45, ring: "D3:700 -:300 D3:700 -:1100", ping: "D3:130 -:90 D3:190", shake: 2 },
    around: { enable: true, calls: true, alarms: false, notices: false }, alarm: { ring: 60, snooze: 5, quick: [1, 3, 5, 10, 30] },
    quiet: { minutes: 60, morning: 420, from: 1320, to: 420, again: 3 },
    motion: { enable: true, length: Number(q.get("length")) || 100, curve: [0.22, 1, 0.36, 1], times: { open: 320, close: 250, app: 280, page: 250, sheet: 250, banner: 250, island: 260, lock: 260, icons: 260, fade: 200, normal: 250, quick: 150, wave: 2600 } },
    calls: { enable: true, people: 6, hide: true, speaker: !q.has("nospeaker") },
    services: SERVICES, requests: { locate: true, back: !q.has("noback"), hidden: !q.has("nohidden") }, status: !q.has("nostatus"), work: { off: ["others"], locked: (q.get("locks") || "").split(",").filter(Boolean), quiet: 60 },
  };
  config.defaults.call = "harbor";
  const settings = {
    theme: q.get("theme") || "dark", clock: "real", hour24: true, text: 1, lock: q.get("lock") || "wine", home: q.get("home") || "wine", ring: "drift", ping: "drop", call: "harbor", hide: false, finish: q.get("finish") || "wine", silent: q.has("silent"), vibrate: "silent", around: true, still: q.has("still"),
    quiet: { on: false, until: 0, from: 0, to: 0, days: 127, calls: 1, again: true, apps: [] }, peek: true, widgets: true, pages: [["feed", "music", "clock", "calendar", "bank", "bills", "weather", "notes", "calculator", "store", "settings"]], dock: ["calls", "messages", "contacts", "photos"], apps: q.has("addons") ? ["taxi", "races"] : [], gone: [], away: [], mute: [], cover: q.has("cover"),
  };
  const me = { uid: 1, number: "0891127743", name: thai ? "เฟิร์น วรัญญา" : "Fern Waranya", about: "", picture: pictures[5]?.[1] };
  const desk = deskOf({ thai, pictures, push, q });
  const boot = () => ({ ...me, ...desk.boot, settings: structuredClone(settings), bank: !q.has("nobank"), sign: q.has("nobank") ? undefined : "$", format: "###-#-#####-#", wraps: true, dues: q.has("nobills") ? undefined : { pair: !q.has("oldbills"), group: !q.has("oldbills"), sign: "$" }, shops: !(q.get("off") || "").includes("shops"), code: code ? code.length : undefined });

  const page = (name, data) => ({
    home: { title: thai ? "แท็กซี่" : "Taxi", text: thai ? "เลือกปลายทาง คนขับที่ใกล้ที่สุดจะเห็นก่อน" : "Pick where to go. The nearest driver sees it first.", rows: [{ head: true, title: thai ? "ไปบ่อย" : "Often" }, { title: thai ? "โรงพยาบาลกลาง" : "Central hospital", text: "2.4 km", value: "$180", action: "ride", data: 1, confirm: thai ? "เรียกรถไปโรงพยาบาลกลาง ราคา $180" : "A ride to the central hospital for $180?" }, { title: thai ? "หาดเวสปุชชี" : "Vespucci beach", text: "4.1 km", value: "$260", action: "ride", data: 2 }, { head: true, title: thai ? "เดินทางแล้ว" : "Before" }, { title: thai ? "ประวัติการเดินทาง" : "Your rides", page: "past" }] },
    past: { title: thai ? "ประวัติ" : "Your rides", rows: [{ title: thai ? "สนามบิน" : "Airport", text: thai ? "เมื่อวาน" : "Yesterday", value: "$420", tone: 4 }] },
  })[name || "home"] || { rows: [], data };

  // A week that is a little different every day. ?noreal is a server without the real weather
  const real = !q.has("noreal");
  const first = Math.floor(Date.now() / 3600000) * 3600;
  const sky = [1, 1, 2, 3, 2, 4, 1, 1];
  const hoursOf = Array.from({ length: 168 }, (_, i) => ({ d: Math.floor((i + new Date().getHours()) / 24), h: (i + new Date().getHours()) % 24 }));
  const forecast = {
    at: first, now: { weather: "EXTRASUNNY", degrees: 19, feels: 17, humidity: 61, wind: 12 }, first, names: ["EXTRASUNNY", "CLOUDS", "RAIN", "XMAS"],
    sky: hoursOf.map(({ d, h }) => (d === 0 && h > 20 ? 2 : sky[d])),
    degrees: hoursOf.map(({ d, h }) => Math.round(14 + [2, 4, 1, -2, 0, -13, 1, 3][d] + 6 * Math.sin(((h - 9) / 24) * 2 * Math.PI))),
    rain: hoursOf.map(({ d, h }) => (sky[d] === 3 ? 55 + ((h * 7) % 40) : sky[d] === 2 ? (h * 3) % 30 : sky[d] === 4 ? 70 : 0)),
  };
  Object.assign(forecast.now, { degrees: forecast.degrees[0], feels: forecast.degrees[0] - 2 });
  const { chat, call, plan, badges } = talk({ thai, pictures, push, empty: q.has("empty"), people: { me: me.name, picture: me.picture || false } });
  call.back = (n) => call.ring(desk.caller(n));
  call.case = () => call.ring(desk.caller(2));
  const shops = shopsOf({ thai, push, q });
  const billing = duesOf({ thai, push, q, chat });
  const bank = bankOf({ thai, empty: q.has("empty"), push });
  const { bill, envelope, share } = handOf({ thai, pictures, push, chat, bank, alone: q.has("alone") });
  const feed = feedOf({ thai, pictures, push, me, empty: q.has("empty"), staff: q.has("staff"), locked: q.has("locked") });
  const music = musicOf({ thai, empty: q.has("empty"), key: !q.has("nokey") });
  // ?real plays songs of the site itself
  if (!q.has("real")) setTube(music.player);
  window.phoneMoney = bank.come;
  const shelf = shelfOf({ thai, pictures, empty: q.has("empty") });
  gameOf();
  const answers = {
    bank,
    bill,
    envelope,
    billing,
    feed,
    story: feed.story,
    music: music.answers,
    share,
    shop: shops.answers,
    chat,
    call,
    plan,
    desk: desk.answers,
    self: {
      forecast: () => (real ? forecast : {}),
      settings: () => true,
      profile: () => Math.floor(Date.now() / 1000),
      contacts: () => contacts,
      contact: (number, name, note, picture, flags, before) => {
        contacts = [...contacts.filter((c) => c[0] !== before), [number.replace(/\D/g, ""), name, note, picture, flags, false, false, false]];
        return [false, false, false];
      },
      dropContact: () => true,
      duty: () => (q.has("nobody") ? [] : [1, 2]),
      notes: () => notes,
      note: () => Math.floor(Date.now() / 1000),
      dropNote: () => true,
      unlock: (v) => [v === code, 0],
      passcode: (_, next) => ((code = next || null), true),
      wipe: () => ((code = null), boot()),
    },
    picture: {
      list: () => pictures,
      link: (url) => (/^https:\/\//.test(url) ? paint("#3b2a5c", "#ffb08a", 0.4) : [false, "link_https"]),
      ticket: () => q.has("nospace") ? [false, "picture_most"] : async (big) => {
        const url = URL.createObjectURL(big);
        const name = keep(url);
        const { width, height } = await createImageBitmap(big);
        Object.assign(pictures[0], { 0: Math.max(...pictures.map((p) => p[0])) + 1, 2: width, 3: height, 4: Math.floor(Date.now() / 1000) });
        return { id: pictures[0][0], name, width, height, created: pictures[0][4] };
      },
      ...shelf,
    },
    app: { page: (_, name, data) => page(name, data), action: () => ({ say: thai ? "คนขับกำลังมา" : "A driver is on the way" }) },
  };

  setMock(async (name, body) => {
    if (name === "ready") return { locale: texts, config, device: null };
    if (name === "close") return push({ action: "close" }), {};
    if (name === "loud") (window.phoneLoud ||= []).push(body);
    if (name === "aim") return shops.aim();
    if (name.startsWith("camera")) (window.phoneCamera ||= []).push([name, body]);
    if (name === "camera") return seeGame(body.on && !q.has("nocamera")), { on: body.on && !q.has("nocamera") };
    if (name === "cameraTake") return (window.phoneFill = body.fill || 1), { on: body.fill > 0 };
    if (name === "cameraBlur") return { on: body.on };
    if (name === "cameraFront") return (window.phoneFront = body.on), { on: body.on };
    if (name === "workRows") return desk.workRows();
    if (name === "canRing") return { yes: true };
    if (name === "spot") return { x: 214.3, y: -809.2 };
    if (name === "placeName") return { name: thai ? "ทะเลทรายแกรนด์เซโนรา" : "Grand Senora Desert" };
    if (name !== "ask") return {};
    (window.phoneAsked ||= []).push([body.event, body.what, ...body.args]);
    await new Promise((done) => setTimeout(done, q.has("slow") ? 1500 : 120));
    const got = answers[body.event][body.what](...body.args);
    return Array.isArray(got) && got[0] === false && typeof got[1] === "string" ? { why: got[1], extra: got[2] } : { value: got };
  });

  const minute = Number(q.get("minute") || 1121);
  setTimeout(() => {
    push({ action: "apps", apps: addons });
    push({ action: "character", badges, job: desk.job, clock: q.has("empty") ? null : JSON.stringify({ alarms: [{ id: 1, at: 420, days: 62, on: true, city: false, label: "" }, { id: 2, at: 1200, days: 0, on: true, city: true, label: thai ? "ร้านเปิด" : "Shop opens" }, { id: 3, at: 570, days: 65, on: false, city: false, label: "" }], timers: [], watch: null }) });
    push({ action: "city", minute, length: 2000, weather: q.get("weather") || "EXTRASUNNY", blackout: q.has("blackout"), degrees: real ? forecast.degrees[0] : undefined });
    push({ action: "boot", data: boot() });
    if (!q.has("away")) push({ action: "open", model: "R18 Pro Max" });
    window.phoneTest = push;
    document.documentElement.style.background = "linear-gradient(160deg, #2a3346, #10141d 60%, #1c1517)";
  }, 150);
}
