// Browser preview only: npm run dev, or the built page opened outside the game

export function start(configure, handlers) {
  const params = new URLSearchParams(location.search);
  // ?design=rail for everything, or ?design=rail&in-items=medal&in-prompt=card
  const all = params.get("design") || "medal";
  const parts = ["messages", "items", "announce", "countdown", "prompt", "progress"];
  configure({
    designs: Object.fromEntries(parts.map((part) => [part, params.get(`in-${part}`) || all])),
    kinds: {
      info: { icon: "info", color: "accent" },
      success: { icon: "check", color: "success" },
      warning: { icon: "warning", color: "warning" },
      error: { icon: "error", color: "danger" },
      police: { icon: "shield", color: "#6f8dff" },
    },
    margin: { x: 24, y: 24, "bottom-left": { x: 24, y: 240 }, "bottom-center": { y: 64 } },
    newestAtEdge: params.has("edge"),
    max: 5,
    maxWaiting: 20,
    whenFull: "wait",
    group: true,
    timeLine: true,
    items: { max: 6, merge: true, images: params.get("images") || "", ext: "png" },
    panels: {
      announce: {
        max: 2,
        maxLetters: 300,
        choices: [5, 10, 20, 30],
        seconds: 10,
        maxTimes: 5,
        senders: [
          { label: "System", kind: "info", icon: "megaphone", style: "card" },
          { label: "Admin", kind: "warning", icon: "shield", style: "card" },
          { label: "Staff", kind: "success", icon: "users", style: "line" },
        ],
      },
      countdown: { max: 3, lastKind: "error", lastSeconds: 10 },
      texts: {
        title: "Announcement",
        placeholder: "Write what everyone should read",
        from: "From",
        seconds: "Time",
        times: "Times",
        send: "Announce",
        close: "Close",
        second: "s",
        preview: "Preview",
        cancel: "Cancel",
        done: "Done",
        stopped: "Stopped",
        hold: "กดค้าง",
        sent: "The announcement was sent",
        denied: "You may not announce",
        slow: "Wait a moment before the next announcement",
        empty: "Write something first",
      },
      cancelKey: "BACK",
    },
    look: { outline: params.get("outline") ?? 1, scale: Number(params.get("scale")) || 1, colors: params.get("accent") ? { accent: params.get("accent") } : {} },
  });
  if (!params.has("clear")) document.body.style.background = "linear-gradient(160deg, #8fa3b5 0%, #5d6b58 55%, #3a3f38 100%)";

  let serial = 0;
  const position = params.get("position") || "top-right";
  const push = (note, own) => {
    serial += 1;
    handlers.show({ note: { id: note.id || `n${serial}`, kind: "info", position, duration: 5000, ...note }, serial, own });
    return serial;
  };
  window.notify = { push, ...handlers };

  const long = Number(params.get("stay")) || 8000;
  // ?show=notes, panels or form. Without it the first two show together
  const show = params.get("show");
  const top = "top-center";
  const low = "bottom-center";
  // ?show=hold&style=plain&world=1&down=1 or &fill=6000
  if (show === "hold") {
    const world = params.has("world") || undefined;
    const fill = Number(params.get("fill")) || undefined;
    if (world) handlers.promptAt({ x: 0.5, y: 0.52, s: Number(params.get("s")) || 1 });
    handlers.prompt({
      note: { text: params.get("prompt") || "[E] ค้นถังขยะ", hold: fill ? undefined : 1500, fill, style: params.get("style") || undefined, world, icon: params.get("icon") || undefined, kind: params.get("kind") || "info", position: low },
    });
    if (params.has("down")) setTimeout(() => handlers.promptHold({ on: true }), 500);
    return;
  }
  if (show === "form") handlers.compose({ allowed: [1, 2, 3], text: params.get("text") || "" });
  if (!show || show === "panels") {
    handlers.announce({
      note: { serial: 1, title: "Admin", by: "Som", kind: "warning", icon: "shield", style: "card", position: top, duration: long, text: "คืนนี้ 21:00 มีกิจกรรมแข่งรถที่สนามบิน ลงทะเบียนได้ที่จุดนัดพบ" },
    });
    handlers.announce({
      note: { serial: 2, title: "Staff", kind: "success", icon: "users", style: "line", position: top, duration: long, text: "The market is open again" },
    });
    handlers.countdown({ note: { id: "restart", title: "Server restart", text: "เก็บรถก่อนเวลาที่กำหนด", seconds: 58, of: 300, kind: "warning", icon: "clock", position: top } });
    handlers.countdown({ note: { id: "cars", style: "ring", title: "Vehicle clean-up", seconds: 14, of: 60, kind: "warning", icon: "car", position: top } });
    handlers.prompt({ note: { text: params.get("prompt") || "[E] เปิดคลังสินค้า", kind: "info", position: low } });
    handlers.progress({
      note: { serial: 1, label: "กำลังซ่อมรถ", duration: long, cancel: true, kind: "info", icon: "tool", style: params.get("bar") || "bar", position: low },
    });
  }
  if (show && show !== "notes") return;
  push({ text: "ล็อกรถแล้ว", icon: "lock", duration: long });
  push({ kind: "success", title: "เบิกยานพาหนะสำเร็จ", text: "ยานพาหนะทะเบียน ABC 123 รออยู่ที่จุดจอด", icon: "car", duration: long });
  push({ kind: "error", text: "คุณมีเงินไม่พอ ต้องใช้ ~g~$3,000~s~", icon: "error", duration: long });
  push({ kind: "error", text: "คุณมีเงินไม่พอ ต้องใช้ ~g~$3,000~s~", icon: "error", duration: long });
  if (params.get("image")) push({ title: "งานเปิดตัวรถใหม่", text: "วันเสาร์ 20:00 ที่โชว์รูมกลางเมือง", icon: "car", image: params.get("image"), duration: long });
  push({ kind: "warning", title: "Restart", text: "The server restarts in 10 minutes. Park your vehicle and finish what you are doing", icon: "clock", duration: long });
  push(
    {
      id: "crate",
      kind: "police",
      title: "Crate opened",
      icon: "gift",
      duration: false,
      items: [
        { name: "bread", label: "Bread", count: 3 },
        { name: "key", label: "กุญแจคลังสินค้า", count: -1 },
      ],
    },
    true,
  );
  const item = (name, label, count) =>
    push({ kind: count > 0 ? "success" : "error", position: "bottom-right", duration: long, item: { name, label, count } });
  item("bread", "ขนมปัง", 1);
  item("water", "Water", -1);
  item("steel", "A very long name for a piece of scrap steel", 1250);
  setTimeout(() => item("bread", "ขนมปัง", 2), 900);
}
