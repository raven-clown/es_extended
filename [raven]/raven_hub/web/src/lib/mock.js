import source from "@locale?raw";
import { letters } from "./rules.js";

// Only for `npm run dev`. many, empty, long, alone (no other script runs), side, scale, at=<page>, off=<part,part>, fail, slow=<ms>, img=<folder with pictures>

function readLua(text) {
  let i = text.indexOf("{");
  const skip = () => {
    for (;;) {
      const rest = /^(\s+|--[^\n]*)/.exec(text.slice(i, i + 400));
      if (!rest) return;
      i += rest[0].length;
    }
  };
  const string = () => {
    let out = "";
    for (i += 1; text[i] !== '"'; i += 1) {
      if (text[i] === "\\") i += 1;
      out += text[i];
    }
    i += 1;
    return out;
  };
  const table = () => {
    const list = [];
    const map = {};
    i += 1;
    for (;;) {
      skip();
      if (text[i] === "}") break;
      const key = /^(\w+)\s*=/.exec(text.slice(i, i + 60));
      if (key) i += key[0].length;
      skip();
      const value = text[i] === "{" ? table() : string();
      if (key) map[key[1]] = value;
      else list.push(value);
      skip();
      if (text[i] === ",") i += 1;
    }
    i += 1;
    return list.length ? list : map;
  };
  return table();
}

const locale = readLua(source);
const thai = /[ก-๛]/.test(JSON.stringify(locale));
const pick = (en, th) => (thai ? th : en);
const LONG = pick("The very long name of something nobody could make any shorter", "ชื่อที่ยาวมากของสิ่งที่ไม่มีใครย่อให้สั้นกว่านี้ได้อีกแล้วจริง ๆ");

const B = (id, icon, label, text) => ({ id, icon, label, text });
const PAGES = [
  { name: "gangs", label: "Gangs", buttons: [B("gang", "users", "Your gang", pick("Members, ranks and the vault", "สมาชิก ยศ และตู้เซฟของแก๊ง")), B("battle", "swords", "Battles", pick("Rooms to join and to create", "ห้องต่อสู้ที่เข้าร่วมหรือสร้างเองได้")), B("ranking", "trophy", "Ranking", pick("The best gangs and players", "แก๊งและผู้เล่นที่เก่งที่สุด"))] },
  { name: "shops", label: "Shops", buttons: [B("gameshop", "bag", "City shop", pick("Packages for your points", "แพ็กเกจที่แลกด้วยพอยต์")), B("prices", "coin", "Prices", pick("What things are worth today", "ราคาของวันนี้")), B("bills", "bill", "Bills", pick("What you still have to pay", "บิลที่ยังไม่ได้จ่าย"))] },
  { name: "work", label: "Work", buttons: [B("jobs", "briefcase", "Job board", pick("Jobs for everybody", "งานที่ทุกคนทำได้")), B("agency", "id", "Your service", pick("Duty, people and vehicles", "เข้าเวร คน และรถของหน่วย")), B("police", "shield", "Police board", pick("People, warrants and calls", "ประวัติ หมายจับ และการแจ้งเหตุ")), B("medics", "cross", "Dispatch", pick("Who needs help", "ใครต้องการความช่วยเหลือ"))] },
  { name: "you", label: "You", buttons: [B("rewards", "gift", "Rewards", pick("The calendar and your days in a row", "ปฏิทินรางวัลและวันต่อเนื่อง")), B("phone", "phone", "Phone", pick("Messages, calls and the bank", "ข้อความ โทร และธนาคาร"))] },
];

