// Ferro Plugger — Zero-Dependency Cloudflare Worker Edge Host (ESM).
// Executes the pure-Ferro WASM32 `shell_cloudflare_worker` module directly in V8 / workerd.

function readULEB(buf, state) {
  let val = 0;
  let shift = 0;
  while (true) {
    const b = buf[state.p++];
    val |= (b & 0x7f) << shift;
    if ((b & 0x80) === 0) return val >>> 0;
    shift += 7;
  }
}

function readSLEB(buf, state) {
  let val = 0;
  let shift = 0;
  let b;
  do {
    b = buf[state.p++];
    val |= (b & 0x7f) << shift;
    shift += 7;
  } while (b & 0x80);
  if (shift < 32 && (b & 0x40)) val |= (~0 << shift);
  return val | 0;
}

function encodeULEB(v) {
  const out = [];
  let n = v >>> 0;
  do {
    let b = n & 0x7f;
    n >>>= 7;
    if (n !== 0) b |= 0x80;
    out.push(b);
  } while (n !== 0);
  return out;
}

function encodeSLEB(v) {
  const out = [];
  let n = v | 0;
  while (true) {
    const b = n & 0x7f;
    n >>= 7;
    if ((n === 0 && (b & 0x40) === 0) || (n === -1 && (b & 0x40) !== 0)) {
      out.push(b);
      break;
    }
    out.push(b | 0x80);
  }
  return out;
}

function patchULEB5(buf, off, value) {
  let n = value >>> 0;
  for (let i = 0; i < 5; i++) {
    let b = n & 0x7f;
    n >>>= 7;
    if (i < 4) b |= 0x80;
    buf[off + i] = b;
  }
}

function patchSLEB5(buf, off, value) {
  let n = value | 0;
  for (let i = 0; i < 5; i++) {
    let b = n & 0x7f;
    n >>= 7;
    if (i < 4) b |= 0x80;
    buf[off + i] = b;
  }
}

function patchI32(buf, off, value) {
  const v = value >>> 0;
  buf[off] = v & 0xff;
  buf[off + 1] = (v >>> 8) & 0xff;
  buf[off + 2] = (v >>> 16) & 0xff;
  buf[off + 3] = (v >>> 24) & 0xff;
}

function wrapSection(id, payload) {
  const lenBytes = encodeULEB(payload.length);
  const out = new Uint8Array(1 + lenBytes.length + payload.length);
  out[0] = id;
  out.set(lenBytes, 1);
  out.set(payload, 1 + lenBytes.length);
  return out;
}

/**
 * Links a single-TU relocatable WASM32 object produced by `ferro build --target wasm32`
 * into an executable standalone WebAssembly module (no-op if already linked with exports).
 */
