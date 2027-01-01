# The contract

Every shell follows `@ferro/shell@1`. These are the calls your program can make.

```ferro
pub trait ShellProvider {
    fn capabilities(self) -> ShellCapabilities
    fn open(mut self, spec: ShellWindowSpec) -> Result<ShellEvent, str>
    fn load_html(mut self, html: str) -> Result<ShellEvent, str>
    fn eval_js(mut self, script: str) -> Result<str, str>
    fn sys_sync(mut self, kind: str, payload: str) -> Result<ShellEvent, str>
    fn run_loop(mut self) -> u8
    fn close(mut self)
}
```

| Call | What it does |
|---|---|
| `capabilities` | Says which shell this is, and whether it has a web view and JavaScript |
| `open` | Opens the window, or its equivalent |
| `load_html` | Shows a page |
| `eval_js` | Runs JavaScript, or returns an error if the shell has none |
| `sys_sync` | Passes on system details, such as a new window title |
| `run_loop` | Waits for events until the visitor leaves, then returns the exit code |
| `close` | Closes the shell. Calling it twice does no harm |

## Ask what a shell can do

Shells differ, so ask before you depend on something:

```ferro
let caps: ShellCapabilities = shell.capabilities()
if caps.has_eval_js {
    let _ = shell.eval_js("document.title = 'Ready'")
}
```

## The test for a shell

`run_shell_tck` runs six checks:

1. The shell names itself and its system.
2. It opens without a screen.
3. It loads a page and reports its size.
4. `eval_js` does what `capabilities` promised.
5. Closing twice is safe.
6. The guard refuses a command that is too large or malformed.

```sh
ferro-architect tck --lock examples/hello_shell/plugger.tui.lock --json
```

All five shells we ran passed six of six.
