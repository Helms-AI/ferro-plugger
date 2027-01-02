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
    fn use_app_files(mut self, files: ShellAppFiles) -> Result<str, str>
    fn next_event(mut self, wait_ms: u64) -> Result<Option<ShellEvent>, str>
    fn post_message(mut self, channel: str, body: str) -> Result<str, str>
    fn set_minimum_size(mut self, width: u32, height: u32) -> Result<str, str>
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
| `use_app_files` | Chooses a folder of files for the page, before `open`. Returns the address the page gets |
| `next_event` | Waits up to `wait_ms` for a message from the page, or for the window to close |
| `post_message` | Sends a message to the page |
| `set_minimum_size` | Limits how small the window can get, if `has_minimum_size` is true |

## Ask what a shell can do

Shells differ, so ask before you depend on something:

```ferro
let caps: ShellCapabilities = shell.capabilities()
if caps.has_eval_js {
    let _ = shell.eval_js("document.title = 'Ready'")
}
```

`has_app_files` says whether the shell can show a folder of files with `use_app_files`. If so, `app_origin` holds the address the page gets. Today only the [macOS window](window#show-files-that-ship-with-your-app) can. The others return an error.

`has_page_messages` says whether the page and the program can [send each other messages](window#talk-to-the-page), and `max_message_bytes` is the largest text either can send.

## The test for a shell

`run_shell_tck` runs six checks:

1. The shell names itself and its system, and gives an address for app files only if it can show them.
2. It opens without a screen.
3. It loads a page and reports its size.
4. `eval_js` does what `capabilities` promised.
5. Closing twice is safe.
6. The guard refuses a command that is too large or malformed.

```sh
ferro-architect tck --lock examples/hello_shell/plugger.tui.lock --json
```

All five shells we ran passed six of six.
