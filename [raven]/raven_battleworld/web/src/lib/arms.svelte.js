// Pictures of weapons as white shapes. Until a picture is there, or when there is none, a drawn shape of its kind stands for it

const SHAPE = {
  long: "M1 14.500h58v8H1zM56 13l9-3V4c0-2 1-3 3-3h41l8 5-5 5h-7l-2 2-3-2-2 2-3-2-2 2-3-2h-4v9h7l2-2 3 2 2-2 3 2 2-2 3 2h6l3 5-7 5H80c-4 0-6-1-9-3l-15-3z",
  cue: "M1 14 34 15 119 17v2.500L34 21.500 1 22.500zM5 14.100v8.200h3v-8.100zM30 14.900v6.700h3v-6.700z",
  bat: "M0 13h5v10H0zM6 15l34-.5L92 9.500c14-1.500 26 2 26 8.500s-12 10-26 8.500L40 21.500 6 21z",
  blade: "M2 14.500 30 13v9.500L8 24.500l-6-1zM32 10h3v15h-3zM36 12l70-4c9 4 13 9 13 14-8 2-13 2-19 1l-64-1.500z",
  axe: "M1 16h84v6.500H1zM78 5h6c6 3 14 4 22 1 5 7 6 19 2 28-8-4-18-5-24-3h-6z",
  knife: "M14 15c8-3 18-3 28-1v8c-10 1-20 1-28 0zM42 11h4v14h-4zM46 13h44c8 1 13 4 18 9H46z",
  hammer: "M1 16h86v6H1zM84 6h16c4 0 8 2 10 5v13c-2 3-6 5-10 5H84z",
  rod: "M2 15h26v7H2zM29 13h4v11h-4zM34 16h80c3 0 4 1 4 2.500s-1 2.500-4 2.500H34z",
  bottle: "M10 9h48c8 0 12 4 20 6h26c3 0 4 1 4 3s-1 3-4 3H78c-8 2-12 6-20 6H10c-3 0-5-2-5-5v-8c0-3 2-5 5-5z",
  fist: "M34 8h38c8 0 14 5 14 12s-6 12-14 12H46c-8 0-14-5-14-11V10zM88 13h10v14H88z",
  pistol: "M30 7h62c3 0 5 2 5 4v7H62l-3 6H48l-7 11H28l8-17-6-4z",
  rifle: "M1 12h22l10-4h40V5h6v3h38v4H84l-2 5H70l5 14H63l-6-14H46l-5 9H30l4-10H23L4 24z",
  shotgun: "M1 14 28 9h88v4H70v4H34l-8 3L4 26z",
};

const WORDS = [
  [/WRENCH/, "long"], [/POOLCUE/, "cue"], [/BAT$|BAT_|GOLFCLUB/, "bat"], [/MACHETE|SWORD|KATANA/, "blade"], [/HATCHET|AXE/, "axe"], [/HAMMER/, "hammer"], [/KNIFE|DAGGER|SWITCHBLADE/, "knife"],
  [/BOTTLE/, "bottle"], [/KNUCKLE|UNARMED/, "fist"], [/PISTOL|REVOLVER|MICROSMG/, "pistol"], [/SHOTGUN|MUSKET/, "shotgun"], [/RIFLE|SMG|MG$|GUN/, "rifle"],
];

export const shapeOf = (name) => SHAPE[WORDS.find(([word]) => word.test(name))?.[1] ?? "rod"];
export const FIST = SHAPE.fist;

export const pictures = $state({});

// Loaded once before the first match, so nothing pops in while people fight
export function load({ weapons, pictures: path, extension }) {
  if (!path) return;
  for (const { name } of weapons) {
    const image = new Image();
    image.onload = () => (pictures[name] = image.src);
    image.src = `${path}/${name}.${extension}`;
  }
}
