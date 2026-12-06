# Compatibility and acceptance matrix - Windows (native x64)

**NOT TESTED on a native Windows x64 machine.** No PowerShell script in this package has ever been run. Every cell
that would need a run is `NOT TESTED`.

Every cell below is `PASS`, `FAIL` or `NOT TESTED`. The only `PASS` entries are static checks that do not execute
the scripts (text lint and a PowerShell 7.7.0 parse check run on macOS).

## What this matrix does and does not show

- The Windows scripts were written and reviewed by hand. On 2026-12-06 all four `.ps1` files were parse-checked
  (syntax only, nothing executed) with portable PowerShell 7.7.0 running on macOS (`work/tools/check_ps1.sh`).
  A parse check on macOS is not a Windows run and says nothing about Windows PowerShell 5.1 behaviour.
- A Windows 11 ARM virtual machine under Parallels is not a native Windows x64 machine. It was not used. Results from
  the macOS package do not carry over to Windows.
- The behaviour of the Claude Code plugin commands that the scripts call (`claude plugin marketplace add`,
  `claude plugin install`, `claude plugin list --json`) was observed on macOS with Claude Code 2.1.334 only.
  Output formats on Windows, path formats in the JSON listings and the way a `.cmd` or `.ps1` shim of the CLI is
  started from PowerShell are unverified.
- The matrix is a skeleton for the release owner: run every row on a native Windows x64 machine (Windows PowerShell
  5.1 and PowerShell 7) and replace the evidence column.

## Matrix

| Area | Check | Result | Evidence and scope |
|---|---|---|---|
| Installation | all five plugins, user scope | NOT TESTED | |
| Installation | project scope | NOT TESTED | |
| Installation | re-run is idempotent | NOT TESTED | |
| Installation | dry run changes nothing | NOT TESTED | |
| Installation | declared dependencies are added to the plan | NOT TESTED | |
| Installation | clean machine / fresh user account | NOT TESTED | |
| Installation | Windows on ARM | NOT TESTED | different target; not covered by this package |
| Agent and skill discovery | manifests validate (`claude plugin validate --strict`) | NOT TESTED | the manifests are shared with macOS, where this passed; not run on Windows |
| Agent and skill discovery | agents and skills visible in a live session | NOT TESTED | |
| Dependency detection | LTspice (per-user and Program Files locations) | NOT TESTED | install locations are taken from documentation, not observed |
| Dependency detection | MATLAB (`Program Files\MATLAB`, `matlab` on PATH) | NOT TESTED | |
| Dependency detection | SolidWorks (Program Files, registry), mechanical module only | NOT TESTED | read-only checks; detection logic unverified |
| Dependency detection | Python (`python3`, `python`, `py`) | NOT TESTED | the Microsoft Store alias stub is rejected by checking the version output; unverified |
| Dependency detection | Codex CLI (optional) | NOT TESTED | |
| MCP configuration | templates are valid JSON with placeholders only | PASS | static check by `work/tools/plugin_lint.py` (does not need Windows) |
| MCP configuration | a template merged into a project works with a real server | NOT TESTED | no server is bundled; UNVERIFIED |
| MCP configuration | `claude mcp add` form in the template README | NOT TESTED | |
| Paths | folder names with spaces, long paths, non-ASCII names | NOT TESTED | |
| Paths | path comparison of the marketplace and project locations | NOT TESTED | separators and case are normalised in code; unverified |
| Scripts | PowerShell parse check, PowerShell 7.7.0 on macOS | PASS | syntax only; nothing executed; not a Windows run |
| Scripts | PowerShell parse check, Windows PowerShell 5.1 | NOT TESTED | |
| Scripts | static lint: status label present, no execution-policy change outside `-Scope Process`, no downloads, no PowerShell 7-only operators, ASCII only | PASS | `work/tools/plugin_lint.py`; this is a text check, not a parse |
| Scripts | execution policy handling | NOT TESTED | the scripts never change it; `-ExecutionPolicy Bypass` on the command line is documented as process-only |
| Error handling | claude CLI missing, too old, bad modules, bad package, failing step | NOT TESTED | the exit codes mirror the macOS scripts, where they were tested |
| Optional modules | install without the mechanical module | NOT TESTED | |
| Uninstall | removal, dependency guard, project scope, marketplace handling | NOT TESTED | |
| Security scan | release scan of these files | NOT TESTED | belongs to the release owner and runs on the built archives |
| Other Claude Code versions | any version | NOT TESTED | |

## Manual review checklist (what the author could check without running anything)

- ASCII-only source (no byte-order-mark needed for Windows PowerShell 5.1).
- No PowerShell 7-only syntax (`??`, `?.`, ternary, `&&`, `||`); `Join-Path` is used with two arguments only.
- Native `claude` calls use `& $exe @args`; their output is never mixed into function return values.
- Strict mode is on; every property read of parsed JSON is guarded.
- No script changes the execution policy, downloads code, or writes outside the plugin configuration and the chosen
  project's `.claude\settings.json` (through the CLI).
