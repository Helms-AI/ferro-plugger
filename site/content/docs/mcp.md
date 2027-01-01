# For coding agents

The plugin gives an agent 12 tools. Each one runs the matching command.

The [plugin](install) sets this up. To connect another client, run the server yourself. It speaks MCP over standard input and output:

```json
{"mcpServers":{"ferro-plugger":{"command":"ferro-architect","args":["mcp"]}}}
```

## The tools

| Tool | What it does | Writes files |
|---|---|---|
| `plugger_analyze` | Counts the files and lines in each layer | No |
| `plugger_context` | Returns a short description of a contract or template | No |
| `plugger_governance` | Checks the four [rules](rules) | No |
| `plugger_audit_ui` | Checks an interface | No |
| `plugger_audit_atomic` | Checks how components are filed | No |
| `plugger_verify` | Checks the rules and the types for one lockfile | No |
| `plugger_tck` | Builds a shell and tests it | Build output |
| `plugger_matrix` | Compiles the example for every system | Build output |
| `plugger_switch` | Changes the shell in a lockfile | Yes |
| `plugger_rollback` | Undoes a change, using its receipt | Yes |
| `plugger_scaffold_template` | Starts an app | Yes |
| `plugger_scaffold_component` | Starts a component | Yes |

## A good order

1. `plugger_context` to learn the contract without reading the source.
2. `plugger_switch`, and keep the receipt.
3. `plugger_verify`, then `plugger_tck`.
4. `plugger_rollback` with the receipt if something fails.
