# Install

Add Ferro Plugger to your coding agent, or download its command by itself.

## Claude Code

```sh
claude plugin marketplace add Helms-AI/ferro-marketplace && claude plugin install ferro-plugger@ferro
```

Start a new session afterwards. The plugin brings the `ferro-architect` command, its [MCP server](mcp) and a skill that teaches the agent to use them.

## Codex

```sh
codex plugin marketplace add Helms-AI/ferro-marketplace && codex plugin add ferro-plugger@ferro
```

## The command on a Mac

You need a Mac with Apple silicon.

```sh
curl -fsSL https://github.com/Helms-AI/ferro-plugger/releases/download/v0.6.0/ferro-architect-v0.6.0-macos-arm64.tar.gz | tar xz && ./ferro-architect --version
```

It answers `ferro-architect 0.6.0`. Move the file to a folder on your `PATH` to run it as `ferro-architect`.

The release also has `SHA256SUMS.txt`, if you want to check the download first.

## What you need

`ferro-architect` checks and changes lockfiles by itself. To build a program you also need two things:

- **The Ferro compiler.** Get it from the [Ferro releases](https://github.com/Helms-AI/ferro/releases). These pages were tested with version 0.5.2.
- **The Ferro Plugger source.** The lockfiles name source files, and the compiler reads them:

```sh
git clone https://github.com/Helms-AI/ferro-plugger && cd ferro-plugger
```

## Build the command from source

```sh
mkdir -p target/release && ferro build --plugger src/architect/architect.lock src/architect/main.ferro -o target/release/ferro-architect
```

This took 0.6 seconds here.
