// Things without a picture are drawn by what their name says. A box of 100 by 100
export const DRAWN = {
  box: [
    ["b", "M50 14 84 30V70L50 86 16 70V30Z"],
    ["g", "M30 23.400 64 39.400V53L54 48.500V44L20.500 28Z"],
    ["l", "M16 30 50 46 84 30M50 46V86"],
  ],
  food: [
    ["b", "M14 52C10 36 24 26 50 26S90 36 86 52C85 57 82 58 82 62V74C82 78 80 80 76 80H24C20 80 18 78 18 74V62C18 58 15 57 14 52Z"],
    ["g", "M24 62H76V74H24Z"],
    ["l", "M37 35 30 49M53 33 46 47M69 35 62 49"],
  ],
  burger: [
    ["b", "M16 46C16 30 32 21 50 21S84 30 84 46Z"],
    ["g", "M13 51H87C89 51 89 58 87 58H82L74 65 66 58H13C11 58 11 51 13 51Z"],
    ["b", "M16 64H66L74 71 81 64H84V71C84 76 81 79 76 79H24C19 79 16 76 16 71Z"],
    ["l", "M36 34H37M50 30H51M63 35H64M43 40H44M57 40H58"],
  ],
  bag: [
    ["l", "M39 24V19C39 13 61 13 61 19V24"],
    ["b", "M36 22H64C74 22 78 30 78 40V80C78 85 75 88 70 88H30C25 88 22 85 22 80V40C22 30 26 22 36 22Z"],
    ["g", "M32 56H68V76H32Z"],
    ["l", "M22 48H78M44 48V56M56 48V56"],
  ],
  drink: [
    ["b", "M42 14H58V26C58 34 68 36 68 48V82C68 86 65 88 62 88H38C35 88 32 86 32 82V48C32 36 42 34 42 26Z"],
    ["g", "M33 54H67V73H33Z"],
    ["l", "M40 12H60M39 60H52M39 66H47"],
  ],
  phone: [
    ["b", "M33 10H67C71 10 74 13 74 17V83C74 87 71 90 67 90H33C29 90 26 87 26 83V17C26 13 29 10 33 10Z"],
    ["g", "M32 21H68V77H32Z"],
    ["l", "M46 84H54M46 15.500H54"],
  ],
  radio: [
    ["b", "M31 34H69C73 34 75 36 75 40V84C75 88 73 90 69 90H31C27 90 25 88 25 84V40C25 36 27 34 31 34Z"],
    ["g", "M33 43H57V56H33Z"],
    ["l", "M35 34V10M66 46V53M33 66H67M33 73.500H67M33 81H67"],
  ],
  health: [
    ["b", "M21 32H79C83 32 86 35 86 39V77C86 81 83 84 79 84H21C17 84 14 81 14 77V39C14 35 17 32 21 32Z"],
    ["l", "M37 32V25C37 21 40 19 43 19H57C60 19 63 21 63 25V32"],
    ["g", "M45 43H55V53H65V63H55V73H45V63H35V53H45Z"],
  ],
  tools: [
    ["b", "M20 42H80C84 42 86 44 86 48V78C86 81 84 83 81 83H19C16 83 14 81 14 78V48C14 44 16 42 20 42Z"],
    ["l", "M33 42V31C33 27 36 25 39 25H61C64 25 67 27 67 31V42M14 59H43M57 59H86"],
    ["g", "M43 53H57V66H43Z"],
  ],
  wear: [
    ["b", "M34 15C38 23 62 23 66 15L90 29 81 47 72 43V86H28V43L19 47 10 29Z"],
    ["g", "M28 62H72V74H28Z"],
    ["l", "M28 43V36M72 43V36"],
  ],
  key: [
    ["b", "M54 38A20 20 0 1 1 14 38A20 20 0 1 1 54 38Z"],
    ["b", "M49 50 82 83 90 75 84 69 88 65 80 57 76 61 57 42Z"],
    ["g", "M40 33A7 7 0 1 1 26 33A7 7 0 1 1 40 33Z"],
  ],
  money: [
    ["l", "M18 74H82M24 81H76"],
    ["b", "M15 28H85C87 28 88 29 88 31V65C88 67 87 68 85 68H15C13 68 12 67 12 65V31C12 29 13 28 15 28Z"],
    ["g", "M61 48A11 11 0 1 1 39 48A11 11 0 1 1 61 48Z"],
    ["l", "M21 37H28M72 59H79"],
  ],
  pistol: [
    ["b", "M12 28H85C87 28 88 29 88 31V46H61L57 57H45L37 82H17L25 53C17 52 12 49 12 43Z"],
    ["g", "M30 28H54V37H30Z"],
    ["l", "M46 57C45 51 47 47 51 46M27 60 38 63"],
  ],
  rifle: [
    ["b", "M4 42H28L35 37H72V41H96V47H72V53H60L56 68H46L49 53H38L28 57 4 64Z"],
    ["g", "M38 27H58V34H38Z"],
    ["d", "M62 53 66 71H75L71 53Z"],
  ],
  knife: [
    ["b", "M89 11C70 17 48 36 36 53L47 64C64 52 83 30 89 11Z"],
    ["l", "M83 20 45 57M29 53 47 71"],
    ["d", "M34 58 42 66 24 86C20 90 10 80 14 76Z"],
  ],
  bat: [
    ["b", "M88 12C94 18 91 26 84 34L46 66 34 54 66 16C74 9 82 6 88 12Z"],
    ["g", "M57 27 73 43 65 50 50 35Z"],
    ["d", "M34 54 46 66 24 86 14 76Z"],
  ],
  torch: [
    ["b", "M12 41H60L73 31H86V69H73L60 59H12C10 59 9 58 9 56V44C9 42 10 41 12 41Z"],
    ["g", "M86 31C94 40 94 60 86 69Z"],
    ["l", "M22 41V59M31 41V59M44 50H53"],
  ],
  baton: [
    ["b", "M9 43H88C92 43 92 53 88 53H9C5 53 5 43 9 43Z"],
    ["d", "M27 53H36V76C36 80 27 80 27 76Z"],
    ["l", "M16 43V53M22 43V53"],
  ],
};

