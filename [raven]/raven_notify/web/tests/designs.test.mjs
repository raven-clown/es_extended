import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { designOf } from "../src/lib/designs.js";
import { CLOSE, WAIT } from "../src/lib/fold.js";
import { firstPart, firstWord, sizeOf } from "../src/lib/letters.js";
import { atEdge } from "../src/lib/look.js";
import { EXIT_TIME } from "../src/lib/stack.js";
import { parse } from "../src/lib/text.js";

const lua = readFileSync(new URL("../../shared/domain/look.lua", import.meta.url), "utf8");
const listed = (name) => [...lua.match(new RegExp(`${name} <const> = \\{([^}]*)\\}`))[1].matchAll(/"(\w+)"/g)].map((m) => m[1]);
const LANES = { text: "messages", items: "items", announce: "announce", countdown: "countdown", prompt: "prompt", progress: "progress" };

test("the page knows every design and part of the config", () => {
  assert.deepEqual(Object.values(LANES).sort(), listed("PARTS").sort());
  for (const design of listed("DESIGNS")) {
    for (const [lane, part] of Object.entries(LANES)) assert.equal(designOf({ designs: { [part]: design } }, lane).name, design);
  }
});

test("without a design, or with one it does not know, a part is a panel", () => {
  for (const setup of [undefined, {}, { designs: {} }, { designs: { messages: "glass" } }, { designs: { messages: "toString" } }]) {
    assert.equal(designOf(setup, "text").name, "card");
  }
});

test("only progress in the shade at the top or the bottom runs along the edge of the screen", () => {
  const shade = designOf({ designs: { progress: "shade" } }, "progress");
  assert.deepEqual(["top-center", "bottom-left", "middle-right"].map((at) => atEdge(shade, at)), ["top", "bottom", ""]);
  assert.equal(atEdge(designOf({ designs: { progress: "medal" } }, "progress"), "bottom-center"), "");
});

test("the first word and the rest are the whole text again", () => {
  assert.deepEqual(firstWord("Vehicle locked"), ["Vehicle", " locked"]);
  assert.deepEqual(firstWord("Vehicle locked", null), ["Vehicle", " locked"]);
  assert.deepEqual(firstWord('"Hi" there')[0], '"Hi');
  assert.deepEqual(firstWord(""), ["", ""]);
  for (const text of ["เบิกยานพาหนะสำเร็จ", "  two spaces", "!!!", "$3,000 paid"]) assert.equal(firstWord(text).join(""), text);
});

test("keys and bold words behind the first word stay in the text", () => {
  const parts = parse("Press ~INPUT_CONTEXT~ to <b>open</b>");
  assert.deepEqual(firstPart(parts), ["Press", [{ ...parts[0], text: " " }, ...parts.slice(1)]]);
  assert.ok(firstPart(parts)[1].some((part) => part.key === "E"));
  assert.deepEqual(firstPart(parse("One")), ["One", []]);
});

test("a text that starts with a key or has colours of its own is not split", () => {
  for (const text of ["~INPUT_CONTEXT~ opens it", "It costs ~g~$50", ""]) assert.deepEqual(firstPart(parse(text)), ["", parse(text)]);
});

test("a row is closed before it is taken away", () => {
  assert.ok(WAIT + CLOSE < EXIT_TIME);
});

test("a text without a place to split does not become one long coloured word", () => {
  const long = "x".repeat(80);
  assert.deepEqual(firstWord(long), ["", long]);
  assert.deepEqual(firstWord(long, null), ["", long]);
});

test("the size goes by the letters that take room", () => {
  assert.equal(sizeOf("เบิกยานพาหนะสำเร็จแล้ว"), "big");
  assert.deepEqual(["", "x".repeat(22), "x".repeat(23), "x".repeat(61)].map((text) => sizeOf(text)), ["big", "big", "mid", "long"]);
});
