# AI Engineering Studio - Windows (native x64)

**NOT TESTED on a native Windows x64 machine.** These scripts were written and reviewed by hand only; they were
never run on Windows. Treat every Windows statement below as unverified. Results are tracked in
[`COMPATIBILITY.md`](COMPATIBILITY.md). The macOS package (`platform/macos`) is separate.

This package registers the repository as a Claude Code marketplace named `ai-engineering-studio` and installs
the plugins you choose. It does not start or configure any MCP server (see
[`config-templates/README.md`](config-templates/README.md)). No virtualization software is involved.

## Requirements

| Item | Needed for | Notes |
|---|---|---|
| Windows 10/11 on x64, Windows PowerShell 5.1 or PowerShell 7+ | everything | Windows on ARM is a different target and is untested |
| Claude Code 2.1.334 or newer | everything | the installer refuses older versions; behaviour was verified on 2.1.334 (macOS) only |
| Python (`python3`, `python` or `py`) | plugin helper scripts and hooks | minimum version not yet determined; the doctor prints what it finds |
| LTspice | electronics module, simulation | optional |
| MATLAB | control module, analysis | optional; your own MathWorks licence |
| A CAD application of your own | optional external tool for your own CAD MCP server | optional; your own licence; the CAD route is unverified |
| Codex CLI | verification module | optional; without it the plugin states "independent review NOT performed" |
| Perplexity MCP server | orchestrator research skill | optional; you install it yourself |

## Install

1. Extract the Windows archive (`ai-engineering-studio-<version>-windows-x64.zip`) to a folder you will keep:
   the marketplace is read from that folder, so do not delete it while the plugins are installed.
2. If Windows marked the extracted files as downloaded from the internet, you may need to unblock them yourself:
   `Get-ChildItem -Recurse <extracted folder> | Unblock-File`. The scripts never do this for you.
3. Open PowerShell in the extracted folder and run (first with `-DryRun`):

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\install\aes-install.ps1 -Modules electronics,control -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\install\aes-install.ps1 -Modules electronics,control
```

**Execution policy.** The scripts never change the execution policy. `-ExecutionPolicy Bypass` on the command line
applies to that single PowerShell process only (the same effect as `Set-ExecutionPolicy -Scope Process`) and
nothing is saved. If your organisation forbids this, ask your administrator; do not change a machine-wide policy
just for these scripts.

- `-Modules` takes any of `mechanical,electronics,control,verification`, or `all`, or `none`. The
  `engineering-orchestrator` plugin is always installed. Without `-Modules` the script asks one question per
  module (it stops if there is no interactive console).
- Declared plugin dependencies are installed too. Today every domain module depends on `engineering-verification`,
  so choosing any of `mechanical`, `electronics` or `control` also installs it. The plan lists these additions
  before anything is changed. The `Codex CLI` line of the dependency report then applies as well.
- `-Scope user` (default) enables the plugins for every project; `-Scope project -ProjectDir DIR` writes
  `enabledPlugins` into `DIR\.claude\settings.json`. In both cases the marketplace itself is registered at user level.
- `-DryRun` prints every change without making it. `-Yes` skips the confirmation. `-RequireDeps` turns a missing
  optional tool into an error. `-Validate` runs `claude plugin validate --strict` on the package first.
  `-ReplaceMarketplace` re-points an existing `ai-engineering-studio` registration to the current folder.
- The script is idempotent and honours `CLAUDE_CONFIG_DIR`.
- Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not found, 4 claude CLI too old, 5 package problem,
  6 missing dependency (`-RequireDeps`), 7 an install step failed.

4. Start a new `claude` session and check:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\diagnostics\aes-doctor.ps1
```

The doctor is read-only. Each line is `FOUND`, `MISSING`, `UNVERIFIED` (or `INFO`).

## Connect engines (optional)

Copy and edit a template from `config-templates\` as described in [`config-templates/README.md`](config-templates/README.md).
Back up your existing `.mcp.json` first; nothing is overwritten automatically.

## Uninstall

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\uninstall\aes-uninstall.ps1 -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\uninstall\aes-uninstall.ps1
```

Removes only plugins installed from the `ai-engineering-studio` marketplace at the chosen scope (orchestrator
last) and, for a full user-scope removal, the marketplace registration if nothing of ours remains installed.
`-Modules LIST` removes only those modules. A plugin that another installed plugin of ours still depends on
(for example `engineering-verification`) is kept and reported; `-Force` removes it anyway. For project scope use
`-Scope project -ProjectDir DIR`.
It never touches your project files, your `.mcp.json` or servers you registered yourself.

## Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| "running scripts is disabled on this system" | Use the `-ExecutionPolicy Bypass` command line above (process only), or ask your administrator. |
| "is not digitally signed" or a security warning | Unblock the extracted files yourself (step 2). |
| `claude command was not found` (exit 3) | Install Claude Code, open a new PowerShell window. |
| `older than the minimum` (exit 4) | Update Claude Code. |
| `no .claude-plugin\marketplace.json` (exit 5) | Run the script from an extracted package, or pass `-Source` with the package root. |
| `marketplace ... registered from a different folder` | Use `-ReplaceMarketplace` if you moved the package folder. |
| Plugins stopped loading after deleting the folder | The marketplace is read in place from the extracted folder; extract again and re-run with `-ReplaceMarketplace`. |
| Paths with spaces or very long paths | Not tested; extract to a short path such as `C:\aes`. |

## Notes on what the scripts do and do not do

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Third-party product names (LTspice, MATLAB, Simulink, Codex, Perplexity) are used only to describe
  compatibility; no affiliation or endorsement is implied. No product, licence or MCP server of those vendors is
  included here.
