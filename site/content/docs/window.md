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

## Show files that ship with your app

Choose a folder before you open the window, and leave `initial_html` empty:

```ferro
match shell.use_app_files(ShellAppFiles { root: "/path/to/web", entry: "index.html" }) {
    .Ok(_) => {},
    .Err(e) => { platform_write_out(e) ; return 1u8 },
}
```

The page opens at `ferro-app://localhost`. WebKit treats that address as secure, so WebGPU works, and so do module scripts, images and fonts with relative addresses. You don't need a web server.

- The page can read only files inside the folder. A path or a link that leads outside gets a 404.
- `use_app_files` returns an error if the folder or the first page is missing.
- If you set `initial_html` as well, or call `load_html` later, that HTML gets the same address and can use the same files.
- Without app files, a page has no address. WebGPU is missing and relative files don't load.
- The shell reads a whole file at once, and it doesn't answer range requests. Large videos are a poor fit.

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
