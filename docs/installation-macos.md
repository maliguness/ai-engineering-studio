# Installation on macOS (Apple Silicon)

This guide covers the macOS package, `ai-engineering-studio-v0.1.0-macos-arm64.zip`. The Windows package is
separate and is **NOT TESTED**; see [installation-windows.md](installation-windows.md).

## What was and was not verified

| Item | Status |
|---|---|
| Plugin validation, install and discovery from a local-directory marketplace into a scratch project | Done on Apple Silicon with Claude Code 2.1.334 (orchestrator and verification plugins; see [capabilities-and-limitations.md](capabilities-and-limitations.md)) |
| The installer, uninstaller and doctor scripts | Run from the package by the owner in an isolated configuration directory (the installer also for the runtime tests below), **not verified on a clean machine**. A personal setup does not verify this package for other users |
| Intel Macs and other architectures | Untested |
| Claude Code versions other than 2.1.334 | Untested |
| Model-run tests (discovery, delegation, tool access, skills, project start, `doctor` skill, review workflow) | Owner-verified on 2026-12-06 with stand-in servers and synthetic projects, in an isolated configuration, not a clean machine: see [runtime-verification-macos.md](runtime-verification-macos.md). Real engine execution and real projects remain UNVERIFIED |

## Requirements

| Item | Needed for | Notes |
|---|---|---|
| macOS on Apple Silicon (arm64), zsh or bash | everything | Other architectures: untested |
| Claude Code 2.1.334 or newer | everything | The installer refuses older versions; behaviour was verified on 2.1.334 only |
| `python3` | plugin helper scripts and the mechanical calculation scripts | Minimum version not yet determined; the doctor prints the version it finds |
| LTspice (`/Applications/LTspice.app`) | electronics, simulation | Optional; planning and review work without it |
| MATLAB (`/Applications/MATLAB_*.app`) | control-systems, analysis | Optional; your own MathWorks licence |
| Codex CLI | independent review | Optional; without it reviews are reported as NOT PERFORMED |
| Perplexity MCP server | research skill | Optional; you install it yourself |
| A CAD application of your own, if it needs a Windows 11 ARM virtual machine | optional external tool for your own CAD MCP server | Optional, your own licences and set-up; see below |

## Route A: marketplace commands

