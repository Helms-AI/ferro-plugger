# The rules

`ferro-architect governance` reads the source and the lockfiles and reports every broken rule.

```sh
ferro-architect governance --json
```

```json
{"schema_version":1,"ok":true,"files_scanned":130,"duration_ms":6,"violations":[]}
```

It exits with 0 when all is well and 1 when something is wrong.

| Rule | It reports |
|---|---|
| `G001` | A source or script file that isn't Ferro, outside the templates and the website in `site/` |
| `G002` | A system function declared outside `providers/` |
| `G003` | One system's function in another system's shell |
| `G004` | A seal that doesn't match, or a link flag that isn't allowed |

Each report has the file, line and column.

## In CI

Run it before you build, because [the compiler doesn't check the seal](lockfile#the-compiler-doesn-t-check-it):

```sh
ferro-architect governance --json && ferro test .
```

## Check an interface

```sh
ferro-architect audit-ui --json
ferro-architect audit-atomic --json
```

`audit-ui` runs the four rules again and adds checks for a user interface, such as colour contrast and controls without a name. `audit-atomic` checks how components are filed:

| Rule | It reports |
|---|---|
| `AT001` | More than one main component in a file |
| `AT002` | A small component that depends on a larger one, or a circle of dependencies |
| `AT003` | A small component with its own fixed colours |
| `AT004` | Names that break the naming rules |
