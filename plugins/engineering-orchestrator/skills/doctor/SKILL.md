---
name: doctor
description: Read-only check of what is installed for these engineering plugins (Claude Code version, plugins, optional engines, Codex CLI, MCP template files) with commands for macOS and Windows PowerShell. Use when the user asks whether their setup is complete, or after a MISSING PLUGIN or MISSING DEPENDENCY message.
---

# Doctor

Purpose: tell the user what is present, what is missing and what the consequence is. The doctor never installs, edits settings, starts engines or contacts a service.

## Rules
1. Read-only. Run only the commands listed here or equivalents that only read state. Never use install, update, delete, `mcp add`, `mcp list`, or anything that starts a configured MCP server.
   - Why not `claude mcp list`: it connects to every configured server to check health, which can start engines and consume licence seats. Read the project's `.mcp.json` file instead.
2. If you have a shell tool, run the commands for the user's platform. If you do not have one (the orchestrator agent does not), print the commands and ask the user to run them, for example by typing them in the session prefixed with `!`, and to paste the output. Work from the pasted output only.
3. Do not assume where the installer put its files. Some installs provide diagnostics scripts under `platform/<os>/diagnostics` in the user's install directory. If the user tells you the path, you may read them; otherwise use the commands below.
4. Paths shown are common defaults and may differ. A command that finds nothing means "not found at the default location", not "not installed". Report it as NOT FOUND and ask.
5. The Windows commands were not tested by the authors of these plugins. Say so in the report.

## macOS (zsh or bash)
```
claude --version
claude plugin list
claude plugin marketplace list
python3 --version
command -v codex && codex --version
ls -d /Applications/LTspice.app
ls -d /Applications/MATLAB_*.app
command -v matlab
```
A CAD application that needs Windows runs in a Windows virtual machine; check inside that machine with the Windows commands. No CAD application is checked by name here.

## Windows (PowerShell)
```
claude --version
claude plugin list
claude plugin marketplace list
python --version
Get-Command codex -ErrorAction SilentlyContinue
Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\ADI\LTspice')
Get-ChildItem (Join-Path $env:ProgramFiles 'MATLAB') -ErrorAction SilentlyContinue
Get-Command matlab -ErrorAction SilentlyContinue
```
If `python` is not found, try `py --version`. Only the standard library is needed by these plugins; no packages are installed by the doctor.

## Project files to read (any platform)
- `.mcp.json` in the project root, if present: list the server names. Fixed names used by these plugins are `cad`, `ltspice` and `matlab`. Report which are defined. Do not print environment values, paths that contain a user name, or tokens; say "defined" or "not defined".
- `.claude/settings.json` and `.claude/settings.local.json`, if present: report only whether an `agent` key exists and the plugin enablement keys. Do not modify.
- The project folder against `engineering-orchestrator:artefact-contract`: which standard files exist.

## What to check and what a gap means
| Check | OK when | If missing |
|---|---|---|
| Claude Code version | at least 2.1.334 (the version these plugins were checked on) | older versions are untested; update through your normal Claude Code update route |
| `engineering-orchestrator` | listed and enabled | install as in `routing` |
| Domain plugins you need | `mechanical-engineering`, `electronics-engineering`, `control-systems` as required by the project | the matching domain steps are planning-only |
| `engineering-verification` | listed and enabled | G5 coordination and the report template are unavailable |
| Codex CLI | `codex --version` prints a version | independent review is NOT performed; see `engineering-verification` README |
| CAD, circuit simulator, MATLAB | found at default location or the user confirms | execution steps are planning-only and UNVERIFIED |
| `.mcp.json` entries | the server names needed by the project are defined | see the domain plugin's README for the template |
| Session started with `--agent` | the user says so, or the agent name is shown by the session | without it the main session is unrestricted |

## Report format
```
DOCTOR REPORT  <date>  platform: <macOS | Windows | other>  (Windows commands NOT TESTED)
| Item | Status (OK / NOT FOUND / UNKNOWN) | Evidence (command and short output) | Consequence |
Summary: <what works now, what is planning-only, what to do next, in priority order>
Nothing was installed or changed.
```