export function linkFerroWasmObject(rawBytes) {
  const src = rawBytes instanceof Uint8Array ? rawBytes : new Uint8Array(rawBytes);
  const st = { p: 8 };
  const rawSections = new Map();
  let syms = [];
  let segAligns = [];
  let relocCode = [];
  let relocData = [];
  let hasExports = false;

  const readStr = (buf, s) => {
    const len = readULEB(buf, s);
    const slice = buf.subarray(s.p, s.p + len);
    s.p += len;
    return new TextDecoder().decode(slice);
  };

  while (st.p < src.length) {
    const id = src[st.p++];
    const sz = readULEB(src, st);
    const start = st.p;
    const end = start + sz;
    if (id === 7) hasExports = true;
    if (id !== 0) {
      rawSections.set(id, src.subarray(start, end));
    } else {
      const cs = { p: start };
      const name = readStr(src, cs);
      if (name === "linking") {
        readULEB(src, cs); // version
        while (cs.p < end) {
          const sub = src[cs.p++];
          const ssz = readULEB(src, cs);
          const send = cs.p + ssz;
          if (sub === 8) {
            const cnt = readULEB(src, cs);
            for (let i = 0; i < cnt; i++) {
              const kind = src[cs.p++];
              const flags = readULEB(src, cs);
              if (kind === 0 || kind === 2 || kind === 4) {
                const idx = readULEB(src, cs);
                const symName = (flags & 0x10) && !(flags & 0x40) ? "" : readStr(src, cs);
                syms.push({ kind, flags, idx, name: symName });
              } else if (kind === 1) {
                const symName = readStr(src, cs);
                let seg = -1, off = 0, dsz = 0;
                if (!(flags & 0x10)) {
                  seg = readULEB(src, cs);
                  off = readULEB(src, cs);
                  dsz = readULEB(src, cs);
                }
                syms.push({ kind, flags, name: symName, seg, off, dsz });
              } else if (kind === 3) {
                const idx = readULEB(src, cs);
                syms.push({ kind, flags, idx, name: "" });
              }
            }
          } else if (sub === 5) {
            const scnt = readULEB(src, cs);
            for (let i = 0; i < scnt; i++) {
              readStr(src, cs);
              const p2align = readULEB(src, cs);
              readULEB(src, cs);
              segAligns.push(p2align);
            }
          }
          cs.p = send;
        }
      } else if (name === "reloc.CODE" || name === "reloc.DATA") {
        readULEB(src, cs); // target section index
        const rcnt = readULEB(src, cs);
        const list = name === "reloc.CODE" ? relocCode : relocData;
        for (let i = 0; i < rcnt; i++) {
          const type = src[cs.p++];
          const offset = readULEB(src, cs);
          const index = readULEB(src, cs);
          let addend = 0;
          if (type === 3 || type === 4 || type === 5 || type === 9 || type === 10 || type === 12 || type === 16) {
            addend = readSLEB(src, cs);
          }
          list.push({ type, offset, index, addend });
        }
      }
    }
    st.p = end;
  }

  if (hasExports || syms.length === 0) return src;

  // Parse Data section & compute non-overlapping segment linear memory bases above 64 KiB stack.
  const origData = new Uint8Array(rawSections.get(11) || new Uint8Array(0));
  const segments = [];
  const segBase = [];
  let cursor = 65536;

  if (origData.length > 0) {
    const ds = { p: 0 };
    const segCnt = readULEB(origData, ds);
    for (let i = 0; i < segCnt; i++) {
      const mode = readULEB(origData, ds);
      if (mode === 0) {
        while (origData[ds.p++] !== 0x0b) {}
      }
      const dlen = readULEB(origData, ds);
      const dataStart = ds.p;
      ds.p += dlen;
      const align = 1 << (segAligns[i] || 4);
      cursor = (cursor + align - 1) & ~(align - 1);
      segBase.push(cursor);
      segments.push({ dataStart, dlen, addr: cursor });
      cursor += dlen;
    }
  }

  const symAddr = (symIndex) => {
    const sym = syms[symIndex];
    if (!sym || sym.kind !== 1 || sym.seg < 0) return 0;
    return (segBase[sym.seg] || 0) + sym.off;
  };

  // Apply DATA relocations in-place on origData before filtering zero-BSS segments.
  for (const r of relocData) {
    if (r.type === 5) patchI32(origData, r.offset, symAddr(r.index) + r.addend);
  }

  // Apply CODE relocations in-place on a mutable copy of Code section.
  const codePayload = new Uint8Array(rawSections.get(10));
  for (const r of relocCode) {
    if (r.type === 3) patchULEB5(codePayload, r.offset, symAddr(r.index) + r.addend);
    else if (r.type === 4) patchSLEB5(codePayload, r.offset, symAddr(r.index) + r.addend);
    else if (r.type === 5) patchI32(codePayload, r.offset, symAddr(r.index) + r.addend);
  }

  // Rebuild compact Data section skipping all-zero BSS segments (e.g., 1 MiB __sh_heap).
  const liveSegs = [];
  for (const seg of segments) {
    const slice = origData.subarray(seg.dataStart, seg.dataStart + seg.dlen);
    let nonZero = false;
    for (let k = 0; k < slice.length; k++) {
      if (slice[k] !== 0) { nonZero = true; break; }
    }
    if (nonZero) liveSegs.push({ addr: seg.addr, bytes: slice });
  }
  const dataChunks = [Uint8Array.from(encodeULEB(liveSegs.length))];
  for (const seg of liveSegs) {
    const addrLeb = encodeSLEB(seg.addr);
    const lenLeb = encodeULEB(seg.bytes.length);
    const hdr = new Uint8Array(1 + 1 + addrLeb.length + 1 + lenLeb.length);
    let o = 0;
    hdr[o++] = 0x00;
    hdr[o++] = 0x41;
    hdr.set(addrLeb, o); o += addrLeb.length;
    hdr[o++] = 0x0b;
    hdr.set(lenLeb, o);
    dataChunks.push(hdr, seg.bytes);
  }
  const newDataLen = dataChunks.reduce((a, c) => a + c.length, 0);
  const newData = new Uint8Array(newDataLen);
  let dp = 0;
  for (const ch of dataChunks) { newData.set(ch, dp); dp += ch.length; }

  // Build Export section for all non-local defined functions (`plugger_worker_*`, etc.).
  const enc = new TextEncoder();
  const expEntries = [];
  for (const sym of syms) {
    if (sym.kind === 0 && !(sym.flags & 0x10) && !(sym.flags & 0x02) && sym.name) {
      const nb = enc.encode(sym.name);
      const nl = encodeULEB(nb.length);
      const il = encodeULEB(sym.idx);
      const entry = new Uint8Array(nl.length + nb.length + 1 + il.length);
      entry.set(nl, 0);
      entry.set(nb, nl.length);
      entry[nl.length + nb.length] = 0x00;
      entry.set(il, nl.length + nb.length + 1);
      expEntries.push(entry);
    }
  }
  const expHdr = Uint8Array.from(encodeULEB(expEntries.length));
  const expLen = expHdr.length + expEntries.reduce((a, c) => a + c.length, 0);
  const expPayload = new Uint8Array(expLen);
  expPayload.set(expHdr, 0);
  let ep = expHdr.length;
  for (const e of expEntries) { expPayload.set(e, ep); ep += e.length; }

  const parts = [Uint8Array.from([0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00])];
  if (rawSections.has(1)) parts.push(wrapSection(1, rawSections.get(1)));
  if (rawSections.has(2)) parts.push(wrapSection(2, rawSections.get(2)));
  if (rawSections.has(3)) parts.push(wrapSection(3, rawSections.get(3)));
  if (rawSections.has(4)) parts.push(wrapSection(4, rawSections.get(4)));
  if (rawSections.has(5)) parts.push(wrapSection(5, rawSections.get(5)));
  if (rawSections.has(6)) parts.push(wrapSection(6, rawSections.get(6)));
  parts.push(wrapSection(7, expPayload));
  if (rawSections.has(12)) parts.push(wrapSection(12, Uint8Array.from(encodeULEB(liveSegs.length))));
  parts.push(wrapSection(10, codePayload));
  parts.push(wrapSection(11, newData));

  const total = parts.reduce((a, c) => a + c.length, 0);
  const linked = new Uint8Array(total);
  let outPos = 0;
  for (const p of parts) { linked.set(p, outPos); outPos += p.length; }
  return linked;
}

