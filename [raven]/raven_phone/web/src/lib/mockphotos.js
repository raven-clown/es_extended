// The albums and the trash of the phone in the browser, and something for its camera to look at
export function shelfOf({ thai, pictures, empty }) {
  const ids = (...at) => at.map((i) => pictures[i]?.[0]).filter(Boolean);
  let albums = empty ? [] : [[1, thai ? "ทะเลหน้าร้อน" : "Summer at the sea", ids(0, 2, 4)], [2, thai ? "อู่กับแก๊งท้ายซอย" : "Garage crew", ids(1)], [3, thai ? "ห้องใหม่" : "The new flat", []]];
  let stars = empty ? [] : ids(1, 3, 5);
  let count = 3;
  const day = 86400;
  const trash = empty ? [] : [[90, pictures[6][1], 900, 1200, pictures[6][4], 6.4 * day], [91, pictures[2][1], 900, 1200, pictures[2][4], 1.2 * day]];
  const gone = (name) => {
    const at = pictures.findIndex((p) => p[1] === name);
    if (at < 0) return false;
    const [p] = pictures.splice(at, 1);
    trash.unshift([p[0], p[1], p[2], p[3], p[4], 7 * day]);
    return true;
  };
  return {
    shelf: () => ({ favourites: stars, albums: albums.map((a) => [...a]), trash: trash.length, bytes: pictures.length * 412000 }),
    album: (id, name) => {
      if (!id) albums = [...albums, [++count, name, []]];
      else albums.find((a) => a[0] === id)[1] = name;
      return id || count;
    },
    unalbum: (id) => ((albums = albums.filter((a) => a[0] !== id)), true),
    fill: (album, text, on) => {
      const list = text.split(",").map(Number);
      const change = (now) => (on ? [...new Set([...now, ...list])] : now.filter((id) => !list.includes(id)));
      if (!album) stars = change(stars);
      else albums = albums.map((a) => (a[0] === album ? [a[0], a[1], change(a[2])] : a));
      return true;
    },
    drop: (name) => gone(name) || [false, "picture_gone"],
    drops: (names) => names.split(",").filter(gone).length,
    trash: () => trash,
    back: (id) => {
      const at = trash.findIndex((p) => p[0] === id);
      const row = trash.splice(at, 1)[0].slice(0, 5);
      pictures.push(row);
      return row;
    },
    forget: (id) => (id ? trash.splice(trash.findIndex((p) => p[0] === id), 1) : trash.splice(0), true),
  };
}

// A street at dusk that moves a little, drawn again every time the camera looks
export function gameOf() {
  const c = document.createElement("canvas");
  Object.assign(c, { width: 1920, height: 1080 });
  const g = c.getContext("2d");
  const paint = () => {
    const turn = window.phoneTurn || 0;
    const zoom = (window.phoneZoom || 1) * (window.phoneFill || 1);
    const now = performance.now() / 1000;
    const sky = g.createLinearGradient(0, 0, 0, 760);
    const noon = location.search.includes("noon");
    sky.addColorStop(0, noon ? "#bfe2ff" : "#26406f");
    sky.addColorStop(0.6, noon ? "#eaf6ff" : "#c77a5e");
    sky.addColorStop(1, noon ? "#ffffff" : "#ffcf8f");
    g.setTransform(1, 0, 0, 1, 0, 0);
    g.fillStyle = sky;
    g.fillRect(0, 0, 1920, 1080);
    g.setTransform(zoom, 0, 0, zoom, 960 * (1 - zoom), 540 * (1 - zoom));
    for (let i = -14; i < 28; i++) {
      const high = 180 + ((i * 97 + 1400) % 260);
      const x = i * 150 + turn;
      g.fillStyle = `hsl(${222 + (i % 5) * 4}, 26%, ${(noon ? 78 : 17) + ((i + 20) % 4) * 3}%)`;
      g.fillRect(x, 720 - high, 132, high);
      g.fillStyle = "rgba(255, 214, 140, .75)";
      for (let y = 0; y < high - 30; y += 34) for (let k = 0; k < 4; k++) if ((i * 7 + y + k * 13) % 3 === 0) g.fillRect(x + 14 + k * 28, 734 - high + y, 14, 18);
    }
    g.fillStyle = noon ? "#d9dade" : "#23242b";
    g.fillRect(-4000, 720, 9000, 900);
    g.fillStyle = "#d9b45a";
    for (let i = -20; i < 40; i++) g.fillRect(i * 170 + turn * 1.4, 880, 90, 9);
    const x = window.phoneFront ? 960 : 1010 + turn * 1.2;
    const k = window.phoneFront ? 2.6 : 1;
    const y = window.phoneFront ? 1180 : 860;
    g.fillStyle = "#b8433f";
    g.beginPath();
    g.roundRect(x - 58 * k, y - 210 * k, 116 * k, 220 * k, 34 * k);
    g.fill();
    g.fillStyle = "#e2b08c";
    g.beginPath();
    g.arc(x + Math.sin(now) * 2, y - 256 * k, 42 * k, 0, 7);
    g.fill();
    g.fillStyle = "#2b1c18";
    g.beginPath();
    g.arc(x + Math.sin(now) * 2, y - 270 * k, 43 * k, 3.1, 6.3);
    g.fill();
  };
  // The page reads the canvas as if it was the picture of the game
  let runs;
  Object.defineProperty(window, "phoneGame", { get: () => ((runs ||= setInterval(paint, 33)), paint(), c) });
}

// The game behind the page while the camera is open
export function seeGame(on) {
  const c = window.phoneGame;
  c.style.cssText = "position:fixed;inset:0;width:100%;height:100%;object-fit:cover;z-index:-1";
  if (on) document.body.prepend(c);
  else c.remove();
}
