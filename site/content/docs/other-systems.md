# Linux, Windows and Workers

Four more shells compile on a Mac. We have not run their programs.

Everything on this page was compiled for these pages, and nothing on it was run. The result is an object file. Link it on the system it is for.

## Linux

```sh
ferro build --target linux-x86_64 --plugger plugger.lock hello.ferro -o hello.o
```

Use `linux-aarch64` for ARM. This shell uses GTK 3 and WebKitGTK, so link with `-lgtk-3 -lwebkit2gtk-4.1`.

## Linux with GTK 4

```sh
ferro build --target linux-aarch64 --plugger plugger.gtk4.lock hello.ferro -o hello.o
```

This one is for Wayland. Link with `-lgtk-4 -lwebkitgtk-6.0`.

## Windows

```sh
ferro build --target windows-x86_64 --plugger plugger.lock hello.ferro -o hello.obj
```

It uses WebView2. Link with `user32`, `ole32` and `WebView2Loader`.

## Cloudflare Workers

```sh
ferro build --target wasm32 --plugger plugger.worker.lock hello.ferro -o ferro_worker.wasm
```

`templates/cloudflare-worker` has the Worker that loads this file and answers `/health`, `/tck` and `/render`.

## Phones

The `templates` folder also has starting points for iOS and Android apps. They use the same messages as the [SwiftUI app](window#a-swiftui-app).

## Compile for all of them

```sh
ferro-architect matrix --json
```

```json
{"schema_version":1,"ok":true,"targets":{"macos-arm64":true,"linux-x86_64":true,"linux-aarch64":true,"windows-x86_64":true,"wasm32":true,"shell-tui":true}}
```
