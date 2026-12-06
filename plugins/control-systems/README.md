# control-systems

Agents and guides for control-systems work, numerical computing and block-diagram modelling with a MATLAB and Simulink
installation that you provide. Part of the AI Engineering Studio marketplace.

The plugin contains three agents, three guides and one synthetic example. It does not contain, download or install any
MathWorks software, skill, toolkit or MCP server, and it does not relicense MathWorks material.

## Install

```text
claude plugin install control-systems@<MARKETPLACE_NAME>
```

`<MARKETPLACE_NAME>` is the name under which you added this repository's marketplace (see the repository README). The
declared dependencies are installed with it. MathWorks software and the MCP server are not; follow
`guides/install-and-dependencies.md` for those.

## Agents

| Agent | Role | Model alias | Writes |
|---|---|---|---|
| `matlab-engineer` | Numerical calculations, `.m` scripts and functions, data analysis, plots, static analysis, MATLAB unit tests | `sonnet` | `.m` and text files in the work area |
| `simulink-engineer` | Builds, saves, checks and simulates Simulink models from a written specification; the only agent that edits `.slx` | `sonnet` | `.slx`, build scripts and reports in the work area |
| `control-systems-engineer` | System dynamics, PID and feedback design, stability and performance analysis, robot kinematics and dynamics, electromechanical models; produces model specifications | `opus` | `.m` and text files in the work area; reads models, never edits them |

When the orchestrator plugin is the main-thread agent it routes control, MATLAB and model-building requests to these
roles. You can also select one directly with `--agent control-systems:<agent-name>`.

Working agreements (procedural, not technical locks): one MATLAB-using agent at a time, state exchanged through files,
one writer for `.slx` files, all writing inside the work area. Details: `guides/agent-rules.md`.

## Dependencies

| Dependency | Provided by | Notes |
|---|---|---|
| Claude Code `>=2.1.334` | Anthropic | Behaviour was observed on 2.1.334 only. |
| Plugins `engineering-orchestrator` and `engineering-verification` | this marketplace | Declared in `plugin.json`; installed with this plugin. |
| MATLAB | you, with your own MathWorks licence | Required for any execution. |
| Simulink | you, with your own MathWorks licence | Required for `simulink-engineer` and model work. |
| MATLAB MCP Server | official upstream, installed by you | Registered by you under the name `matlab`. This plugin ships no `.mcp.json`. |
| Simulink Agentic Toolkit | official upstream, installed by you | Supplies the `model_*` extension tools for the server. |
| MATLAB Agentic Toolkit and official MathWorks skills | official upstream, installed by you | Optional. The agents refer to the skills by name only. |

Where to get them and how to register the server: `guides/install-and-dependencies.md`.

### MathWorks terms

MathWorks software, skills, toolkits and the MCP server are distributed by MathWorks under its own licence terms, which
include requirements to keep copyright notices and licence conditions with redistributed files, and a limitation to use
together with MathWorks products and services. Read the licence file of every upstream repository you install from. If
you redistribute any MathWorks file, you are responsible for meeting those requirements. Your use of MATLAB and Simulink
stays under your own MathWorks Software License Agreement.

Upstream notes you should know: MathWorks limits the MCP server to local use by a single person, so do not run one
server instance for a group; and the server can send anonymised usage data to MathWorks unless you opt out (the
registration example sets `--disable-telemetry=true`).

## Product scope

The agents assume that MATLAB and Simulink exist and nothing else. A task that depends on another product returns
`BLOCKED` or `DEFERRED` with a list of the needed products instead of pretending. The installed-product list of your
machine is not stored anywhere in this plugin and the agents do not write it into reports. See `guides/agent-rules.md`
section 4.

## Guides and example

| File | Content |
|---|---|
| `guides/agent-rules.md` | Work area, code-execution rules, session rule, product scope, evidence, status words |
| `guides/install-and-dependencies.md` | Components, upstream links, licence notes, registration steps, setup check |
| `guides/model-spec-template.md` | Hand-over specification from `control-systems-engineer` to `simulink-engineer` |
| `examples/first-order-pid/` | Synthetic PI(D) loop: parameters, analysis script, script that generates a `.slx` model |

## Verification status

Tier labels: `Static-verified` = `claude plugin validate --strict` passes and the files pass the repository lints;
`Owner-verified (public build)` = run by the project owner on the public build on 2026-12-06 (macOS, Apple Silicon,
Claude Code 2.1.334, package installed with its installer into an isolated configuration directory, scratch projects,
stand-in MCP servers, not a clean machine; see docs/runtime-verification-macos.md in the repository);
those tests used stand-in servers and synthetic projects and do not verify any engineering result;
`UNVERIFIED` = shipped, but not tested on the public build.

| Item | Status | Notes |
|---|---|---|
| Manifest and agent files | Static-verified | `claude plugin validate --strict` exited 0 on Claude Code 2.1.334 (macOS, 2026-12-06) for this plugin directory alone and listed the three agents. Only an icon advisory and an advisory about the install line were reported. Dependencies were not resolved by that check. |
| Agents discovered after install from the marketplace | Owner-verified | All three agents listed after install. |
| `${CLAUDE_PLUGIN_ROOT}` in an agent body | Owner-verified | `matlab-engineer` read `guides/agent-rules.md` at the expanded absolute path. Tested with the in-place install from the extracted package; a cached copy from a remote repository was not tested. |
| Tool access with a stand-in `matlab` server registered | Owner-verified | `matlab-engineer` (explicit `mcp__matlab__` tool names) and `control-systems-engineer` did not receive the stand-in server's tools and reported no MCP tools. The stand-in server was not a real MATLAB server. |
| Behaviour without a MATLAB server | Owner-verified | `matlab-engineer`, asked to evaluate an expression, reported that it was not executed, labelled its own arithmetic as not evidence, marked the value UNVERIFIED and returned ISSUES. |
| Execution through the MATLAB MCP Server | UNVERIFIED | A development test on a private machine does not verify the public package. |
| Simulink model tools (`model_*`) | UNVERIFIED | Same. |
| Example scripts | UNVERIFIED | Run once in a private development setup; see `examples/README.md`. Not repeated from the exported repository. |
| Windows (native) | NOT TESTED | |
| Claude Code versions other than 2.1.334 | NOT TESTED | |
| Independent review of this plugin | NOT PERFORMED here | Performed only by the reviewer role of `engineering-verification` when it is installed and configured. |

## Statements about tool access

- This repository does not start any MCP server automatically. MCP connection settings are provided as optional
  templates that you copy into your own project and approve yourself.
- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool lists,
  not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start the
  session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main session can use
  every enabled server.
- Claude Code ignores `mcpServers`, `hooks` and `permissionMode` in plugin agent files, so plugin agents cannot carry
  their own MCP servers.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- `evaluate_matlab_code` and `run_matlab_file` execute arbitrary MATLAB code with your MATLAB privileges. The rules in
  `guides/agent-rules.md` section 2 are instructions to the agents, not restrictions imposed by the server.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.

## Licence and trademarks

The files in this plugin are licensed under Apache-2.0; see the repository `LICENSE` and `NOTICE`.

MATLAB and Simulink are registered trademarks of The MathWorks, Inc. This project is not affiliated with, endorsed by or
sponsored by The MathWorks, Inc. Names of MathWorks products, tools and skills appear in this plugin only to identify the
software the agents work with.
