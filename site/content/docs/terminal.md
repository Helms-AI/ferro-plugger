# A terminal program

Show the same page as text, and take commands from the keyboard.

```sh
ferro build --plugger plugger.tui.lock hello.ferro -o hello && ./hello
```

The shell removes the HTML tags and draws a frame around the words:

```text
+--- Hello ---+
| Hello from one program
+------------------------+
```

## Commands

| Type | To |
|---|---|
| `:html <h1>New</h1>` | Show other content |
| `:caps` | See which shell is running |
| `:tck` | Test the shell against the contract |
| `:q` | Leave |

## Good to know

- It needs a terminal with 24-bit colour for the right colours.
- It can't run JavaScript. `eval_js` returns an error that says so.
- It strips tags, not styles. Text inside a `<style>` element appears on the screen, so put styles in `style` attributes.
