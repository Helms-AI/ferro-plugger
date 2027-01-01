# A web page

Compile the program to WebAssembly and run it in a browser.

The front page of this site does this. Choose “A web page” there, and the program below runs in your browser.

## Build it

```sh
ferro build --target wasm32 --plugger plugger.lock hello.ferro -o hello.o.wasm
```

This is an object file. It has no list of functions for the browser to call. [link.mjs](/link.mjs) adds one. It is 40 lines and needs only Node:

```sh
node link.mjs hello.o.wasm hello.wasm main
```

The result is about 1 MB, nearly all of it empty memory. Compressed with gzip, it is 15 KB, so turn compression on in your web server.

## Run it

The page gives the program a few functions, and the program calls them:

| Function | Called to |
|---|---|
| `dom_open` | Set the title and size |
| `dom_load_html` | Show a page |
| `dom_eval_js` | Run JavaScript |
| `dom_log` | Write a line of output |

```js
const memory = new WebAssembly.Memory({ initial: 32 });
const text = (at, size) => new TextDecoder().decode(new Uint8Array(memory.buffer, at, Number(size)));
let id = 1n;

const env = {
  __linear_memory: memory,
  __stack_pointer: new WebAssembly.Global({ value: 'i32', mutable: true }, 1 << 20),
  dom_open: (at, size) => { document.title = text(at, size); return 0; },
  dom_load_html: (at, size) => { document.querySelector('iframe').srcdoc = text(at, size); return 0; },
  dom_eval_js: () => 0,
  dom_log: (at, size) => console.log(text(at, size)),
  sh_next_uid: () => id++,
  sh_fs_exists: () => 0,
  sh_fs_read_str: () => 0
};

const reply = await fetch('hello.wasm');
const { instance } = await WebAssembly.instantiate(await reply.arrayBuffer(), { env });
instance.exports.main();
```

Show the page in an `<iframe sandbox>`, as this does, if you don't control its content.