If you install from a fork or mirror, replace `maliguness` with the owner shown where you got this project.

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install engineering-orchestrator@ai-engineering-studio
claude plugin install engineering-verification@ai-engineering-studio
claude plugin install electronics-engineering@ai-engineering-studio
```

Add `mechanical-engineering` and `control-systems` the same way if you need them. Installing a domain plugin also
installs its two declared dependencies. A marketplace read from GitHub was not tested; the verified route used a
local directory.

## Route B: the macOS package

1. Extract `ai-engineering-studio-v0.1.0-macos-arm64.zip` to a folder you will keep. The marketplace is read from
   that folder in place; do not delete it while the plugins are installed.
2. Open a terminal in the extracted folder. Run with `--dry-run` first, which prints every change without making it:

   ```
   sh platform/macos/install/aes-install.sh --modules electronics,control --dry-run
   sh platform/macos/install/aes-install.sh --modules electronics,control
   ```

### Installer options

| Option | Meaning |
|---|---|
| `--modules` | Any of `mechanical,electronics,control,verification`, or `all`, or `none`. `engineering-orchestrator` is always installed. Without `--modules` the script asks one question per module (it stops if there is no terminal) |
| `--scope user` (default) | Enable the plugins for every project |
| `--scope project --project-dir DIR` | Write `enabledPlugins` into `DIR/.claude/settings.json` so only that project uses them. The marketplace itself is registered at user level in both cases |
| `--dry-run` | Print every change without making it |
| `--yes` | Skip the confirmation |
| `--require-deps` | Turn a missing optional tool (LTspice, MATLAB, Parallels, Codex) into an error |
| `--validate` | Run `claude plugin validate --strict` on the package first |
| `--replace-marketplace` | Re-point an existing `ai-engineering-studio` registration to the current folder |
| `--source` | Package root, when running the script from elsewhere |

The script is idempotent and honours `CLAUDE_CONFIG_DIR`. To try it without touching your normal setup, run it
with a throwaway configuration directory, for example `CLAUDE_CONFIG_DIR=/path/to/scratch sh ...`. Exit codes:
0 ok, 1 failure, 2 usage, 3 claude CLI not found, 4 claude CLI too old, 5 package problem, 6 missing dependency
(`--require-deps`), 7 an install step failed.

## Check the installation

Start a new `claude` session, then run the read-only doctor:

```
sh platform/macos/diagnostics/aes-doctor.sh
```

Each line is `FOUND`, `MISSING`, `UNVERIFIED` or `INFO`. `UNVERIFIED` means the script cannot check the item (for
example a CAD application inside a VM, or whether an MCP server starts). You can also start
`claude --agent engineering-orchestrator:orchestrator` and ask it to run `doctor`; it prints the commands for you
to run because it has no shell tool. Of the doctor skill's macOS commands, the version, `plugin list`,
`plugin marketplace list`, existence and listing commands were run by hand once. The skill itself ran once without a shell and told the user to run the platform doctor script; it did not run those commands.

## Connect engines (optional)

No MCP server is bundled and none is started or configured for you. Copy and edit a template from
`platform/macos/config-templates/` into your own project, following the `README.md` in that folder. The templates
are UNVERIFIED. Back up an existing `.mcp.json` first (`cp .mcp.json .mcp.json.backup`) and never paste a template
over an existing configuration.

| Template | Fixed server name | Notes |
|---|---|---|
| `ltspice.mcp.example.json` | `ltspice` | An LTspice MCP server that you install yourself (experimental, unverified) |
| `matlab.mcp.example.json` | `matlab` | The MATLAB MCP server installed from MathWorks; keep `--disable-telemetry=true`; single-user use |
| `cad.mcp.example.json` | `cad` | A slot for a launcher command that you provide (see next section) |

Options: put the entry in a project `.mcp.json` (it shows "Pending approval" until you approve it), or use
`claude mcp add-json --scope local ltspice '{"command":"/your/absolute/path/to/server","args":[]}'`, and
`claude mcp remove ltspice --scope local` to undo. A working directory cannot be set with `cwd` or `workdir`;
pass it as an argument or environment variable.

### CAD on an Apple Silicon Mac

Some CAD applications run only on Windows. On an Apple Silicon Mac that can mean a Windows 11 ARM virtual machine
that you set up yourself, under your own licences. The `cad` template is only a slot for a launcher command that
you write or obtain; how that launcher reaches your own CAD MCP server is not provided, tested or supported
here. CAD execution through MCP is **UNVERIFIED**, and none of it is needed for the mechanical planning,
calculation and review workflow. A Windows 11 ARM VM is not native Windows x64.

## Uninstall

```
sh platform/macos/uninstall/aes-uninstall.sh --dry-run
sh platform/macos/uninstall/aes-uninstall.sh
```

It removes only plugins installed from the `ai-engineering-studio` marketplace at the chosen scope (orchestrator
last) and, for a full user-scope removal, the marketplace registration if nothing of ours remains installed.
`--modules LIST` removes only those modules; for project scope use `--scope project --project-dir DIR`. It never
touches your project files, your `.mcp.json` or servers you registered yourself.

## Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| `claude command was not found` (exit 3) | Install Claude Code and open a new terminal |
| `older than the minimum` (exit 4) | Update Claude Code (`claude update`, or reinstall) |
| `no .claude-plugin/marketplace.json` (exit 5) | Run the script from an extracted package, or pass `--source` with the package root |
| `plugin ... is missing from the package` (exit 5) | The archive is incomplete; extract it again |
| Plugins not visible in a session | Start a new session; run the doctor; check that the scope you installed is the one you are running in |
| `marketplace ... registered from a different folder` | Use `--replace-marketplace` if you moved the package folder |
| Installed plugins stopped loading after deleting the folder | The marketplace is read in place; extract again and re-run with `--replace-marketplace` |
| An MCP entry is "Pending approval" | Expected: approve it yourself in your project |
| Doctor says `.mcp.json still contains <PLACEHOLDER>` | Replace every placeholder in the entry you copied |

## Statements that apply on every platform

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Product names are used only to describe compatibility; no affiliation or endorsement is implied.

## Compatibility matrix

See [platform/macos/COMPATIBILITY.md](../platform/macos/COMPATIBILITY.md) for what was and was not tested on macOS, and [platform/macos/README.md](../platform/macos/README.md) for the installer options.
