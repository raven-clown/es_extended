import texts from "virtual:mock-locale";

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
    apps: [["contacts", 1, "people"], ["photos", 1, "people"], ["clock", 1, "tools"], ["weather", 0, "tools"], ["notes", 0, "tools"], ["calculator", 0, "tools"], ["store", 1, "tools"], ["settings", 1, "tools"]].map(([id, k, category]) => ({ id, keep: !!k, preinstalled: !k, category })),
    categories: ["people", "city", "money", "work", "fun", "tools"], store: true, wallpapers: ["wine", "dawn", "forest", "violet", "sand", "graphite"],
    defaults: { size: Number(q.get("size")) || 100, side: q.get("side") || "right", volume: 60, brightness: 100 },
    finishes: [{ name: "wine", edge: "#54222d", light: "#d79aa4", dark: "#3b151e" }, { name: "steel", edge: "#86837c", light: "#f1efe9", dark: "#5d5a54" }, { name: "ink", edge: "#2b2f38", light: "#8f96a5", dark: "#14161b" }, { name: "tide", edge: "#24465f", light: "#93bdd6", dark: "#122635" }],
    tones: { rings: [tone("drift", "bell", "E5:180 G#5:180 B5:360 -:600"), tone("harbor", "soft", "C4+G4:420 E4+B4:840"), tone("signal", "pluck", "A5:90 -:60 E6:180 -:700"), tone("lantern", "bell", "D5:240 A5:240 D6:480 -:800")], pings: [tone("drop", "bell", "B5:70 E6:200"), tone("tap", "pluck", "G5:60 -:40 G5:90"), tone("glass", "bell", "E6+G#6:260"), tone("low", "soft", "A3+E4:260")] },
    weather: { types: { EXTRASUNNY: { sky: "sun", low: 24, high: 36 }, CLOUDS: { sky: "cloud", low: 20, high: 29 }, RAIN: { sky: "rain", low: 17, high: 24 }, THUNDER: { sky: "storm", low: 16, high: 23 }, FOGGY: { sky: "fog", low: 14, high: 21 }, XMAS: { sky: "snow", low: -5, high: 2 } } },
    limits: { contacts: 200, contactName: 40, contactNote: 200, notes: 100, noteTitle: 80, noteBody: 2000, profileName: 30, profileAbout: 120, alarms: 20, timers: 5 },
    notices: { duration: 5000, keep: 30, peek: true, title: 60, text: 200 }, number: "08#-###-####", nameHours: 24, lockAfter: 60, model: "R18 Pro Max", key: "F1",
    pictures: { enable: true, ways: { link: true, paste: true, file: true }, hosts: ["imgur.com", "discordapp.com", "discordapp.net", "ibb.co", "unsplash.com"], side: 2048, size: 2048, quality: 92, smallSide: 512, smallSize: 96, most: 60, api: "", files: "mock://files" },
  };
  const settings = {
    theme: q.get("theme") || "dark", clock: "real", hour24: true, text: 1, lock: q.get("lock") || "wine", home: q.get("home") || "wine", ring: "drift", ping: "drop", finish: q.get("finish") || "wine", silent: false,
    quiet: { on: false, from: 0, to: 0 }, peek: true, widgets: true, pages: [["weather", "notes", "calculator", "store"]], dock: ["contacts", "photos", "clock", "settings"], apps: q.has("addons") ? ["taxi", "races"] : [], gone: [], away: [], mute: [],
  };
  const me = { number: "0891127743", name: thai ? "เฟิร์น วรัญญา" : "Fern Waranya", about: "", picture: pictures[5]?.[1] };
  const boot = () => ({ ...me, settings: structuredClone(settings), code: code ? code.length : undefined });

  const page = (name, data) => ({
    home: { title: thai ? "แท็กซี่" : "Taxi", text: thai ? "เลือกปลายทาง คนขับที่ใกล้ที่สุดจะเห็นก่อน" : "Pick where to go. The nearest driver sees it first.", rows: [{ head: true, title: thai ? "ไปบ่อย" : "Often" }, { title: thai ? "โรงพยาบาลกลาง" : "Central hospital", text: "2.4 km", value: "$180", action: "ride", data: 1, confirm: thai ? "เรียกรถไปโรงพยาบาลกลาง ราคา $180" : "A ride to the central hospital for $180?" }, { title: thai ? "หาดเวสปุชชี" : "Vespucci beach", text: "4.1 km", value: "$260", action: "ride", data: 2 }, { head: true, title: thai ? "เดินทางแล้ว" : "Before" }, { title: thai ? "ประวัติการเดินทาง" : "Your rides", page: "past" }] },
    past: { title: thai ? "ประวัติ" : "Your rides", rows: [{ title: thai ? "สนามบิน" : "Airport", text: thai ? "เมื่อวาน" : "Yesterday", value: "$420", tone: 4 }] },
  })[name || "home"] || { rows: [], data };

  const answers = {
    self: {
      settings: () => true,
      profile: () => Math.floor(Date.now() / 1000),
      contacts: () => contacts,
      contact: (number, name, note, picture, flags, before) => {
        contacts = [...contacts.filter((c) => c[0] !== before), [number.replace(/\D/g, ""), name, note, picture, flags, false, false, false]];
        return [false, false, false];
      },
      dropContact: () => true,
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
      ticket: () => async (big) => {
        const url = URL.createObjectURL(big);
        const name = keep(url);
        const [id, , width, height, created] = pictures[0];
        return { id, name, width, height, created };
      },
      drop: () => true,
    },
    app: { page: (_, name, data) => page(name, data), action: () => ({ say: thai ? "คนขับกำลังมา" : "A driver is on the way" }) },
  };

  setMock(async (name, body) => {
    if (name === "ready") return { locale: texts, config, device: null };
    if (name === "close") return push({ action: "close" }), {};
    if (name === "canRing") return { yes: true };
    if (name !== "ask") return {};
    await new Promise((done) => setTimeout(done, q.has("slow") ? 1500 : 120));
    const got = answers[body.event][body.what](...body.args);
    return Array.isArray(got) && got[0] === false && typeof got[1] === "string" ? { why: got[1] } : { value: got };
  });

  const minute = Number(q.get("minute") || 1121);
  setTimeout(() => {
    push({ action: "apps", apps: addons });
    push({ action: "character", clock: q.has("empty") ? null : JSON.stringify({ alarms: [{ id: 1, at: 420, days: 62, on: true, city: false, label: "" }, { id: 2, at: 1200, days: 0, on: true, city: true, label: thai ? "ร้านเปิด" : "Shop opens" }, { id: 3, at: 570, days: 65, on: false, city: false, label: "" }], timers: [], watch: null }) });
    push({ action: "city", minute, length: 2000, weather: q.get("weather") || "EXTRASUNNY", blackout: q.has("blackout") });
    push({ action: "boot", data: boot() });
    if (!q.has("away")) push({ action: "open", model: "R18 Pro Max" });
    window.phoneTest = push;
    document.documentElement.style.background = "linear-gradient(160deg, #2a3346, #10141d 60%, #1c1517)";
  }, 150);
}
