# AI Engineering Studio - macOS (Apple Silicon)

Status: **Owner-tested package scripts, not clean-machine verified.** The install, uninstall and doctor scripts were run
from the package in an isolated configuration directory, and the installer was used again to install the plugins for
the model-run tests of 2026-12-06 (stand-in servers, scratch projects). Test results are in
[`COMPATIBILITY.md`](COMPATIBILITY.md). Windows is a separate package (`platform/windows`) and is NOT TESTED.

This package registers the repository as a Claude Code marketplace named `ai-engineering-studio` and installs
the plugins you choose. It does not start or configure any MCP server (see
[`config-templates/README.md`](config-templates/README.md)).

## Requirements

| Item | Needed for | Notes |
|---|---|---|
| macOS on Apple Silicon (arm64), zsh or bash | everything | other architectures: untested |
| Claude Code 2.1.334 or newer | everything | the installer refuses older versions; behaviour was verified on 2.1.334 only |
| python3 | plugin helper scripts and hooks | minimum version not yet determined; the doctor prints the version it finds |
| LTspice (`/Applications/LTspice.app`) | electronics module, simulation | optional; planning and review work without it |
| MATLAB (`/Applications/MATLAB_*.app`) | control module, analysis | optional; your own MathWorks licence |
| A CAD application of your own, if it needs a Windows 11 ARM VM (for example under Parallels Desktop) | optional external tool for your own CAD MCP server | optional; only for the unverified CAD route; your own licences |
| Codex CLI | verification module | optional; without it the plugin states "independent review NOT performed" |
| Perplexity MCP server | orchestrator research skill | optional; you install it yourself |

A Windows 11 ARM virtual machine on Parallels is not a native Windows x64 machine, and a personal Mac setup does
not verify this package for other users.

## Install

1. Extract the macOS archive (`ai-engineering-studio-<version>-macos-arm64.zip`) to a folder you will keep:
   the marketplace is read from that folder, so do not delete it while the plugins are installed.
2. Open a terminal in the extracted folder and run:

```
sh platform/macos/install/aes-install.sh --modules electronics,control --dry-run
sh platform/macos/install/aes-install.sh --modules electronics,control
```

- `--modules` takes any of `mechanical,electronics,control,verification`, or `all`, or `none`. The
  `engineering-orchestrator` plugin is always installed. Without `--modules` the script asks one question per
  module (it stops if there is no terminal).
- Declared plugin dependencies are installed too. Today every domain module depends on `engineering-verification`,
  so choosing any of `mechanical`, `electronics` or `control` also installs it. The plan lists these additions
  before anything is changed. The `Codex CLI` line of the dependency report then applies as well.
- `--scope user` (default) enables the plugins for every project; `--scope project --project-dir DIR` writes
  `enabledPlugins` into `DIR/.claude/settings.json` so only that project uses them. In both cases the marketplace
  itself is registered at user level.
- `--dry-run` prints every change without making it. `--yes` skips the confirmation. `--require-deps` turns a
  missing optional tool (LTspice, MATLAB, Parallels, Codex) into an error. `--validate` runs
  `claude plugin validate --strict` on the package first. `--replace-marketplace` re-points an existing
  `ai-engineering-studio` registration to the current folder (use after moving or re-extracting the package).
- The script is idempotent: running it again skips what is installed.
- It honours `CLAUDE_CONFIG_DIR`. To try it without touching your normal setup, run it with a throwaway
  configuration directory, for example `CLAUDE_CONFIG_DIR=/path/to/scratch sh ...`.
- Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 4 claude CLI too old, 5 package problem,
  6 missing dependency (`--require-deps`), 7 an install step failed.

3. Start a new `claude` session and check:

```
sh platform/macos/diagnostics/aes-doctor.sh
```

The doctor is read-only. Each line is `FOUND`, `MISSING`, `UNVERIFIED` (or `INFO`). `UNVERIFIED` means the script
cannot check it (for example SolidWorks inside a VM, or whether an MCP server starts).

## Connect engines (optional)

Copy and edit a template from `config-templates/` as described in [`config-templates/README.md`](config-templates/README.md).
Back up your existing `.mcp.json` first; nothing is overwritten automatically.

## Uninstall

```
sh platform/macos/uninstall/aes-uninstall.sh --dry-run
sh platform/macos/uninstall/aes-uninstall.sh
```

Removes only plugins installed from the `ai-engineering-studio` marketplace at the chosen scope (orchestrator
last) and, for a full user-scope removal, the marketplace registration if nothing of ours remains installed.
`--modules LIST` removes only those modules. A plugin that another installed plugin of ours still depends on
(for example `engineering-verification`) is kept and reported; `--force` removes it anyway. For project scope use
`--scope project --project-dir DIR`.
It never touches your project files, your `.mcp.json` or servers you registered yourself.

## Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| `claude command was not found` (exit 3) | Install Claude Code, open a new terminal. |
| `older than the minimum` (exit 4) | Update Claude Code (`claude update`, or reinstall). |
| `no .claude-plugin/marketplace.json` (exit 5) | Run the script from an extracted package, or pass `--source` with the package root. |
| `plugin ... is missing from the package` (exit 5) | The archive is incomplete; extract it again. |
| Plugins not visible in a session | Start a new session; run the doctor; check that the scope you installed is the one you are running in. |
| `marketplace ... registered from a different folder` | Use `--replace-marketplace` if you moved the package folder. |
| Installed plugins stopped loading after deleting the folder | The marketplace is read in place from the extracted folder; extract again and re-run with `--replace-marketplace`. |
| An MCP entry is "Pending approval" | Expected: approve it yourself in your project. |
| Doctor says `.mcp.json still contains <PLACEHOLDER>` | Replace every placeholder in the entry you copied. |

## Notes on what the scripts do and do not do

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Third-party product names (LTspice, MATLAB, Simulink, Parallels, Codex, Perplexity) are used only to
  describe compatibility; no affiliation or endorsement is implied. No product, licence or MCP server of those
  vendors is included here.
