---
name: routing
description: Choose the specialist agent for a task from the installed domain plugins, order multi-domain work, and produce clear messages when a plugin, an agent or an external dependency is missing, with install commands. Use before delegating, and whenever a delegation fails.
---

# Routing

## Specialists by domain
The orchestrator may start only the agent types listed here (its `tools` line names them). A type that is not installed cannot be started.

| Domain | Plugin | Agent type | Role in the gates | Writes |
|---|---|---|---|---|
| Mechanical | `mechanical-engineering` | `mechanical-engineering:requirements-and-design-planner` | planner G1, G2 | requirement, plan and calculation files |
| Mechanical | `mechanical-engineering` | `mechanical-engineering:assembly-planner` | assembly structure, degrees of freedom, interference review | plan and report files only |
| Mechanical | `mechanical-engineering` | `mechanical-engineering:simulation-planner` | analysis set-up, analytic reference, result interpretation | plan, calculation and report files only |
| Mechanical | `mechanical-engineering` | `mechanical-engineering:drawing-planner` | drawing requirements, dimensioning and tolerance plan | plan and report files only |
| Mechanical | `mechanical-engineering` | `mechanical-engineering:design-reviewer` | domain review for G5 (fresh context) | its own review report |
| Electronics | `electronics-engineering` | `electronics-engineering:circuit-planner` | planner G1, G2 | returns a specification; the orchestrator files it unchanged |
| Electronics | `electronics-engineering` | `electronics-engineering:circuit-builder` | implementer G3 | circuit files for one item at a time |
| Electronics | `electronics-engineering` | `electronics-engineering:circuit-simulation-engineer` | simulation runs, measurements, diagnosis | run results and report |
| Electronics | `electronics-engineering` | `electronics-engineering:circuit-reviewer` | domain review for G5 (fresh context) | its own review report |
| Control and numerical | `control-systems` | `control-systems:matlab-engineer` | numerical scripts, data analysis, plots, tests | script files |
| Control and numerical | `control-systems` | `control-systems:simulink-engineer` | block-diagram models and simulation | model files, one writer at a time |
| Control and numerical | `control-systems` | `control-systems:control-systems-engineer` | dynamics, transfer functions, state space, controller design, stability | design notes; does not write models |
| Verification | `engineering-verification` | `engineering-verification:independent-review-coordinator` | G5 coordination, optional Codex step | `reviews/` report |

The agent names above follow the plugin scope document; if an installed plugin uses a different name, use the name that plugin documents and tell the user about the mismatch.

## How to choose
1. Identify the domain of the next step. A task that crosses domains is split and ordered, one owner per piece.
2. Planning work (G1, G2) goes to the planner of that domain. If the domain plugin is missing, you may still draft a requirements table yourself using `gate-process`, labelled as an unreviewed draft.
3. Implementation goes to exactly one implementer. Do not start two agents that drive the same application or write the same files.
4. Analysis-only specialists (assembly, simulation, drawing, planning) may run in parallel when they write different files.
5. G5 goes to a reviewer that did not produce the work, always in a fresh context. Prefer `engineering-verification:independent-review-coordinator` for the final decision.
6. Do not give electronics work to mechanical agents, or the reverse. Circuit simulation belongs to electronics, structural or thermal analysis of a part belongs to mechanical, controller design and numerical work belong to control and numerical.
7. Usual order for a controlled mechanism: control specification, model or circuit implementation, control interpretation of the results. Say in the brief which output feeds which step.
8. Run an agent that drives an engine (CAD, circuit simulator, MATLAB) in the foreground, one engine job at a time, and do not start a second engine job while one is running.

## External dependencies
Domain plugins do not start software for you. The user installs the engines and, where an MCP server is needed, registers it in their own project with the fixed server names `cad`, `ltspice` or `matlab`, using the templates in the domain plugin's README. Agents refer to tools by those names. A server that is not registered, not approved by the user, or not running means the step cannot be executed or verified here; plan it, label it UNVERIFIED, and ask the user to run it by hand.

## Message templates
Fill in the angle-bracket parts. Keep them short; give the commands as shown.

### Missing plugin or agent
```
MISSING PLUGIN: this step needs <plugin> (agent type <agent>), and it is not available in this session.
Install it:   claude plugin install <plugin>@ai-engineering-studio
(or inside a session: /plugin install <plugin>@ai-engineering-studio)
Then start a new session:   claude --agent engineering-orchestrator:orchestrator
Until then I can do: <planning steps that need no specialist>. I cannot do: <the step>.
```
If the marketplace is not yet added: `claude plugin marketplace add maliguness/ai-engineering-studio`. The marketplace name and owner are set by the repository you installed from; use the names shown by `claude plugin marketplace list`.

### Missing external software or server
```
MISSING DEPENDENCY: <software or MCP server `cad` | `ltspice` | `matlab`> is not available for this project.
What works without it: planning, hand calculations, review of files you provide.
What does not: <executing or verifying the step>. Results from this step will be labelled UNVERIFIED.
To enable it: follow the install section of <plugin> README, copy its MCP template into your own project, approve the server when Claude Code asks, and start a new session.
You can also run the step yourself and give me the files or numbers; I will treat them as user-supplied evidence.
```

### Missing independent review
```
INDEPENDENT REVIEW NOT PERFORMED: <reason, for example the Codex CLI was not found>.
G5 stays open. The domain review (fresh context) is recorded as such and is not an independent review.
Options: install and sign in to the Codex CLI and run the review step again, supply an external review report, or waive G5 yourself; a waiver is recorded as a waiver and the item is not described as independently reviewed.
```

### Agent type refused or not found
```
DELEGATION FAILED: the session did not allow starting <agent>. Reasons I cannot tell apart from here: the plugin is not enabled in this project, the name differs in the installed version, or this session was not started with the orchestrator agent.
Check with:   claude plugin list
```

## Session start
- Start with `claude --agent engineering-orchestrator:orchestrator`. A session started without `--agent` has all tools enabled in that session, so the restrictions in this plugin's orchestrator agent do not apply to it.
- Prefer `--agent` over the `agent` setting: a misspelled `agent` value in settings silently falls back to the default agent with all tools.