const GUESS = [
  [/flashlight|torch|lamp/, "torch"],
  [/nightstick|baton|crowbar|wrench|poolcue|golf/, "baton"],
  [/knife|dagger|machete|switchblade|bottle_weapon|hatchet|sword/, "knife"],
  [/weapon_bat|hammer|knuckle/, "bat"],
  [/rifle|smg|shotgun|sniper|mg\b|musket/, "rifle"],
  [/pistol|stungun|revolver|weapon_/, "pistol"],
  [/burger|hotdog/, "burger"],
  [/bag|backpack|pouch/, "bag"],
  [/bread|food|sandwich|pizza|taco|donut|apple|cake|snack|meat|fish/, "food"],
  [/water|cola|drink|beer|wine|juice|coffee|milk|tea\b|whiskey|vodka/, "drink"],
  [/phone|tablet|laptop/, "phone"],
  [/radio/, "radio"],
  [/bandage|medikit|medkit|firstaid|pill|med/, "health"],
  [/kit|tool|screw|drill|lockpick/, "tools"],
  [/shirt|cloth|vest|armou?r|mask|hat\b/, "wear"],
  [/key|card/, "key"],
  [/money|cash|coin|gold/, "money"],
];

// One color for each family of things, everything else has the one of the page
const TONES = {
  food: "232, 164, 84",
  burger: "232, 164, 84",
  tools: "238, 126, 74",
  bat: "214, 158, 100",
  health: "62, 207, 142",
  money: "92, 200, 136",
  wear: "150, 130, 224",
  bag: "150, 130, 224",
  key: "240, 200, 96",
  torch: "245, 206, 96",
};

export function drawingName(thing) {
  if (thing.kind === "account") return "money";
  const name = String(thing.name ?? "").toLowerCase();
  const found = GUESS.find(([sign]) => sign.test(name));
  return found ? found[1] : thing.kind === "weapon" ? "pistol" : "box";
}

export const drawnAs = (thing) => DRAWN[drawingName(thing)];
export const toneAs = (thing) => (thing.kind !== "vehicle" && TONES[drawingName(thing)]) || "var(--accent-rgb)";
