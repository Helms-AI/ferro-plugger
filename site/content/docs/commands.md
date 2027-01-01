# Commands

Everything `ferro-architect` 0.5.0 can do.

Add `--json` to any command except `mcp` for an answer that a program can read. `--root` names the source folder, and `--lock` the lockfile.

| Command | What it does |
|---|---|
| `analyze` | Counts files and lines in each layer |
| `context [target or template]` | Describes a contract or a template |
| `governance` | Checks [the four rules](rules) |
| `audit-ui` | Checks an interface |
| `audit-atomic [folder]` | Checks how components are filed |
| `design` | Describes the whole structure |
| `plan --target … --provider …` | Shows a [swap](swap) without doing it |
| `switch --target … --provider …` | Swaps a shell and returns a receipt |
| `apply --target … --provider …` | Carries out a planned swap |
| `rollback <receipt>` | Undoes a swap |
| `verify --lock … --target …` | Checks the rules and the types |
| `tck --lock …` | Builds a shell and tests it against [the contract](contract) |
| `matrix` | Compiles the example for every system |
| `scaffold-template` | Starts [an app](scaffold) |
| `scaffold-component` | Starts a component |
| `mcp` | Runs the [server for agents](mcp) |

## When something goes wrong

A command that fails exits with 1. With `--json`, it also says why:

```json
{"schema_version":1,"ok":false,"error":"unknown provider"}
```

| Error | What to do |
|---|---|
| `unknown provider` | Use one of the [shell names](swap#shell-names) |
| `receipt not found` | Check the receipt, and run from the folder where you made the swap |
| `failed writing scaffold files` | Create the output folder first |
| `invalid tier, domain, name, or out path` | Use a singular tier, such as `atom`, and letters, digits or hyphens in names |
