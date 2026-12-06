# mechanical-engineering

CAD-independent mechanical design method for Claude Code: requirements analysis, design plan, hand calculations,
assembly and tolerance planning, FEA planning with analytic cross-checks, drawing planning and independent design
review. Version 0.1.0.

This plugin contains method and agent definitions only. It does **not** drive a CAD system, ships **no** MCP
server, and makes **no CAD execution claims**.

## What is in it

| Agents (`agents/`) | Purpose |
|---|---|
| `requirements-and-design-planner` | Gate 1 requirements, Gate 2 design plan and calculations. No CAD tools. |
| `assembly-planner` | Assembly architecture, constraint plan, degrees of freedom, interference, tolerance stack-up. |
| `simulation-planner` | Study plan, analytic benchmarks, convergence, singularity and reaction-balance checks, interpretation of results from a user or an external tool. It never runs a solver. |
| `drawing-planner` | Drawing plan and review of drawings made by someone else. |
| `design-reviewer` | Independent, read-only review of artefacts and recorded evidence. Tools: Read, Grep, Glob, Skill (no write or shell tools). |

| Skills (`skills/`) | Purpose |
|---|---|
| `engineering-requirements` | Gate 1 method: traceable requirements, critical dimensions, assumptions, open questions |
| `mechanical-calculations` | Hand-calculation method and calculation file format |
| `engineering-standards-use` | Standard identifiers by topic, formula-based tolerance estimates, units and conventions. No standard text or tables. |

CAD-specific content (a part-modelling agent, CAD-tool recipes, CAD-specific skills) is not part of this release.

## Dependencies

- Plugins: `engineering-orchestrator` and `engineering-verification`, declared in `plugin.json` as
  `"dependencies": ["engineering-orchestrator", "engineering-verification"]`. The plain-name array form was
  accepted by `claude plugin validate --strict` and auto-installed the dependency in the plugin-mechanics spike
  (Claude Code 2.1.334, macOS). Version constraints and cross-marketplace dependencies were not tested.
- Claude Code: `>=2.1.334` (the version the behaviour was observed on).
- Python 3 (standard library only) is used by the agents for calculation scripts, run as `python3 -I`.
- CAD software is **external and optional**. None is included, and none is required for the planning, calculation
  and review workflow. If you want a CAD or analysis tool to be reachable from an agent, you provide and register
  your own MCP server for it yourself (below). Your use of that software and server is governed by their own
  licences.

## Install

Add the marketplace, then install the plugin (its two dependencies are installed with it):

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install mechanical-engineering@ai-engineering-studio --scope project
```

If you install from a fork or mirror, replace `maliguness` with that repository's owner.

## Using it

Start with the orchestrator as the main-thread agent, which routes to these agents:

```
claude --agent engineering-orchestrator:orchestrator
```

You can also start one agent directly, for example `claude --agent mechanical-engineering:design-reviewer`.

### Optional: registering a CAD server named `cad`

This repository does not start any MCP server automatically. MCP connection settings are provided as optional
templates that you copy into your own project and approve yourself. The `cad` template is a placeholder for your
own server only. The agents here list no CAD tools. If you register your own MCP server under the fixed name `cad`
(outside this plugin) and want an agent to read from it, add only read-only inspection tools of that server to that
agent's tool list yourself. Review the server's complete tool list first: a server can expose write operations and
macro or script execution that a policy-restricted setup would block. Never enable macro or script execution tools
for these agents. Execution through such a server is **UNVERIFIED**; the agents label any value obtained from it as
"tool-reported, not independently verified".

## Verification status

Tier labels: `Not supported`, `UNVERIFIED` (ships, no test on the public build), `Static-verified`
(`claude plugin validate --strict` and lints pass; agents and skills discovered after install),
`Owner-verified (public build)` (run by the project owner on the public build on 2026-12-06: macOS, Apple Silicon,
Claude Code 2.1.334, package installed with its installer into an isolated configuration directory, scratch projects,
stand-in MCP servers, not a clean machine; see docs/runtime-verification-macos.md in the repository).
Those tests used stand-in servers and synthetic projects; they do not verify any engineering result.

| Area | Status |
|---|---|
| Planning, calculation and review workflow (agents and skills above) | Static-verified target; final tier is assigned at release from the recorded checks |
| CAD execution through a user-registered `cad` server | UNVERIFIED |
| Assembly, simulation and drawing execution in a CAD system | UNVERIFIED |
| Motion-solver execution | Not supported |
| Any bridge or launcher layer for a specific CAD product | Not supported (not shipped) |
| Windows | NOT TESTED |
| Agents and skills discovered after install (5 agents, 3 skills) | To be re-run for the current tree. The earlier owner-verified run (RT-01) covered a build with 10 mechanical skills |
| Mechanical agents started from the orchestrator; no MCP tools in `requirements-and-design-planner`, so a registered stand-in `cad` server was not visible to it | Owner-verified |
| Skill preloading from agent frontmatter (`skills:`) | Owner-verified: preloaded when the agent runs as a subagent; NOT preloaded when it is the main-thread agent (`--agent`). A documented limitation, not a defect claim; the agents also instruct themselves to load the skills with the Skill tool |
| Behaviour without a CAD tool | Owner-verified: asked to build a part and read its volume, `requirements-and-design-planner` said it has no CAD tools, did not model anything and gave only a hand calculation labelled as such |

No benchmark, performance or test result of any CAD product is claimed anywhere in this plugin.

## Limits you should know

- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start
  the session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main
  session can use every enabled server.
- Claude Code ignores `mcpServers`, `hooks` and `permissionMode` in plugin agent files, so plugin agents cannot
  carry their own MCP servers.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Do not add `memory` to an agent that must stay read-only; it adds write tools.
- `design-reviewer` has no shell, so it cannot run scripts. It recomputes by hand and lists anything that needs a
  script as "not recomputed - script needed".
- The standards content is limited to identifiers, formulas and individually cited values. It may contain errors;
  check the current edition of each standard before relying on a number.

## Licence

This plugin is licensed under the Apache License 2.0 (see the repository `LICENSE`).
