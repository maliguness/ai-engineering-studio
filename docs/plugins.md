# Plugins

All five plugins are version 0.1.0, licensed Apache-2.0 for their own files, and declare
`engines.claude-code >= 2.1.334`. None contains an `.mcp.json`, an MCP server, or software of a third-party
vendor. This page summarises each plugin; the authoritative text is the `README.md` inside each plugin folder.
Tier labels (UNVERIFIED, Static-verified and so on) are defined in
[verification-methodology.md](verification-methodology.md).

## engineering-orchestrator (required)

A main-thread agent and process skills for engineering work that moves through gates. It is generic and tells you
clearly when a domain plugin or dependency is missing. It contains agent and skill text and project templates
only: no program, no MCP server, no hook.

| Part | Name | Purpose |
|---|---|---|
| Agent | `orchestrator` (alias `opus`) | Talks to you, decides which specialist handles each step, keeps `STATUS.md` honest. Tools: delegation to listed specialist types, Read, Grep, Glob, Write, Edit, Skill, WebSearch, WebFetch. No shell, no MCP tools |
| Skill | `gate-process` | The six gates G1 to G6, owners, outputs and pass conditions |
| Skill | `artefact-contract` | Project folder layout, file ownership, ID schemes, `STATUS.md` rules |
| Skill | `routing` | Which specialist for which task; messages and install commands for missing plugins, agents or dependencies |
| Skill | `model-routing` | Role to model-alias mapping and how to change it |
| Skill | `new-project` | Creates a project folder from the template |
| Skill | `doctor` | Read-only check of what is installed, with macOS and Windows PowerShell commands |
| Skill | `status` | Read-only status summary from `STATUS.md` |
| Skill | `research` | Cited background research with built-in web tools; optional use of your own Perplexity MCP server |
| Templates | `templates/project/` | Generic starting files for a project folder |

Start it with `claude --agent engineering-orchestrator:orchestrator`. Because it has no shell tool, `doctor`
prints commands for you to run. Status: manifest, install and discovery, and the CLI-resolved tool list are
Static-verified. Owner-verified (macOS runtime tests of 2026-12-06, stand-in servers, synthetic projects; see
[runtime-verification-macos.md](runtime-verification-macos.md)): discovery of all agents and skills, delegation to the
listed specialist types, refusal of other agent types, the project start that stops at G1, and the `doctor` skill
without a shell. The skills `routing`, `model-routing`, `status` and `research`, the Windows `doctor` commands and
the Perplexity route are UNVERIFIED or NOT TESTED.

## mechanical-engineering

CAD-independent mechanical design method: requirements analysis, design plan, hand calculations, assembly and
tolerance planning, FEA planning with analytic cross-checks, drawing planning and independent design review.
**It does not drive a CAD system, ships no MCP server and makes no CAD execution claims.** CAD-specific content (a
part-modelling agent, CAD-tool recipes, CAD-specific skills) is not part of this release.

| Agent | Purpose |
|---|---|
| `requirements-and-design-planner` | Gate 1 requirements, Gate 2 design plan and calculations. No CAD tools |
| `assembly-planner` | Assembly architecture, constraint plan, degrees of freedom, interference, tolerance stack-up |
| `simulation-planner` | Study plan, analytic benchmarks, convergence, singularity and reaction-balance checks, interpretation of results from you or an external tool. Never runs a solver |
| `drawing-planner` | Drawing plan and review of drawings made by someone else |
| `design-reviewer` | Independent, read-only review of artefacts and recorded evidence. Tools: Read, Grep, Glob, Skill |

| Skills | Purpose |
|---|---|
| `engineering-requirements` | Gate 1 method: traceable requirements, critical dimensions, assumptions, open questions |
| `mechanical-calculations` | Hand-calculation method and calculation file format |
| `engineering-standards-use` | Standard identifiers by topic, formula-based tolerance estimates, units and conventions. No standard text or tables |

The standards content is limited to identifiers, formulas and individually cited values and may contain errors;
check the current edition of a standard before relying on a number.

Python 3 (standard library only) is used by the agents for calculation scripts, run as `python3 -I`.
`design-reviewer` has no shell, so it recomputes by hand and lists anything that needs a script as "not
recomputed - script needed".

Status: the planning, calculation and review workflow is a Static-verified target with the final tier assigned at
release; CAD execution, assembly, simulation and drawing execution in a CAD system are UNVERIFIED; motion-solver
execution and any intermediary wrapper layer for a CAD product are Not supported; Windows is NOT TESTED.

## electronics-engineering

A circuit design workflow for SPICE-class simulation: plan, build, simulate, review. **Execution is
EXPERIMENTAL / UNVERIFIED**: no MCP server is bundled and none is recommended as verified.

```
requirements -> circuit-planner -> specification -> circuit-builder -> circuit files
             -> circuit-simulation-engineer -> sim report + evidence -> circuit-reviewer -> PASS / ISSUES
```

| Agent | Purpose |
|---|---|
| `circuit-planner` | Requirements, topology, calculations, simulation plan; returns a Design Specification; writes nothing |
| `circuit-builder` | Implements the specification as netlist (and schematic if a server can); the only circuit-file writer |
| `circuit-simulation-engineer` | Runs or prepares runs, reads logs and results, compares with hand calculations |
| `circuit-reviewer` | Independent, read-only review; verdict PASS or ISSUES with evidence |

