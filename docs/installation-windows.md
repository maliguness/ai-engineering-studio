# Installation on Windows (native x64)

> **NOT TESTED.** Nothing on this page was run on Windows. The PowerShell scripts were written and reviewed by
> hand only (static review). Runtime compatibility is **UNVERIFIED**. Treat every step below as a procedure you
> follow at your own risk, start with the dry-run option, and report problems so the status can be updated.
> Behaviour of the plugins was verified on Claude Code 2.1.334 on macOS only.

This guide covers the Windows x64 package, `ai-engineering-studio-v0.1.0-windows-x64.zip`. The macOS package is
separate; see [installation-macos.md](installation-macos.md).

## Supported target

| Item | Status |
|---|---|
| Windows 10 or 11 on x64, Windows PowerShell 5.1 or PowerShell 7+ | Intended target; NOT TESTED |
| Windows 11 on ARM, including a Windows 11 ARM virtual machine on a Mac (for example under Parallels) | Not native Windows x64; untested and not a supported target of this package |
| Paths with spaces or very long paths | Not tested; extract to a short path such as `C:\aes` |

## Requirements

| Item | Needed for | Notes |
|---|---|---|
| Claude Code 2.1.334 or newer | everything | The installer refuses older versions. Behaviour was verified on 2.1.334 (macOS) only |
| Python (`python3`, `python` or `py`) | plugin helper scripts and the mechanical calculation scripts | Minimum version not yet determined; the doctor prints what it finds |
| LTspice | electronics, simulation | Optional; planning and review work without it. Your own installation |
| MATLAB, Simulink | control-systems, analysis and model work | Optional; your own MathWorks licence |
| A CAD application of your own | optional external tool for your own CAD MCP server | Optional; your own licence; the CAD route is UNVERIFIED |
| Codex CLI | independent review | Optional; without it reviews are reported as NOT PERFORMED |
| Perplexity MCP server | research skill | Optional; you install it yourself |

None of the optional software is included in this repository. See
[external-dependencies.md](external-dependencies.md).

## Route A: marketplace commands

If you install from a fork or mirror, replace `maliguness` with the owner shown where you got this project.

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install engineering-orchestrator@ai-engineering-studio
claude plugin install engineering-verification@ai-engineering-studio
claude plugin install electronics-engineering@ai-engineering-studio
```

Add `mechanical-engineering` and `control-systems` the same way if you need them. Domain plugins declare the
orchestrator and verification plugins as dependencies. Marketplace add from GitHub and every Windows command here
are untested.

## Route B: the Windows package

1. Extract `ai-engineering-studio-v0.1.0-windows-x64.zip` to a folder you will keep. The marketplace is read from
   that folder in place; do not delete or move it while the plugins are installed.
2. If Windows marked the extracted files as downloaded from the internet, you may need to unblock them yourself:

   ```
   Get-ChildItem -Recurse <extracted folder> | Unblock-File
   ```

   The scripts never do this for you.
3. Open PowerShell in the extracted folder. Run first with `-DryRun`, which prints every change without making it:

   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\install\aes-install.ps1 -Modules electronics,control -DryRun
   powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\install\aes-install.ps1 -Modules electronics,control
   ```

### Execution policy

The scripts never change the execution policy. `-ExecutionPolicy Bypass` on the command line applies to that
single PowerShell process only and nothing is saved. If your organisation forbids this, ask your administrator;
do not change a machine-wide policy just for these scripts.

### Installer options

| Option | Meaning |
|---|---|
| `-Modules` | Any of `mechanical,electronics,control,verification`, or `all`, or `none`. `engineering-orchestrator` is always installed. Without `-Modules` the script asks one question per module (it stops if there is no interactive console) |
| `-Scope user` (default) | Enable the plugins for every project |
| `-Scope project -ProjectDir DIR` | Write `enabledPlugins` into `DIR\.claude\settings.json`. The marketplace itself is registered at user level in both cases |
| `-DryRun` | Print every change without making it |
| `-Yes` | Skip the confirmation |
| `-RequireDeps` | Turn a missing optional tool into an error |
| `-Validate` | Run `claude plugin validate --strict` on the package first |
| `-ReplaceMarketplace` | Re-point an existing `ai-engineering-studio` registration to the current folder |
| `-Source` | Package root, when running the script from elsewhere |

The script is idempotent and honours `CLAUDE_CONFIG_DIR`. Exit codes: 0 ok, 1 failure, 2 usage, 3 claude CLI not
found, 4 claude CLI too old, 5 package problem, 6 missing dependency (`-RequireDeps`), 7 an install step failed.

## Check the installation

Start a new `claude` session, then run the read-only doctor:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\diagnostics\aes-doctor.ps1
```

Each line is `FOUND`, `MISSING`, `UNVERIFIED` or `INFO`. `UNVERIFIED` means the script cannot check the item.
Inside a session you can also start with `claude --agent engineering-orchestrator:orchestrator` and ask it to run
`doctor`; the PowerShell forms of those commands are UNVERIFIED.

## Connect engines (optional)

No MCP server is bundled and none is started or configured for you. Copy and edit a template from
`platform\windows\config-templates\` into your own project, as described in the `README.md` in that folder. Back
up an existing `.mcp.json` first. Server names are fixed: `cad`, `ltspice`, `matlab`.

Windows notes from the templates guide:

- Backslashes in a JSON string must be doubled (`C:\\Tools\\server.exe`) or replaced by forward slashes.
- The `claude mcp add --scope local ltspice -- C:\Tools\your-ltspice-server.exe` form avoids JSON quoting
  problems in Windows PowerShell 5.1. It has not been tested.
- A working directory cannot be set with `cwd` or `workdir`; pass it as an argument or environment variable.
- A new project-level server is "Pending approval" until you approve it.

## Uninstall

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\uninstall\aes-uninstall.ps1 -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File .\platform\windows\uninstall\aes-uninstall.ps1
```

It removes only plugins installed from the `ai-engineering-studio` marketplace at the chosen scope (orchestrator
last) and, for a full user-scope removal, the marketplace registration if nothing of ours remains installed.
`-Modules LIST` removes only those modules; for project scope use `-Scope project -ProjectDir DIR`. It never
touches your project files, your `.mcp.json` or servers you registered yourself.

## Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| "running scripts is disabled on this system" | Use the `-ExecutionPolicy Bypass` command line above (process only), or ask your administrator |
| "is not digitally signed" or a security warning | Unblock the extracted files yourself (step 2 above) |
| `claude command was not found` (exit 3) | Install Claude Code and open a new PowerShell window |
| `older than the minimum` (exit 4) | Update Claude Code |
| `no .claude-plugin\marketplace.json` (exit 5) | Run the script from an extracted package, or pass `-Source` with the package root |
| `marketplace ... registered from a different folder` | Use `-ReplaceMarketplace` if you moved the package folder |
| Plugins stopped loading after deleting the folder | The marketplace is read in place; extract again and re-run with `-ReplaceMarketplace` |
| Anything else | Not tested on Windows; run the doctor and compare with the macOS behaviour described in [installation-macos.md](installation-macos.md) |

## Statements that apply on every platform

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Product names are used only to describe compatibility; no affiliation or endorsement is implied.

## Compatibility matrix

See [platform/windows/COMPATIBILITY.md](../platform/windows/COMPATIBILITY.md). Every Windows runtime cell is NOT TESTED. See [platform/windows/README.md](../platform/windows/README.md) for the installer options.
