# A window on a Mac

Open a native window that shows HTML, or give a SwiftUI app a Ferro program inside.

![A Mac window titled Hello. It says: Hello from one program.](/images/window.avif)

## A native window

```sh
ferro build --plugger plugger.lock hello.ferro -o hello
```

The shell makes an `NSWindow` with a `WKWebView` inside. It links two libraries that every Mac has, Cocoa and WebKit.

| What you set | Field of `ShellWindowSpec` |
|---|---|
| The title | `title` |
| The size in points | `width`, `height` |
| The first page | `initial_html` |
| Open nothing | `headless` |

Call `load_html` to show another page and `eval_js` to run JavaScript in it.

The window behaves like any other on a Mac:

- It has the usual app, Edit and Window menus. To use your own, set the main menu before `open`.
- Closing the window or quitting ends `run_loop`, so your program can save its work before it returns.
- Clicked links to other sites, and `window.open`, open in the visitor’s own browser or mail app. Only `http`, `https` and `mailto` links do. With app files, every move to another site does this, clicked or not.
- Call `set_minimum_size(width, height)` to stop the window from getting too small.

## Show files that ship with your app

Choose a folder before you open the window, and leave `initial_html` empty:

```ferro
match shell.use_app_files(ShellAppFiles { root: "/path/to/web", entry: "index.html" }) {
    .Ok(_) => {},
    .Err(e) => { platform_write_out(e) ; return 1u8 },
}
```

The page opens at `ferro-app://localhost`. WebKit treats that address as secure. Module scripts, images and fonts with relative addresses work, and you don't need a web server.

- The page can read only files inside the folder. A path or a link that leads outside gets a 404.
- `use_app_files` returns an error if the folder or the first page is missing.
- If you set `initial_html` as well, or call `load_html` later, that HTML gets the same address and can use the same files.
- Without app files, a page has no address. WebGPU is missing and relative files don't load.
- The shell reads a whole file at once, and it doesn't answer range requests. Large videos are a poor fit.

### Check for WebGPU

WebGPU needs the secure address, but that is not enough: the Mac's version of macOS must offer it too. In our tests it was missing on macOS 15 and worked on macOS 27. We didn't test the versions between.

Check in the page, and keep a fallback such as WebGL 2:

```js
const adapter = await navigator.gpu?.requestAdapter();
if (adapter) {
  startWebGPU(adapter);
} else {
  startWebGL2();
}
```

`navigator.gpu` is missing when the system doesn't offer WebGPU. `requestAdapter` can also return `null`, so check both, as this code does.

## Talk to the page

This needs [app files](#show-files-that-ship-with-your-app), because the shell accepts messages only from your own address. In the page:

```js
ferro.postMessage("save", JSON.stringify({ name: "Plan" }));
addEventListener("ferromessage", (e) => console.log(e.detail.channel, e.detail.body));
```

In the program, use this loop in place of `run_loop`:

```ferro
while true {
    match kernel_next_event(mut kernel, mut shell, 1000u64) {
        .Err(e) => { platform_write_out(e) },
        .Ok(got) => match got {
            .None => {},
            .Some(ev) => match ev {
                .IpcMessage { channel, body } => { let _ = shell.post_message("saved", body) },
                .Closed => { break },
                _ => {},
            },
        },
    }
}
```

- A channel is a name of up to 128 bytes. A body is text of up to 65,536 bytes. The page gets an error at once if a message breaks these rules.
- The shell refuses messages from any other address, such as a frame from another site, and writes the reason to standard error.
- Up to 256 messages can wait. The shell refuses more until your program takes some.
- `kernel_next_event` also applies [the guard’s](guard) size limit. If you set `with_max_payload` lower, larger messages become dead letters.
- A message sent before the page has loaded is lost. Let the page speak first.
- The signed UI bridge sends its events on the channel `ui-bridge`.
- `eval_js` still returns only `dispatched`. To get a result, have the page send a message.

## A SwiftUI app

Here Ferro does the work and a Swift app draws it. The two talk through standard input and output, one JSON message on each line.

```sh
ferro build --plugger examples/hello_shell/plugger.swiftui.lock examples/hello_shell/main.ferro -o target/release/hello_shell_swiftui
(cd templates/macos-swiftui/ThemeEngine && ferro pkg fetch --frozen)
swift run --package-path templates/macos-swiftui
```

The second line fetches the theme that both halves share. Start the app with `FERRO_SHARED_APPEARANCE=1` to use the colours from `~/.config/ferro/ui/theme/appearance.json`.

We ran the Ferro half. It sends messages such as this one:

```json
{"kind":"open","title":"Hello","width":720,"height":420,"html":"<body>…</body>"}
```

We did not run the Swift app for these pages.
