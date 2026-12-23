// Who is in the list and in which order. Nothing here touches the page

const order = new Intl.Collator(undefined, { numeric: true, sensitivity: "base" });

export function createPeople() {
  let people = new Map();

  return {
    set(rows) {
      people = new Map(rows.map((row) => [row.id, { ...row }]));
    },
    change(rows, gone) {
      for (const id of gone) people.delete(id);
      for (const row of rows) people.set(row.id, { ...row });
    },
    talk(id, on) {
      const one = people.get(id);
      if (one) one.talking = on;
    },
    // places is how many names fit. Names keep their order, so a row only moves when somebody comes or leaves,
    // or when a talker from further down takes the place of the last one who is quiet
    view({ places, onlyTalking }) {
      const all = [...people.values()].sort((a, b) => Number(b.own) - Number(a.own) || order.compare(a.name, b.name) || a.id - b.id);
      const wanted = onlyTalking ? all.filter((one) => one.talking) : all;
      const keep = new Set(wanted.slice(0, places));
      for (const one of wanted.slice(places)) {
        if (!one.talking) continue;
        const quiet = [...keep].reverse().find((other) => !other.talking && !other.own);
        if (!quiet) break;
        keep.delete(quiet);
        keep.add(one);
      }
      return { rows: wanted.filter((one) => keep.has(one)), more: Math.max(0, wanted.length - places), count: people.size };
    },
  };
}
