# The lockfile and its seal

A lockfile names one shell for each system, lists its source files and seals them with SHA-256.

## What is inside

```json
{
  "schema_version": 1,
  "targets": {
    "macos-arm64": {
      "provider_id": "shell-tui",
      "contract_id": "@ferro/shell@1",
      "version": "1.0.0",
      "sources": [
        "../../src/plugger/model.ferro",
        "../../providers/shell_tui/provider.ferro"
      ],
      "link_flags": [],
      "sha256": "2f3f09bdc395ca70e9f985bb42e73d512ef277659f2409afe8c4f63e47013726"
    }
  }
}
```

This example shows two of the ten source files.

| Field | Meaning |
|---|---|
| `targets` | One entry for each system: `macos-arm64`, `linux-x86_64`, `linux-aarch64`, `windows-x86_64` or `wasm32` |
| `provider_id` | The shell for that system |
| `contract_id` | The contract it follows |
| `sources` | The files to compile, relative to the lockfile |
| `link_flags` | System libraries to link |
| `sha256` | One seal over all the source files |

## Check the seal

```sh
ferro-architect governance
```

```text
governance: ok (61 files scanned in 4 ms, 0 violations)
```

We added one comment to the terminal shell and ran it again with `--json`:

```json
{"rule":"G004","file":"examples/hello_shell/plugger.tui.lock","line":1,"col":1,"message":"lockfile SHA-256 mismatch for target macos-arm64"}
```

The command then exits with 1, so a CI job stops.

## The compiler doesn’t check it

`ferro build` compiled the changed shell without a warning. The seal protects you only if something checks it. Run `ferro-architect governance` in CI, before you build.

## Link flags

The same check refuses a link flag with characters outside letters, digits and `_ . , / + : -`. That keeps shell commands out of the linker.

## More than one lockfile

`examples/hello_shell` has six:

| File | Builds |
|---|---|
| `plugger.lock` | A window on Mac, Linux and Windows, or a web page |
| `plugger.tui.lock` | A terminal program |
| `plugger.swiftui.lock` | The Ferro half of a SwiftUI app |
| `plugger.daemon.lock` | A service |
| `plugger.gtk4.lock` | A GTK 4 window on Linux |
| `plugger.worker.lock` | A Cloudflare Worker |

If a lockfile has no entry for your system, the build stops and says so.
