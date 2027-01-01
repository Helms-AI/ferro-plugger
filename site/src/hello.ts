export interface WebPage { readonly title: string; readonly html: string }

/** Runs the same hello.ferro, built for the browser, and returns what it drew. */
async function run(): Promise<WebPage> {
  const memory = new WebAssembly.Memory({ initial: 32 });
  const decoder = new TextDecoder();
  const text = (at: number, size: bigint): string => decoder.decode(new Uint8Array(memory.buffer, at, Number(size)));
  let title = '', html = '', id = 1n;
  const env = {
    __linear_memory: memory,
    __stack_pointer: new WebAssembly.Global({ value: 'i32', mutable: true }, 1 << 20),
    dom_open: (at: number, size: bigint): number => { title = text(at, size); return 0; },
    dom_load_html: (at: number, size: bigint): number => { html = text(at, size); return 0; },
    dom_eval_js: (): number => 0,
    dom_log: (): void => undefined,
    sh_next_uid: (): bigint => id++,
    sh_fs_exists: (): number => 0,
    sh_fs_read_str: (): number => 0
  };
  const reply = await fetch(new URL('hello.wasm', document.baseURI));
  const { instance } = await WebAssembly.instantiate(await reply.arrayBuffer(), { env });
  const main = instance.exports['main'];
  if (typeof main !== 'function' || main() !== 0) throw new Error('hello.wasm did not run');
  return { title, html };
}

let page: Promise<WebPage> | undefined;
export const runHello = (): Promise<WebPage> => page ??= run();
