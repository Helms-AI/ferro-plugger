# Write your own shell

Add a place for programs to run by writing one file and sealing it.

## Write the file

Create `providers/shell_<name>/provider.ferro`. It needs four things in `namespace plugger`:

1. A `PlatformShell` struct that holds the state.
2. `platform_create_shell()`, which returns one.
3. `platform_write_out(text)` and `platform_has_flag(flag)`. Most shells take both from `src/plugger/layers/posix_host.ferro`.
4. `impl ShellProvider for PlatformShell`, with every call in [the contract](contract). You may leave out `use_app_files`, `next_event`, `post_message` and `set_minimum_size`. The shell then refuses them.

The shortest example to copy is `providers/shell_tui/provider.ferro`.

## Keep system calls inside

Only files under `providers/` may declare an `extern fn`. A shell may name only its own system's functions. Rules `G002` and `G003` check both.

## Reuse the shared parts

| File in `src/plugger/layers` | Gives you |
|---|---|
| `posix_host.ferro` | Output, flags and tag removal |
| `stdio_ndjson.ferro` | Messages to an app in another language |
| `service_host.ferro` | The `/health`, `/tck` and `/render` answers |

## Test it

Write a lockfile entry that lists your file last, after the same kernel files as the other entries. Then run:

```sh
ferro-architect verify --lock path/to/plugger.lock --target macos-arm64 --json
ferro-architect tck --lock path/to/plugger.lock --json
```

`verify` checks the rules and the types. `tck` builds the shell and runs the six contract checks. If the seal is wrong, `verify` reports `G004`.