export function start(receive, mock, asked) {
  const has = (name) => asked.has(name);
  const off = new Set((asked.get("off") ?? "").split(","));
  const alone = has("alone");
  const now = new Date();
  const minutes = now.getHours() * 60 + now.getMinutes();
  const round = (add) => (minutes + add + 1440) % 1440;
  const sorted = (...list) => list.map(round).sort((a, b) => a - b);

  let pages = PAGES.map((page) => ({ ...page, buttons: [...page.buttons] }));
  if (has("long")) Object.assign(pages[0].buttons[0], { label: LONG, text: LONG });
  if (has("many")) {
    pages[0].buttons = Array.from({ length: 11 }, (_, i) => ({ ...pages[i % 4].buttons[i % 2], id: `b${i}` }));
    pages = [...pages, ...["Racing", "Islands", "Training"].map((label) => ({ name: label, label, buttons: PAGES[1].buttons }))];
  }

  const image = (name) => (has("img") ? `${asked.get("img")}/${name}.webp` : undefined);
  const rail = [["home", "home"], ["news", "bell"], ["travel", "send"], ["report", "alert"], ["settings", "gear"]].filter(([name]) => !off.has(name) && !(alone && ["travel", "report", "settings"].includes(name)));
  const parts = () => ({
    me: { name: has("long") ? LONG : "Mint Suwan", job: "police", grade: 2, label: "Police", rank: has("long") ? "Deputy commissioner" : "Officer" },
    rail: rail.map(([name, icon]) => ({ id: name, page: name === "travel" ? undefined : name, label: locale.ui[name], icon })),
    categories: alone || off.has("categories") ? [] : pages,
    settings: alone ? [] : [{ id: "set:hud", icon: "car", label: "Speedometer", text: pick("Where the numbers of your vehicle stand", "ตำแหน่งของมาตรวัดบนรถ"), choices: ["Corner", "Middle"], value: 1 }, B("set:phone", "phone", "Phone", pick("Sounds, picture and size of your phone", "เสียง รูป และขนาดของโทรศัพท์"))],
    banners: off.has("banners") ? [] : [
      { id: "banner:1", tag: "News", title: has("long") ? LONG : pick("Welcome to the city", "ยินดีต้อนรับสู่เมือง"), text: pick("What is new, and what comes next", "มีอะไรใหม่ และอะไรกำลังจะมา"), scene: "city", does: true, image: image("city") },
      { id: "banner:2", tag: "Event", title: pick("Battle night", "คืนแห่งการต่อสู้"), text: pick("Bring your gang and take the arena", "พาแก๊งของคุณมายึดสนาม"), scene: "battle", does: true },
      { id: "banner:3", tag: "Rewards", title: pick("Something every day", "มีของให้ทุกวัน"), text: pick("Stay a while and pick up your rewards", "อยู่ในเมืองแล้วกดรับรางวัลได้เลย"), scene: "gifts", does: false },
    ],
    events: has("empty") ? [] : [
      { id: "event:1", icon: "flag", label: has("long") ? LONG : "Street race", text: pick("Meet at the start, any car", "เจอกันที่จุดสตาร์ท รถอะไรก็ได้"), times: has("many") ? sorted(-300, -200, -100, 12, 100, 200, 300, 400) : sorted(-120, 12, 130), before: 10, lasts: 30, does: "waypoint" },
      { id: "event:2", icon: "cart", label: "Night market", text: pick("Traders come to the old harbour", "พ่อค้ามาที่ท่าเรือเก่า"), times: sorted(210), days: [(now.getDay() + 6) % 7, (now.getDay() + 7) % 7], before: 10, lasts: 90, does: "waypoint" },
      { id: "event:3", icon: "bag", label: "Supply drop", text: pick("One box for the first who are there", "กล่องเดียว ใครถึงก่อนได้ก่อน"), times: sorted(-240, -60, 70, 190, 310), before: 10, lasts: 15, does: "export" },
      ...(has("many") ? ["Fishing cup", "Treasure hunt", "Boat race"].map((label, i) => ({ id: `event:${4 + i}`, icon: "star", label, text: pick("Every evening", "ทุกเย็น"), times: sorted(300 + i * 30), before: 10, lasts: 15, does: i ? "export" : undefined })) : []),
    ],
    battles: { gangs: { label: "Gang battle", text: pick("Two gangs, one arena", "สองแก๊ง หนึ่งสนาม"), icon: "swords", does: "look" }, open: { label: "Open battle", icon: "trophy", does: "look" } },
    news: has("empty") ? [] : [
      { id: "news:1", date: "30 December 2026", tag: "New", image: image("city"), title: has("long") ? LONG : pick("The city has a new front page", "เมืองมีหน้าแรกใหม่แล้ว"), text: pick("Everything is in one place now: who is online, what comes next, and the way to your gang, the shops and your work.\n\nOpen it with its key at any time. The key can be changed in the settings of the game.", "ทุกอย่างอยู่ในที่เดียวแล้ว ใครออนไลน์ กิจกรรมต่อไปคืออะไร และทางไปแก๊ง ร้านค้า กับงานของคุณ\n\nกดปุ่มเปิดได้ทุกเมื่อ เปลี่ยนปุ่มได้ในการตั้งค่าของเกม").repeat(has("long") ? 5 : 1), button: "Rewards" },
      ...Array.from({ length: has("many") ? 9 : 1 }, (_, i) => ({ id: `news:${i + 2}`, date: "28 December 2026", tag: "Event", title: pick("Rules of the street race", "กติกาการแข่งรถบนถนน"), text: pick("Any car is allowed. Be at the start five minutes before a round.", "ใช้รถอะไรก็ได้ มาถึงจุดสตาร์ทก่อนเริ่มรอบห้านาที") })),
    ],
    again: Number(asked.get("again") ?? 0),
  });

  const page = () => ({
    players: off.has("players") ? undefined : 1000 + Math.floor(Math.random() * 9), most: 2048, duty: off.has("duty") ? [] : [has("nopolice") ? false : 12, 5, 3],
    clock: ((now.getDay() + 6) % 7) * 86400 + minutes * 60 + new Date().getSeconds(),
    session: 4210, number: alone ? undefined : "081 234 5678",
    battles: alone || has("empty") ? [] : [{ left: 5400, mode: "gangs", note: undefined }, { left: 12600, mode: "gangs" }, { left: 100000, mode: "gangs" }, ...(has("far") ? [{ left: 9 * 86400, mode: "gangs" }, { left: 12 * 86400, mode: "open" }] : [])],
    rewards: alone ? undefined : {
      seconds: 5 * 60 + 7198 - 300, still: has("still"),
      list: [[60, "taken", "bread"], [120, "open", "water"], [180, has("locked") ? "locked" : "open", "phone"], [240, "open", "money"], [300, "open", "box"], ...(has("many") ? [[360, "open", "bread"], [480, "open", "box"]] : [])].map(([time, state, name]) => ({ minutes: time, state, kind: "item", name, count: time, label: name })),
    },
  });

  mock.answer = async (name, body) => {
    await new Promise((done) => setTimeout(done, Number(asked.get("slow") ?? 80)));
    if (name === "look") return { ok: true, page: page() };
    if (has("fail")) return { ok: false, text: locale.refused };
    if (name === "press" && body.id === "banner:1") return { ok: true, at: "news" };
    if (name === "report" && letters(body.text) < 5) return { ok: false, text: locale.refused };
    if (name !== "set") receive({ action: "close" });
    return { ok: true };
  };

  window.send_it = receive;
  window.close_it = () => receive({ action: "close" });
  window.open_again = () => {
    receive({
      action: "open", at: asked.get("at") ?? undefined, page: page(), parts: parts(),
      words: {
        locale: locale.ui, city: "Los Santos", look: { side: asked.get("side") ?? "center", scale: Number(asked.get("scale") ?? 1) }, images: {}, items: "", key: "I", id: 1234,
        services: off.has("duty") ? [] : [{ name: "police", label: "Police", icon: "shield" }, { name: "medics", label: "Medics", icon: "cross" }, { name: "council", label: "Council", icon: "scales" }],
        profile: off.has("profile") ? false : { picture: true, job: true, phone: true, id: true }, seconds: Number(asked.get("seconds") ?? 7), every: 30,
        has: { categories: !off.has("categories"), events: !off.has("events"), rewards: !off.has("rewards") }, report: { least: 5, most: 300 },
      },
    });
  };
  window.open_again();
}
