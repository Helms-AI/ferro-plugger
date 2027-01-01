# Swap and undo

Change the shell in a lockfile with one command, and take it back with another.

Run these in the Ferro Plugger source, where the shells are. `--lock` names the lockfile to change.

## Look first

```sh
ferro-architect plan --lock examples/hello_shell/plugger.lock --target macos-arm64 --provider shell-tui --json
```

```json
{"schema_version":1,"ok":true,"dry_run":true,"lock_path":"examples/hello_shell/plugger.lock","target":"macos-arm64","from_provider":"shell-macos-wkwebview","to_provider":"shell-tui"}
```

Nothing changes yet.

## Swap

```sh
ferro-architect switch --lock examples/hello_shell/plugger.lock --target macos-arm64 --provider shell-tui --json
```

```json
{"schema_version":1,"ok":true,"receipt_id":"rcpt-49ea83b11949ee37","target":"macos-arm64","from_provider":"shell-macos-wkwebview","to_provider":"shell-tui"}
```

The real answer also holds the file's SHA-256 before and after. The command replaces the shell, its source files, its link flags and its seal. Build again, and the Mac window is a terminal program.

## Undo

```sh
ferro-architect rollback rcpt-49ea83b11949ee37 --json
```

The lockfile returns to what it was. We compared it with a copy from before the swap, and every byte matched. Running the same undo twice does no harm.

## Shell names

`shell-macos-wkwebview`, `shell-macos-swiftui`, `shell-linux-webkitgtk`, `shell-linux-gtk4-wayland`, `shell-windows-webview2`, `shell-web-wasm32`, `shell-cloudflare-worker`, `shell-daemon-service`, `shell-tui`.

Any other name is refused with `unknown provider`.
