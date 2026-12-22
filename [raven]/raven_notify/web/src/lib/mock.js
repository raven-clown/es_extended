// Browser preview only: npm run dev, or the built page opened outside the game

export function start(configure, handlers) {
  const params = new URLSearchParams(location.search);
  configure({
    kinds: {
      info: { icon: "info", color: "accent" },
      success: { icon: "check", color: "success" },
      warning: { icon: "warning", color: "warning" },
      error: { icon: "error", color: "danger" },
      police: { icon: "shield", color: "#6f8dff" },
    },
    margin: { x: 24, y: 24, "bottom-left": { x: 24, y: 240 } },
    newestAtEdge: params.has("edge"),
    max: 5,
    maxWaiting: 20,
    whenFull: "wait",
    group: true,
    timeLine: true,
    items: { max: 6, merge: true, images: "", ext: "png" },
    look: { scale: Number(params.get("scale")) || 1, colors: params.get("accent") ? { accent: params.get("accent") } : {} },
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
  push({ text: "ล็อกรถแล้ว", icon: "lock", duration: long });
  push({ kind: "success", title: "เบิกยานพาหนะสำเร็จ", text: "ยานพาหนะทะเบียน ABC 123 รออยู่ที่จุดจอด", icon: "car", duration: long });
  push({ kind: "error", text: "คุณมีเงินไม่พอ ต้องใช้ ~g~$3,000~s~", icon: "error", duration: long });
  push({ kind: "error", text: "คุณมีเงินไม่พอ ต้องใช้ ~g~$3,000~s~", icon: "error", duration: long });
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
