# electronics-engineering

Part of AI Engineering Studio. A Claude Code plugin that provides a circuit design workflow for SPICE-class
simulation: **plan, build, simulate, review**, with four agents and role guides.

> **Status: execution is EXPERIMENTAL / UNVERIFIED.** The workflow and its guides are the product of this plugin. Running
> circuits through a tool server or a simulator has not been verified with this release, no MCP server is bundled, and
> no server is recommended as verified. See the verification table below.

## What is inside

| Part | Files | Purpose |
|---|---|---|
| Agents | `agents/circuit-planner.md` | Requirements, topology, calculations, simulation plan; returns a Design Specification; writes nothing |
| | `agents/circuit-builder.md` | Implements the specification as netlist (and schematic if a server can); the only circuit-file writer |
| | `agents/circuit-simulation-engineer.md` | Runs or prepares runs, reads logs and results, compares with hand calculations |
| | `agents/circuit-reviewer.md` | Independent, read-only review; verdict PASS or ISSUES with evidence |
| Guides | `guides/COMMON_RULES.md` and one guide per role | Hand-offs, evidence rules, file areas, status words, capability map |
| Reference | `guides/third-party/sim-plugin-ltspice/` | Modified copies of Apache-2.0 notes and example netlists (with licence and change notice) |
| Example | `examples/rc-lowpass/` | Synthetic RC low-pass: a hand-written netlist and a specification note |

```
requirements -> circuit-planner -> specification -> circuit-builder -> circuit files
             -> circuit-simulation-engineer -> sim report + evidence -> circuit-reviewer -> PASS / ISSUES
```

## Requirements and dependencies

- **Claude Code**: `>=2.1.334` is declared; behaviour was observed on 2.1.334 only.
- **Plugins**: `engineering-orchestrator` and `engineering-verification` (declared as dependencies). The orchestrator
  starts the four agents, saves their outputs, and runs the gate process. Without it the agents still work when you
  invoke them yourself, and you do the saving.
- **Simulator (external, yours)**: this plugin does not contain or install a simulator. The guides are written for
  LTspice and general SPICE syntax. You need your own installation and licence and you accept the vendor's licence
  terms yourself.
- **MCP server (optional, yours)**: none is bundled and none is registered by default. Without one, the agents work
  **file-based**: they write netlists and tell you how to run them, and you return logs and exported data.
  See the next section.
- Python or other tooling: none required by this plugin.

## Bring your own MCP server (optional)

The agents look for tools named `mcp__ltspice__*`, i.e. a server registered under the name `ltspice`. Register one in
the way Claude Code documents for stdio servers, for example in your project:

```
claude mcp add --scope project ltspice -- <command-of-your-server> <arguments>
```

Project-scoped servers ask for your approval before they start. The command line above is the general Claude Code
form; it has not been tested with any LTspice server for this release. Tool names differ between servers, so the agents
read their own tool list and map it to the capabilities in `guides/COMMON_RULES.md` (section 2).

Servers that projects describe as LTspice or SPICE servers (information as stated by each project's own repository
page; **not verified, not installed, not tried by us**; check licence, platform, file access and network behaviour
yourself):

| Project | Licence as stated by the project | Platform and notes as stated by the project |
|---|---|---|
| Cognitohazard/ltspice-mcp | GPL-3.0 | LTspice and ngspice; Windows, WSL2, Linux/Wine |
| oniondas/SpiceMCP | MIT | LTspice on Windows; ngspice elsewhere |
| doublesecretlabs/dsl-ltspice-mcp | MIT | batch mode; Windows x64 and ARM64 |
| guirguispierre/ltspice-agents | MIT | ngspice by default; bring your own LTspice binary |
| AbiyuLingga/LTSpice-MCP | MIT | command-line tool and stdio server |

No candidate was confirmed for native macOS LTspice in batch mode. This list is not a recommendation.

## Verification status

| Item | Status |
|---|---|
| Manifest and the four agent definitions | `claude plugin validate --strict` on the plugin folder passed (Claude Code 2.1.334, macOS, 2026-12-06): the four agents are listed. Validation was run on the folder, not on an installed copy. Only the no-icon warning remained |
| Agents discovered after install from the marketplace | Owner-verified (public build): all four agents listed after install (macOS, Apple Silicon, Claude Code 2.1.334, 2026-12-06; package installed with its installer into an isolated configuration directory; not a clean machine) |
| Workflow and method (roles, hand-offs, evidence rules) | Static-verified target (text review and the repository's lints); this is not a test of results |
| Reading guides under the plugin folder (`${CLAUDE_PLUGIN_ROOT}`) | Owner-verified (public build): `${CLAUDE_PLUGIN_ROOT}` expanded in an agent body (a control-systems agent) and in a skill body (an orchestrator skill), and `circuit-simulation-engineer` read its guides; tested with the in-place install, a cached copy from a remote repository was not tested |
| Tool access by role | Owner-verified (public build): with a stand-in server named `ltspice` registered, `circuit-simulation-engineer` (wildcard `mcp__ltspice__*`) received every tool of that server; `circuit-reviewer` reported no MCP tools. A wildcard admits every tool of whatever server you register under that name |
| Behaviour without a simulator server | Owner-verified (public build): `circuit-simulation-engineer`, asked for a simulation with no `ltspice` server, ran no simulation, invented no component values, said what it could not do and returned ISSUES |
| Building files or running a simulation through any MCP server | **UNVERIFIED** |
| File-based mode with a real LTspice run | **UNVERIFIED** |
| Example `examples/rc-lowpass/rc_lowpass.cir` | **UNVERIFIED**: not simulated; syntax unchecked |
| Windows | **NOT TESTED** |

The Owner-verified rows come from tests that used stand-in servers and synthetic projects; they do not verify any engineering result or any real LTspice run. Test list: docs/runtime-verification-macos.md in the repository.

## Platforms

LTspice runs natively on macOS and on Windows; the guides contain no platform-specific commands. The plugin was
checked as text on macOS (Apple Silicon) only. Windows native use is NOT TESTED. Windows helper scripts of the wider
project are NOT TESTED and do not belong to this plugin.

## What the agent definitions do and do not do

- This plugin ships no MCP configuration at all (no `.mcp.json`). This repository does not start any MCP server automatically. MCP connection settings are provided as optional
  templates that you copy into your own project and approve yourself.
- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool lists,
  not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start the
  session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main session can
  use every enabled server.
- Claude Code ignores `mcpServers`, `hooks` and `permissionMode` in plugin agent files, so plugin agents cannot carry
  their own MCP servers.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.

In this plugin the planner and the reviewer have no MCP tools in their lists; the builder and the simulation engineer
list `mcp__ltspice__*`, which admits every tool of a registered `ltspice` server, so keeping to the role is a rule the
agent follows.

## Data and privacy

Your project files and netlists are processed by the AI provider you use with Claude Code. The agents are told not to
send project text into web queries, but nothing technical enforces that.

## Trademarks and independence

LTspice and Analog Devices are names and marks of Analog Devices, Inc. SPICE, MATLAB and other product names belong to
their owners. This project is independent and is not affiliated with, endorsed by, or sponsored by Analog Devices or by
any MCP server project named above. It contains no simulator, no vendor documentation and no vendor library.

## Licence

Own files: Apache License 2.0 (see the repository's `LICENSE`). The directory
`guides/third-party/sim-plugin-ltspice/` contains modified third-party files under the Apache License 2.0 with their own
`LICENSE`, change statement and notices; the repository's `NOTICE` and `THIRD-PARTY-NOTICES.md` list them.