export async function instantiateFerroWorker(wasmBytes) {
  const linkedBytes = linkFerroWasmObject(wasmBytes);
  const memory = new WebAssembly.Memory({ initial: 32, maximum: 64 });
  const stackPointer = new WebAssembly.Global({ value: "i32", mutable: true }, 65536);
  const dec = new TextDecoder();
  const logs = [];
  let nextUid = 1n;

  const imports = {
    env: {
      __linear_memory: memory,
      __stack_pointer: stackPointer,
      worker_log(ptr, len) {
        logs.push(dec.decode(new Uint8Array(memory.buffer, ptr, Number(len))));
      },
      sh_next_uid() { return nextUid++; },
      sh_fs_exists() { return 0; },
      sh_fs_read_str() { return 0; },
    },
  };

  const { instance } = await WebAssembly.instantiate(linkedBytes, imports);
  const ex = instance.exports;
  return {
    boot: () => ex.plugger_worker_boot(),
    tck: () => ex.plugger_worker_tck(),
    readHtml: () => {
      const ptr = ex.plugger_worker_html_ptr();
      const len = Number(ex.plugger_worker_html_len());
      return dec.decode(new Uint8Array(memory.buffer, ptr, len));
    },
    logs,
  };
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const wasmBytes = env && (env.FERRO_WASM_BYTES || env.FERRO_WASM);
    if (!wasmBytes) {
      return new Response(JSON.stringify({
        schema_version: 1,
        ok: false,
        error: "Bind FERRO_WASM_BYTES from `ferro build --target wasm32 --plugger examples/hello_shell/plugger.worker.lock examples/hello_shell/main.ferro`",
      }), { status: 503, headers: { "content-type": "application/json" } });
    }

    const rt = await instantiateFerroWorker(wasmBytes);
    if (url.pathname === "/health") {
      return new Response(JSON.stringify({
        schema_version: 1,
        ok: true,
        status: "healthy",
        backend: "cloudflare-worker",
        target: "wasm32",
      }), { status: 200, headers: { "content-type": "application/json" } });
    }
    if (url.pathname === "/tck") {
      const passed = Number(rt.tck());
      const ok = passed === 6;
      return new Response(JSON.stringify({
        schema_version: 1,
        ok,
        backend: "cloudflare-worker",
        tck_passed: passed,
        tck_failed: ok ? 0 : 6 - passed,
      }), { status: ok ? 200 : 500, headers: { "content-type": "application/json" } });
    }
    if (url.pathname === "/render" || url.pathname === "/") {
      const status = Number(rt.boot());
      const html = rt.readHtml();
      return new Response(html, {
        status: status === 200 ? 200 : 500,
        headers: { "content-type": "text/html; charset=utf-8" },
      });
    }
    return new Response(JSON.stringify({ schema_version: 1, ok: false, error: "not found" }), {
      status: 404,
      headers: { "content-type": "application/json" },
    });
  },
};
