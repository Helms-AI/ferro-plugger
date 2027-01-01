// link.mjs IN OUT NAME… : gives a Ferro wasm32 object an export list, so that a browser can call it.
import { readFileSync, writeFileSync } from 'node:fs';
const [input, output, ...names] = process.argv.slice(2);
const bytes = readFileSync(input);
let at = 8;
const uleb = () => { let value = 0, shift = 0, b; do { b = bytes[at++]; value |= (b & 127) << shift; shift += 7; } while (b & 128); return value >>> 0; };
const pack = n => { const out = []; do { out.push((n & 127) | (n > 127 ? 128 : 0)); n >>>= 7; } while (n); return out; };
const string = () => { const size = uleb(); at += size; return bytes.toString('utf8', at - size, at); };
const sections = [], found = new Map();
while (at < bytes.length) {
  const start = at, id = bytes[at++], size = uleb(), end = at + size;
  if (id === 0 && string() === 'linking') {
    uleb();
    while (at < end) {
      const kind = bytes[at++], stop = uleb() + at;
      if (kind === 8) for (let count = uleb(); count > 0; count--) {
        const type = bytes[at++], flags = uleb(), undefinedSymbol = flags & 16;
        if (type === 1) { const name = string(); if (!undefinedSymbol) { uleb(); uleb(); uleb(); } void name; }
        else if (type === 3) uleb();
        else { const index = uleb(); if (!undefinedSymbol || flags & 64) { const name = string(); if (type === 0) found.set(name, index); } }
      }
      at = stop;
    }
  } else if (id !== 0) sections.push({ id, data: bytes.subarray(start, end) });
  at = end;
}
const entries = names.flatMap(name => { if (!found.has(name)) throw new Error(`${name} is not in ${input}: ${[...found.keys()]}`); const text = Buffer.from(name); return [...pack(text.length), ...text, 0, ...pack(found.get(name))]; });
const body = [...pack(names.length), ...entries];
const exported = Buffer.from([7, ...pack(body.length), ...body]);
const before = sections.filter(s => s.id < 7), after = sections.filter(s => s.id > 7);
writeFileSync(output, Buffer.concat([bytes.subarray(0, 8), ...before.map(s => s.data), exported, ...after.map(s => s.data)]));
