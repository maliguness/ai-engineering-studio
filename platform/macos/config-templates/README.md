# MCP configuration templates (macOS)

Status: Owner-tested package scripts, not clean-machine verified. The templates themselves are UNVERIFIED:
no MCP server is bundled with this repository and none of these entries has been run against a clean machine.

This repository does not start any MCP server automatically. MCP connection settings are provided as optional
templates that you copy into your own project and approve yourself.

## What the templates are

| Template | Server name | Purpose |
|---|---|---|
| `ltspice.mcp.example.json` | `ltspice` | an LTspice MCP server that you install yourself (experimental, unverified) |
| `matlab.mcp.example.json` | `matlab` | the MATLAB MCP server that you install from MathWorks |
| `cad.mcp.example.json` | `cad` | a command that you provide, which reaches your own CAD MCP server; a placeholder only |

- The server names `cad`, `ltspice` and `matlab` are fixed. The plugin agents refer to tools named
  `mcp__cad__*`, `mcp__ltspice__*` and `mcp__matlab__*`; under another name the agents will not see them.
- Every `<PLACEHOLDER>` must be replaced by you. The templates contain no real paths and no server code.
- A working directory cannot be set with a `cwd` or `workdir` key (Claude Code ignores both). If your server
  supports a working-directory option, pass it as an argument or an environment variable as shown in the
  MATLAB template.
- Distribution rights, licence terms and version compatibility of the servers and of the products behind them
  (LTspice, MATLAB and Simulink, and your CAD application) are your responsibility. Nothing here grants any right to them.

### MATLAB notes

- The MATLAB server is installed from MathWorks; it is not part of this repository. Check the flag names in the
  template against the documentation of the server version you installed.
- Keep `--disable-telemetry=true`.
- The server controls one MATLAB session on your machine under your own licence. Use it as a single user and do
  not expose it to other people.

### CAD notes (macOS)

Some CAD applications run only on Windows. On an Apple Silicon Mac that can mean a Windows 11 ARM virtual machine
that you set up yourself. The `cad` template is only a slot for a launcher command that you write or obtain; how
that launcher reaches your own CAD MCP server depends on your setup and is not provided, tested or supported
here. CAD execution through MCP is unverified.

## How to add a server (you do this; nothing here edits your files)

Always keep a backup and never paste a template over an existing configuration.

### Option A: project `.mcp.json`

1. Go to your own project folder (not the extracted package folder).
2. If `.mcp.json` already exists, back it up: `cp .mcp.json .mcp.json.backup`.
3. If there is no `.mcp.json`, copy one template to `.mcp.json` and edit it. If there is one, copy only the
   entry (for example the `"ltspice": { ... }` block) into the existing `mcpServers` object by hand.
4. Replace every `<PLACEHOLDER>`.
5. Start `claude` in that folder. A new project server is listed as "Pending approval" until you approve it.
   Run `claude mcp list` to see its state (this starts the servers).

### Option B: `claude mcp add-json` (private to you for this project)

```
claude mcp add-json --scope local ltspice '{"command":"/your/absolute/path/to/server","args":[]}'
```

`--scope local` keeps the entry in your own Claude Code configuration for the current project instead of a shared
file. Use the same `command`, `args` and `env` values that you would put in the template. To undo:
`claude mcp remove ltspice --scope local`.

The installer, the uninstaller and `aes-doctor.sh` never write MCP settings. The doctor only reads the text of the
project `.mcp.json` to report whether entries named `cad`, `ltspice` and `matlab` exist and whether
`<PLACEHOLDER>` values remain.

## What this does and does not give you

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool.