Content: `guides/COMMON_RULES.md` and one guide per role (hand-offs, evidence rules, file areas, status words,
capability map); `guides/third-party/sim-plugin-ltspice/` with modified copies of Apache-2.0 reference notes and
example netlists, shipped with their licence and change notice; `examples/rc-lowpass/` with a synthetic RC
low-pass netlist and specification note.

The agents look for tools named `mcp__ltspice__*`, a server you register under the name `ltspice`. Without one
they work file-based: they write netlists and tell you how to run them, and you return logs and exported data.
The plugin README lists five community projects that describe themselves as LTspice or SPICE servers, with the
licence and platform as each project states it; they were not verified, installed or tried, and the list is not a
recommendation. No candidate was confirmed for native macOS LTspice in batch mode.

Status: the manifest and agent definitions passed `claude plugin validate --strict` on the plugin folder (Claude
Code 2.1.334, macOS, 2026-12-06). Building files or running a simulation through any MCP server, file-based mode
with a real LTspice run, and the example netlist (not simulated, syntax unchecked) are UNVERIFIED. Windows is NOT
TESTED.

## control-systems

Agents and guides for control-systems work, numerical computing and block-diagram modelling with a MATLAB and
Simulink installation that you provide. It contains three agents, three guides and one synthetic example. It does
not contain, download or install any MathWorks software, skill, toolkit or MCP server, and does not relicense
MathWorks material.

| Agent | Alias | Role |
|---|---|---|
| `matlab-engineer` | `sonnet` | Numerical calculations, `.m` scripts and functions, data analysis, plots, static analysis, MATLAB unit tests |
| `simulink-engineer` | `sonnet` | Builds, saves, checks and simulates Simulink models from a written specification; the only agent that edits `.slx` |
| `control-systems-engineer` | `opus` | System dynamics, PID and feedback design, stability and performance analysis, robot kinematics and dynamics, electromechanical models; produces model specifications; reads models, never edits them |

| Guide or example | Content |
|---|---|
| `guides/agent-rules.md` | Work area, code-execution rules, session rule, product scope, evidence, status words |
| `guides/install-and-dependencies.md` | Components, upstream links, licence notes, registration steps, setup check |
| `guides/model-spec-template.md` | Hand-over specification from `control-systems-engineer` to `simulink-engineer` |
| `examples/first-order-pid/` | Synthetic PI(D) loop: parameters, analysis script, script that generates a `.slx` model |

Working agreements (procedural, not technical locks): one MATLAB-using agent at a time, state exchanged through
files, one writer for `.slx` files, all writing inside the work area. The agents assume MATLAB and Simulink and
nothing else; a task that depends on another product returns `BLOCKED` or `DEFERRED` with the list of needed
products. Select an agent directly with `--agent control-systems:<agent-name>`.

Status: manifest and agent files Static-verified (`claude plugin validate --strict` exited 0 on Claude Code
2.1.334, macOS, 2026-12-06, for the plugin directory alone; dependencies were not resolved by that check).
Agents discovered after install from the marketplace, execution through the MATLAB MCP Server, Simulink `model_*`
tools and the example scripts are UNVERIFIED; Windows is NOT TESTED.

## engineering-verification

Verification discipline for engineering work: skills plus one optional review-coordination agent. It keeps
calculations, model or tool readings and simulation results as separate evidence, gives a report format for
independent review, and offers an optional review step using the Codex CLI.

| Part | Name | Purpose |
|---|---|---|
| Agent | `independent-review-coordinator` (alias `opus`) | Audits the evidence, runs read-only deterministic checks, optionally runs the Codex CLI in a read-only sandbox, writes the G5 report. Tools: Read, Write, Bash, Skill (plus Grep and Glob where the CLI provides them) |
| Skill | `evidence-ledger` | Evidence classes CALC, MODEL, SIM, USER, REVIEW; "a successful tool call is not a correct result"; UNVERIFIED labelling |
| Skill | `g5-report` | Review report template; severities CRITICAL, HIGH, MEDIUM, LOW; decisions PASS, PASS WITH ISSUES, BLOCK, NOT PERFORMED |
| Skill | `deterministic-checks` | Checklists: criteria trace, calculation re-run, units, recalculation, sanity, model versus calculation, simulation, reproducibility |
| Skill | `acceptance-criteria` | How to write testable criteria and judge whether a requirement is met |

The coordinator has Bash for read-only commands; its instructions say to use it only for such commands, which is
an instruction and not an enforced restriction. It works best with the orchestrator but can be used alone.

Status: manifest, install and discovery (1 agent and 4 skills discovered) and the coordinator's tool list are
Static-verified. Owner-verified (macOS runtime tests of 2026-12-06; see
[runtime-verification-macos.md](runtime-verification-macos.md)): the review workflow on a synthetic project (NOT
PERFORMED without Codex, without consent and after a failed Codex run; BLOCK after a working read-only Codex run on
macOS with Codex CLI 0.157.0). The PowerShell form of the Codex command, skill content on real projects and Windows
are UNVERIFIED or NOT TESTED.
