# Your first program

Write one program, then build it as a window, a terminal program, a service and a web page.

Work in `examples/hello_shell` inside the Ferro Plugger source. It already holds the lockfiles. [Install](install#what-you-need) says how to get it.

## Write it

Save this as `hello.ferro`, or [download it](/hello.ferro):

```ferro
namespace hello;

pub fn main() -> u8 {
    let page: str = "<body style='margin:48px;font:600 44px system-ui'>Hello from one program</body>"
    let spec: ShellWindowSpec = ShellWindowSpec {
        title: "Hello",
        width: 720u32,
        height: 420u32,
        initial_html: page,
        headless: platform_has_flag("--headless"),
    }

    let shell: PlatformShell = platform_create_shell()
    match shell.open(spec) {
        .Ok(_) => shell.run_loop(),
        .Err(reason) => {
            platform_write_out(reason)
            1u8
        },
    }
}
```

The program never names an operating system. `platform_create_shell` returns whichever shell the lockfile chose.

## Build a window

```sh
ferro build --plugger plugger.lock hello.ferro -o hello && ./hello
```

On a Mac, a window opens. The program is 34,000 bytes.

## Build a terminal program

```sh
ferro build --plugger plugger.tui.lock hello.ferro -o hello && ./hello
```

```text
+--- Hello ---+
| Hello from one program
+------------------------+
```

It then waits for a command. Type `:q` to leave. [Terminal](terminal) lists the others.

## Build a service

```sh
ferro build --plugger plugger.daemon.lock hello.ferro -o hello && ./hello
```

Type `GET /health` and press Return. [Service](service) shows the answers.

## Build a web page

```sh
ferro build --target wasm32 --plugger plugger.lock hello.ferro -o hello.wasm
```

A browser needs one more step before it can run this file. [Web page](web) has it.

## Check the result without a screen

Add `--headless` to open nothing. This is useful in CI:

```sh
./hello --headless
```
