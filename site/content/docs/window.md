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
