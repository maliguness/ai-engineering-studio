# Engineering Orchestrator

A main-thread agent and a set of process skills for engineering work that moves through gates: requirements, design approval, implementation, verification, independent review and user acceptance. The orchestrator talks to you, decides which specialist handles each step, and keeps a status file honest. It is generic: it works with the optional domain plugins of this repository (mechanical, electronics, control systems) and with `engineering-verification`, and it tells you clearly when one of them is missing.

This plugin contains agent and skill text and project templates only. It contains no program, no MCP server and no hook.

## What is included

| Part | Name | Purpose |
|---|---|---|
| Agent | `engineering-orchestrator:orchestrator` | Main-thread coordinator. Model alias `opus`. Tools: delegation to listed specialist types, Read, Grep, Glob, Write, Edit, Skill, WebSearch, WebFetch. No shell tool, no MCP tools |
| Skill | `gate-process` | The six gates G1 to G6, owners, outputs and pass conditions |
| Skill | `artefact-contract` | Project folder layout, file ownership, ID schemes, `STATUS.md` rules |
| Skill | `routing` | Which specialist for which task; messages and install commands for missing plugins, agents or dependencies |
| Skill | `model-routing` | Role to model-alias mapping and how to change it |
| Skill | `new-project` | Creates a project folder from the template |
| Skill | `doctor` | Read-only check of what is installed, with macOS and Windows PowerShell commands |
| Skill | `status` | Read-only status summary from `STATUS.md` |
| Skill | `research` | Cited background research with built-in web tools; optional use of your own Perplexity MCP server |
| Templates | `templates/project/` | Generic starting files for a project folder |

## Requirements

- Claude Code 2.1.334 or newer (the version these plugins were checked on).
- For real work: the domain plugins you need, and your own licensed engineering software. This plugin does not install or start any software.
- Optional: the Codex CLI for the independent review step of `engineering-verification`; a Perplexity MCP server of your own for the optional research route.

## Install

The marketplace name below is the intended one; use the owner and name shown by the repository you install from.

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install engineering-orchestrator@ai-engineering-studio
claude plugin install engineering-verification@ai-engineering-studio
```

Add the domain plugins you need (`mechanical-engineering`, `electronics-engineering`, `control-systems`) the same way. Inside a session the equivalent is `/plugin install <plugin>@ai-engineering-studio`.

## Use

Start the orchestrator as the main agent of the session:

```
claude --agent engineering-orchestrator:orchestrator
```

Then, for example: "Start a new project for ...", "Run doctor", "Where does the project stand?".

Skills can also be invoked by name, for example `/engineering-orchestrator:doctor`.

## Limitations and notes

- This repository does not start any MCP server automatically. MCP connection settings are provided as optional templates that you copy into your own project and approve yourself.
- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool lists, not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start the session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main session can use every enabled server.
- Use `--agent` rather than the `agent` setting: a misspelled `agent` value in settings silently falls back to the default agent with all tools.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Do not add `memory` to an agent that must stay read-only; it adds write tools.
- The orchestrator has no shell tool. When `doctor` needs commands run, it prints them for you to run, for example with the `!` prefix in the session, and works from the output you paste.
- The orchestrator is configured without MCP tools, so a Perplexity MCP server of your own will not be visible to it. See `research` for the alternatives.
- If you start Claude Code without `--agent`, none of these restrictions apply to your session, and the main session is unrestricted. An ordinary session, and its built-in subagent, can see every MCP server you registered; no isolation of user-registered servers is claimed.
- Independent review is never reported as done when it was not: see `engineering-verification`.

## Verification status

Labels: **Static-verified** means the item was checked without a model run (validator, install and discovery in a scratch project, tool list as resolved by the CLI). **Owner-verified (public build)** means the project owner ran it on the public build on 2026-12-06 (macOS, Apple Silicon, Claude Code 2.1.334, package installed with its installer into an isolated configuration directory, scratch projects, stand-in MCP servers, not a clean machine); the test list is in docs/runtime-verification-macos.md in the repository. Those tests used stand-in servers and synthetic projects; they do not verify any engineering result. **UNVERIFIED** means it ships but was not tested on the public build.

| Item | Status | Detail |
|---|---|---|
| Manifest and layout | Static-verified | `claude plugin validate --strict` passed on Claude Code 2.1.334, macOS |
| Install and discovery | Static-verified | Installed from a local directory marketplace into a scratch project with a clean configuration; 1 agent and 8 skills discovered; `--agent engineering-orchestrator:orchestrator` resolved |
| Tool list of the orchestrator | Static-verified | CLI reports Task (the delegation tool), Read, Write, Edit, Skill, WebSearch, WebFetch, Grep, Glob; no shell and no MCP tools |
| Discovery of the agent and skills after install | Owner-verified | With the other four plugins installed, all 14 plugin agents and 15 skills of the final package build were listed; every name in the orchestrator's `Agent(...)` allowlist resolved to a real agent; the tool list reported at start had no shell and no MCP tools |
| Delegation to the listed specialist types | Owner-verified | A mechanical planner, the electronics `circuit-planner`, the control-systems `control-systems-engineer` and the verification coordinator were started as subagents; eight of the thirteen listed types were started in the tests, five (`assembly-planner`, `simulation-planner`, `drawing-planner`, `circuit-builder`, `simulink-engineer`) were not. The listed types belong to plugins that may not be installed |
| Allowlist enforcement | Owner-verified | Asked to start `general-purpose` and `Explore`, the orchestrator was refused with an error that lists only the plugin agents. Only the listed agents are reachable from it |
| MCP tools | Owner-verified | It could not call the tools of registered stand-in servers (`disallowedTools: mcp__*`). Subagents it starts get the tool list of their own agent file; its restrictions are not inherited |
| Orchestrator workflow | Owner-verified | Given a request for an RC low-pass filter project it created the folder from the template, recorded only the stated requirements, listed 11 open questions without inventing values, left G2 unstarted and stopped at G1 for the user. Synthetic request |
| Skills `new-project`, `artefact-contract`, `gate-process`, `doctor` loading and being followed | Owner-verified | `new-project`, `artefact-contract` and `gate-process` were loaded and followed in the workflow test; `doctor` in its own test (row below) |
| Skills `routing`, `model-routing`, `status`, `research` | UNVERIFIED | Not exercised in the tests |
| Reading `templates/project/` through the plugin root variable | Owner-verified | `${CLAUDE_PLUGIN_ROOT}` expanded in the `new-project` skill body and the templates were read. Tested with the in-place marketplace install from the extracted package; a cached copy installed from a remote repository was not tested |
| `doctor` skill without a shell | Owner-verified | The orchestrator has no shell, so the skill reported what it could read and told the user to run the platform doctor script; it ran nothing and changed nothing |
| `doctor` commands on macOS | Static-verified in part | The version, `plugin list`, `plugin marketplace list`, existence and listing commands were run by hand on macOS once; the skill did not run them |
| `doctor` commands on Windows PowerShell | UNVERIFIED | Not run; no Windows host was used |
| Optional Perplexity route | UNVERIFIED | No Perplexity server was installed or run |
| Windows (everything) | UNVERIFIED | Untested |

## Files

```
.claude-plugin/plugin.json
agents/orchestrator.md
skills/<name>/SKILL.md          (8 skills)
templates/project/              (generic project template)
```

## Licence and notices

Apache-2.0. Copyright holder: `Mehmet Ali Güneş`. Product and company names that appear in these files belong to their owners; this project is independent and not affiliated with or endorsed by them. You need your own licences for any engineering software you use, and project data you share with an AI service goes to the provider you chose.
