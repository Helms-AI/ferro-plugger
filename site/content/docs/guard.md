# The guard

Send commands through `kernel_dispatch`, and nine steps check, clean and record each one.

Calls that go straight to the shell skip all of this. [Your first program](first-app) does, because it shows only its own text. Use the guard when content comes from somewhere else.

## Use it

```ferro
let builder: PluggerKernelBuilder = PluggerKernelBuilder.new()
builder.with_target("macos-arm64")
builder.with_max_payload(65536u64)
let kernel: PluggerContainer = match builder.build() {
    .Ok(ready) => ready,
    .Err(reason) => {
        platform_write_out(reason)
        return 1u8
    },
}
let shell: PlatformShell = platform_create_shell()

match kernel_dispatch(mut kernel, mut shell, ShellCommand.NavigateHtml { html: page }) {
    .Ok(_) => platform_write_out("shown\n"),
    .Err(reason) => platform_write_out("refused: ${reason}\n"),
}
```

We gave it a page with a `<script>` in it. It answered:

```text
refused: guard:xss
```

## The nine steps

1. Check the message format and its text encoding.
2. Give it an ID, so its records can be matched.
3. Record it.
4. Check it against the rules below.
5. Hide secrets.
6. If the same command already ran, return the earlier answer.
7. Hand it to the shell.
8. Seal the answer with SHA-256.
9. Record the answer and tell any listeners.

A command that fails is kept in a list of failures with its reason.

## What it refuses

| Reason | Cause |
|---|---|
| `stage1:bad` | The format version is wrong, or the text isn't valid UTF-8 |
| `guard:sv` | The format version is wrong |
| `guard:id` | The contract or the operation has no name |
| `guard:sz` | It is larger than `with_max_payload` allows |
| `guard:xss` | A page to show contains `<script`, `javascript:` or `onerror=` |

The last check is a short list of patterns, and it covers `NavigateHtml` only. It doesn't check the first page that `Open` shows. Clean untrusted HTML before you show it.

## What it hides

It replaces bearer tokens and keys that start with `sk-` or `ghp_` with `[REDACTED]`.
