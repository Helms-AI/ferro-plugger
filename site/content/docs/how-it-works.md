# How it works

The compiler reads a lockfile, adds one shell to your program and leaves out the rest.

## The parts

| Part | What it is |
|---|---|
| Your program | Ferro code that asks for a shell and uses it |
| The contract | `@ferro/shell@1`, the list of things every shell can do |
| A shell | The code for one place, such as a Mac window or a terminal |
| The lockfile | The shell you chose for each system, with its files and their seal |

## At build time

1. `ferro build --plugger plugger.lock` opens the lockfile.
2. It finds the entry for the system you are building for.
3. It compiles your program together with the source files in that entry.
4. It passes that entry's link flags to the linker.

There is no plugin to load when the program runs, and no list of systems to check. A shell you didn't choose is not in the file. We searched the finished Mac window for the names of the Linux and Windows libraries, and found none.

## When it runs

`platform_create_shell()` returns the shell. Every shell answers the same calls, so the rest of your program stays the same. [The contract](contract) lists them.

## Two ways to use a shell

- **Directly.** Call `shell.open` and the other functions yourself. This is the shortest way, and [your first program](first-app) does it.
- **Through the guard.** Send each command through `kernel_dispatch`. It checks the command, hides secrets and keeps a record. Use this for anything that handles content you didn't write. [The guard](guard) explains it.
