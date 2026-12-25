// Songs that nobody made, for working on the page. The sound is a clock without any
const hues = [[212, 28], [342, 18], [158, 46], [268, 320], [24, 350], [190, 230], [48, 12], [300, 250]];
export function coverOf(id) {
  const c = document.createElement("canvas");
  Object.assign(c, { width: 640, height: 360 });
  const g = c.getContext("2d");
  const n = [...id].reduce((sum, letter) => sum * 7 + letter.charCodeAt(0), 3) % 9973;
  const [a, b] = hues[n % hues.length];
  const back = g.createLinearGradient(120, 0, 520, 360);
  back.addColorStop(0, `hsl(${a}, 62%, 46%)`);
  back.addColorStop(1, `hsl(${b}, 58%, 20%)`);
  g.fillStyle = back;
  g.fillRect(0, 0, 640, 360);
  for (let i = 0; i < 9; i++) {
    g.strokeStyle = `hsla(${b + i * 8}, 80%, 80%, ${0.12 + i * 0.05})`;
    g.lineWidth = 7;
    g.beginPath();
    g.arc(320 + ((n % 5) - 2) * 24, 330 - (n % 3) * 70, 40 + i * 27, Math.PI, 2 * Math.PI);
    g.stroke();
  }
  return c.toDataURL("image/webp", 0.9);
}

export function musicOf({ thai, empty, key }) {
  const pick = (th, en) => (thai ? th : en);
  const all = [
    ["mock0000001", pick("ไฟท้ายสุดสะพาน", "Tail lights on the bridge"), pick("ชายฝั่งตะวันตก", "West Shore"), 214],
    ["mock0000002", pick("ฝนลงที่ท่าเรือ", "Rain at the harbour"), pick("มิวและเพื่อน", "Mew and friends"), 188],
    ["mock0000003", "Neon Hours", "The Late Shift", 243],
    ["mock0000004", pick("กลับบ้านกี่โมง (เวอร์ชันนั่งเล่นหน้าบ้านกับเพื่อนเก่า)", "What time are you home (porch version with old friends)"), pick("อาทิตย์", "Artit"), 305],
    ["mock0000005", "Slow Lane", "Marigold", 176],
    ["mock0000006", pick("เมืองนี้ไม่เคยหลับ", "This town never sleeps"), pick("เฟิร์นและวงขับรถเล่น", "Fern and the night drive"), 229],
  ];
  const far = [["mock0000007", "Harbour Lights (Official Audio)", "North Pier", 201], ["mock0000008", "Harbour Lights, live", "North Pier", 266], ["mock0000009", pick("ไฟท่าเรือ", "Lights"), "Sora", 193]];
  const song = (id) => [...all, ...far].find((one) => one[0] === id);
  let lists = empty ? [] : [[1, pick("ขับรถกลางคืน", "Night drive"), ["mock0000003", "mock0000001", "mock0000005"]], [2, pick("เปิดหน้าร้าน", "For the shop"), ["mock0000002", "mock0000006", "mock0000004", "mock0000001"]]];
  let last = 2;
  const list = (id) => lists.find((one) => one[0] === id);
  return {
    song,
    answers: {
      find(text, further) {
        if (/^https?:/.test(text || "")) return /youtu/.test(text) ? [[song("mock0000003")], false] : [false, "song_link"];
        if (further) return key ? [far, false] : [false, "song_away"];
        const words = (text || "").toLowerCase();
        return [empty ? [] : all.filter((one) => `${one[1]} ${one[2]}`.toLowerCase().includes(words)), key && words.length > 1];
      },
      lists: () => lists.map(([id, name, songs]) => [id, name, songs.length, songs[0] || false]),
      list: (id) => (list(id) ? list(id)[2].map(song) : [false, "list_gone"]),
      make: (name, first) => (lists.push([++last, name.trim(), first ? [first] : []]), last),
      rename: (id, name) => ((list(id)[1] = name.trim()), true),
      drop: (id) => ((lists = lists.filter((one) => one[0] !== id)), true),
      add: (id, one) => (list(id)[2].includes(one) ? [false, "list_has"] : (list(id)[2].push(one), true)),
      take: (id, one) => ((list(id)[2] = list(id)[2].filter((v) => v !== one)), true),
    },
    // Counts the seconds a song would have played
    player: (on) => {
      let beat = null;
      let id = null;
      let at = 0;
      const did = (...what) => (window.phoneSongs ||= []).push(what);
      const length = () => song(id)?.[3] || 200;
      const run = () => {
        clearInterval(beat);
        beat = setInterval(() => {
          at += 0.25;
          on.ontime(at, length());
          if (at < length()) return;
          clearInterval(beat);
          on.onend();
        }, 250);
      };
      return {
        load(next, start) {
          [id, at] = [next, start || 0];
          did("load", id, at);
          clearInterval(beat);
          setTimeout(() => {
            if (id !== next) return;
            if (next === "mock0000008") return on.onbad("song_none");
            on.onplay();
            run();
          }, 200);
        },
        play: () => (did("play"), run()),
        pause: () => (did("pause"), clearInterval(beat)),
        seek: (to) => (did("seek", to), (at = to)),
        volume: (value) => did("volume", Math.round(value * 100)),
        close: () => (did("close"), clearInterval(beat), (id = null)),
      };
    },
  };
}
