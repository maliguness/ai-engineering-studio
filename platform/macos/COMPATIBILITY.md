# Compatibility and acceptance matrix - macOS (Apple Silicon)

Status: **Owner-tested package scripts, not clean-machine verified.**

Every cell below is `PASS`, `FAIL` or `NOT TESTED`. A `PASS` is limited to the scope written next to it. Nothing here
is a statement about Windows (see `platform/windows/COMPATIBILITY.md`, where everything is `NOT TESTED`).

## What this matrix does and does not show

- The macOS scripts were run by their author on one personal Apple Silicon Mac, with Claude Code 2.1.334, using a
  throwaway configuration directory (`CLAUDE_CONFIG_DIR`), an empty home directory and a clean environment
  (`env -i`) so that no existing setup was changed. A personal setup, with other software already installed, does
  not verify the package for other users. A clean-machine run (new user account or fresh Mac) has NOT been done.
- A Windows 11 ARM virtual machine under Parallels is not a native Windows x64 machine. It was not used for any
  Windows result, and no Windows result exists.
- Plugin behaviour inside a live model session (agents, skills) was exercised separately on 2026-12-06 after
  installing with this installer into an isolated configuration; those results are in
  `docs/runtime-verification-macos.md` of the repository and used stand-in servers and synthetic projects. This
  matrix itself covers manifest-level checks, the CLI listings and the scripts.
- The matrix is a skeleton for the release owner: re-run the rows on a clean Mac and replace the evidence column.

## Test environment (as run)

| Item | Value |
|---|---|
| Date | 2026-12-06 |
| Claude Code | 2.1.334 (the only version tested) |
| Architecture | arm64, macOS (personal Mac) |
| Shells used to start the scripts | `sh`, `bash`, `zsh`, `dash` |
| Marketplace source | the extracted repository tree, and a copy of it in a folder whose name contains spaces |
| External tools on the test machine | LTspice, MATLAB and Parallels Desktop were present; Codex CLI was absent |

## Matrix

| Area | Check | Result | Evidence and scope |
|---|---|---|---|
| Installation | all five plugins, user scope, real repository tree | PASS | `claude plugin list` shows five plugins enabled in the isolated configuration; exit 0 |
| Installation | project scope (`--scope project --project-dir`) | PASS | `enabledPlugins` written to the target project only; the package folder is refused as a target (exit 2) |
| Installation | re-run is idempotent | PASS | second run installs nothing and reports "already installed" |
| Installation | dry run changes nothing | PASS | configuration and project unchanged; the planned `claude` commands are printed |
| Installation | declared dependencies | PASS | selecting one domain module also installs `engineering-verification`; plan lists it first |
| Installation | clean machine / fresh user account | NOT TESTED | no clean Mac available |
| Installation | Intel Macs | NOT TESTED | |
| Agent and skill discovery | manifests validate (`claude plugin validate --strict`, marketplace and five plugins) | PASS | run by `--validate` of the installer and by `work/tools/plugin_lint.py --validate`, exit 0 |
| Agent and skill discovery | agents and skills visible in a live session | PASS | all 14 agents and 15 skills of the final package build listed after the installer ran (2026-12-06, isolated configuration, not a clean machine); see `docs/runtime-verification-macos.md` |
| Dependency detection | LTspice, MATLAB, Parallels, python3 present on the test Mac | PASS | doctor and installer report FOUND |
| Dependency detection | missing tool reported (Codex CLI absent) | PASS | reported MISSING with the consequence; `--require-deps` exits 6 before any change |
| Dependency detection | LTspice, MATLAB or Parallels absent | NOT TESTED | all three were installed on the test machine |
| Dependency detection | SolidWorks inside a Windows VM, VM name, Windows 11 ARM guest | NOT TESTED | the scripts report UNVERIFIED and do not query a VM |
| MCP configuration | templates are valid JSON with placeholders only | PASS | checked by `plugin_lint.py` |
| MCP configuration | a template merged into a project works with a real server | NOT TESTED | no server is bundled; UNVERIFIED |
| MCP configuration | scripts never write MCP settings | PASS | project `.mcp.json` unchanged after install, doctor and uninstall (automated test) |
| Paths | folder names with spaces (package and project) | PASS | install, doctor and uninstall run from such folders |
| Paths | very long paths, non-ASCII folder names, network volumes | NOT TESTED | |
| Scripts | syntax: `sh -n`, `bash -n`, `dash -n`, `zsh -n` | PASS | all four scripts |
| Scripts | `shellcheck` | NOT TESTED | shellcheck was not installed on the test machine |
| Scripts | started as `sh`, `bash`, `zsh`, `dash` | PASS | dry-run plan identical in all four |
| Error handling | claude CLI missing | PASS | exit 3 with instructions |
| Error handling | claude CLI older than 2.1.334 | PASS | exit 4 (tested with a stand-in CLI reporting a lower version) |
| Error handling | invalid module or scope, no terminal and no `--modules` | PASS | exit 2, nothing changed |
| Error handling | package folder or plugin missing | PASS | exit 5, nothing changed |
| Error handling | an install step fails | PASS | exit 7; re-running completes the rest (stand-in CLI) |
| Optional modules | install without the mechanical module | PASS | no Parallels check and no mechanical plugin installed |
| Uninstall | removes only plugins of this marketplace, orchestrator last | PASS | other marketplaces' plugins untouched (stand-in CLI) and real CLI |
| Uninstall | keeps a plugin that another installed plugin depends on | PASS | reported; `--force` removes it |
| Uninstall | project scope is per project; marketplace kept while still in use | PASS | |
| Uninstall | project files and `.mcp.json` untouched | PASS | automated test |
| Uninstall | complete removal leaves no trace in a clean configuration | NOT TESTED | the isolated configuration directory keeps its own bookkeeping files |
| Security scan | release scan of these files (allowlist, personal identifiers, Turkish residue, secrets) | NOT TESTED | the release scan belongs to the release owner and runs on the built archives |
| Security scan | scripts contain no downloads, no `sudo`, no pipe-to-shell | PASS | checked by `plugin_lint.py` |
| Other Claude Code versions | any version other than 2.1.334 | NOT TESTED | |

## Re-running the checks

```
sh platform/macos/install/aes-install.sh --modules all --dry-run --validate
sh platform/macos/diagnostics/aes-doctor.sh --modules all
```

For a repeatable test that does not touch your normal setup, start the scripts with a scratch `CLAUDE_CONFIG_DIR`
and an empty `HOME`, for example `env -i HOME=/path/to/empty CLAUDE_CONFIG_DIR=/path/to/scratch PATH=... sh ...`.
