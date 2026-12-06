# Quick start

This page takes you from an installed set of plugins to a first gated project. It assumes you finished one of
the install guides ([macOS](installation-macos.md), [Windows, NOT TESTED](installation-windows.md)). Everything
here follows the plugin READMEs. The orchestrator's project start, the `doctor` skill, routing to the specialist
agents and the verification workflow were observed in model-run tests on macOS (Claude Code 2.1.334, isolated
configuration, scratch projects, stand-in servers; see [runtime-verification-macos.md](runtime-verification-macos.md)).
Later gates with a real project, and real engine execution, are **UNVERIFIED**; Windows is NOT TESTED.

## 1. Before you start

- Claude Code 2.1.334 or newer, signed in.
- The orchestrator plugin installed, plus `engineering-verification`, plus the domain plugin you need
  (`mechanical-engineering`, `electronics-engineering` or `control-systems`). Domain plugins install the other two
  as dependencies.
- Optional, only for the work you want to execute: LTspice, MATLAB and Simulink, a CAD system, each with your own
  licence and your own MCP server. You can start without any of them (see section 6).
- An empty or existing project folder. Run Claude Code **from your project folder**, not from the extracted
  package folder.

## 2. Start the orchestrator as the main agent

```
claude --agent engineering-orchestrator:orchestrator
```

Use `--agent` rather than the `agent` setting. A misspelled `--agent` name is a hard error that lists the
available agents; a misspelled `agent` value in settings silently falls back to the default agent with all
tools. If you start Claude Code without `--agent`, none of the orchestrator's tool restrictions apply to your
session.

## 3. Check your setup

Ask: "Run doctor." (or invoke the skill by name: `/engineering-orchestrator:doctor`).

The orchestrator has no shell tool. The `doctor` skill is read-only: it prints commands for you to run, for
example with the `!` prefix in the session, and works from the output you paste. The platform packages also ship a
standalone doctor script (`platform/macos/diagnostics/aes-doctor.sh`,
`platform\windows\diagnostics\aes-doctor.ps1`); it reports `FOUND`, `MISSING`, `UNVERIFIED` or `INFO`.

If an optional plugin or dependency is missing, the orchestrator tells you which one and how to install it
instead of pretending to do the work.

## 4. Create a project

Ask: "Start a new project for <your task>."

The `new-project` skill asks you to confirm:

1. A short project name. The folder becomes `projects/<year>-<short-name>`.
2. The parent folder (default `projects/` under the current directory).
3. Unit system and language of the documents (default SI, English).
4. You place your inputs (assignment, data sheets, drawings) in `00-brief/` yourself. They are never altered or
   sent to external services without asking.

It creates the folder layout from the generic template and sets G1 as the next gate. It never overwrites an
existing folder.

## 5. Walk the gates

| Gate | What happens | What you do |
|---|---|---|
| G1 Requirements | A planner turns your brief into a requirements table with a verification method and acceptance criterion for each must-requirement. Missing values become open questions (`Q-nn`) or labelled assumptions (`ASSUMPTION-nn`) | Answer the questions in one batch; approve or reject assumptions |
| G2 Design approval | A plan with alternatives, parameters, hand calculations (`CALC-nn`) and a verification plan | Approve explicitly. The approval is written to `STATUS.md` with date and scope |
| G3 Implementation | One implementer works on one item, following the approved plan and logging every step | Prepare the working environment; approve deviations |
| G4 Verification | Planned checks run; each is recorded with expected value, measured value, difference and result | Review the list of UNVERIFIED items |
| G5 Independent review | A reviewer who did not produce the work reviews it, read-only | Install Codex if you want an independent review; otherwise the report states NOT PERFORMED |
| G6 User acceptance | The orchestrator presents locations, key values, review decision, deviations and open risks | Check the result in your own tools and accept explicitly |

Useful prompts: "Where does the project stand?" (the `status` skill reads `STATUS.md`), "Start G1", "Show open
findings". The next item does not start before you accept the previous one.

## 6. First runs by discipline

You can work without any engine installed. Without an MCP server the agents write plans, calculations, netlists
or scripts and tell you how to run them; you return the results.

**Mechanical.** Planning, hand calculations, assembly and tolerance planning, FEA planning with analytic
cross-checks, drawing planning and design review. The agents have no CAD tools and never run a solver. Any value
read from a CAD system you registered yourself is labelled "tool-reported, not independently verified". To work with one
agent directly: `claude --agent mechanical-engineering:design-reviewer`.

**Electronics.** The chain is `circuit-planner` (returns a Design Specification, writes nothing) then
`circuit-builder` (the only writer of circuit files) then `circuit-simulation-engineer` then `circuit-reviewer`.
A synthetic example is in `examples/rc-lowpass/` inside the plugin; it was not simulated and its syntax is
unchecked. A circuit that was written but never simulated is reported as "built, not simulated".

**Control systems.** `control-systems-engineer` designs and analyses and writes a model specification;
`simulink-engineer` builds `.slx` models from it (needs MATLAB, Simulink, a registered `matlab` server and the
Simulink toolkit extension); `matlab-engineer` handles scripts, analysis and tests. A synthetic example is in
`examples/first-order-pid/` inside the plugin. Select an agent directly with
`--agent control-systems:<agent-name>`. Without the MATLAB server nothing is executed and every result is reported
as not executed.

## 7. Connect an engine (optional)

Follow the templates guide in `platform/<platform>/config-templates/README.md`. The server names are fixed:
`ltspice`, `matlab`, `cad`. A new project-level entry shows "Pending approval" until you approve it; run
`claude mcp list` to see its state (this starts the servers). Remember that any enabled server is part of the
session's tool pool; see [security-and-permissions.md](security-and-permissions.md).

## 8. Independent review

Review is performed by `engineering-verification:independent-review-coordinator`. It checks the evidence, runs
read-only checks and, if the `codex` command exists and you consent to sending project files to the service your
Codex CLI uses, asks Codex for a read-only review. Otherwise the report begins with
`INDEPENDENT REVIEW NOT PERFORMED: <reason>` and the decision is NOT PERFORMED, never PASS. Only you can waive the
review, and a waiver is recorded as such. See [verification-methodology.md](verification-methodology.md).

## 9. Next

- What each plugin contains: [plugins.md](plugins.md)
- What works and what does not: [capabilities-and-limitations.md](capabilities-and-limitations.md)
- Software you must supply: [external-dependencies.md](external-dependencies.md)
