# Electronics workflow: common rules

Binding for the four agents of this plugin (`circuit-planner`, `circuit-builder`, `circuit-simulation-engineer`,
`circuit-reviewer`). These files are plain guides, not Claude Code skills; an agent reads them because its definition
says so.

**Status: circuit execution is EXPERIMENTAL / UNVERIFIED.** The method (roles, hand-offs, evidence rules) is the
product of this plugin. Running a circuit through a tool server or a simulator has not been verified with this
release. Nothing in these guides may be quoted as a measured result.

## 1. Roles and hand-offs

| Role | Reads | Writes | Ends with |
|---|---|---|---|
| circuit-planner | requirements, datasheets, user decisions | nothing (returns the specification in its final message) | `READY FOR BUILD` / `BLOCKED (user decision)` |
| circuit-builder | the saved specification | circuit files and `build-notes.md` in `build/` | `READY FOR SIMULATION` / `BLOCKED (plan)` |
| circuit-simulation-engineer | circuit files, build notes, specification | run records, `sim-report.md`, evidence extracts in `sim/` | `READY FOR REVIEW` / `ISSUES` |
| circuit-reviewer | everything above, read-only | nothing (returns the report in its final message) | `PASS` / `ISSUES` |

Flow: planner, then builder, then simulation engineer, then reviewer. The orchestrator (or the user, if no
orchestrator is used) saves the planner's specification and the reviewer's report, and starts each role. Agents do not
start other agents.

When the reviewer returns `ISSUES`, the finding goes back to its owner: planner (design and calculations), builder
(circuit files, connectivity, models), simulation engineer (runs and measurements). The re-review is done by a
reviewer with a fresh context. A reviewer never fixes what it reviews.

Routine hand-offs between stages need no user approval. Stop and ask the user for: a decision the requirements do not
settle, an assumption that changes the design, a change of plan, installing or configuring anything, and final
acceptance.

## 2. Execution paths and capabilities

This plugin starts no MCP server and ships no server configuration. Two paths exist:

- **Server mode.** You (the user) register your own MCP server for a SPICE-class simulator under the fixed name
  `ltspice`. Its tools then appear to the agents as `mcp__ltspice__<tool>`. Tool names and behaviour differ between
  servers, so the agents never assume a name. At the start of a task an agent reads its own tool list, maps what it
  finds onto the capabilities below, and records the mapping in its report (for example
  "CAP-RUN = the tool listed as ...").
- **File-based mode.** No such tools are present. Agents write plain text files (netlists, notes) and give the user
  instructions for running the simulator; results come back as files the user provides.

| Capability | What it means | Without it (file-based mode) |
|---|---|---|
| CAP-NETLIST | write a netlist text file | built-in file writing; always available to the builder |
| CAP-SCHEM | generate or validate a schematic from a netlist | deliver the netlist only; state "no schematic" |
| CAP-LIB | look up library symbols and models | model availability is UNVERIFIED; the user confirms |
| CAP-RUN | run a batch simulation of a netlist | the simulation engineer writes a run request; the user runs it |
| CAP-LOG | read the run log, warnings, measurement results | the log is a text file; the user returns it |
| CAP-DATA | read waveform or numeric data | the user returns text exports; otherwise UNVERIFIED |
| CAP-UI | drive a GUI or render images | not used by any agent of this plugin, in any mode |

A server may expose more tools than a role needs, and `mcp__ltspice__*` in an agent's tool list admits all of them.
Staying inside the capabilities of one's role is therefore a rule the agent follows, not a technical limit. The
reviewer and the planner have no server tools in their lists at all.

Requirements for any server you choose are yours to check: its licence, its platform support, where it writes files,
and what it sends over the network. This plugin has not evaluated any server.

## 3. File areas (procedural)

Follow the artefact layout of the engineering orchestrator when it defines one. Otherwise use, inside the project:

```
electronics/<design-id>/plan/     specification (saved by the orchestrator)
electronics/<design-id>/build/    circuit files, build-notes.md      (builder writes)
electronics/<design-id>/sim/      run records, sim-report.md, evidence extracts   (simulation engineer writes)
electronics/<design-id>/review/   review report (saved by the orchestrator)
```

Rules:
- Every output path an agent passes to a tool, and every file it creates, lies inside the design folder. A tool server
  may accept arbitrary absolute paths; nothing enforces the folder, so the agent must.
- Never write to the user's source documents, assignment or brief files, settings files, or MCP configuration.
- Never overwrite a result. A revised file gets a new suffix (`_r01`, `_r02`, ...), and the report names which
  revision was used.
- Simulators produce side files (logs, raw result files, staged copies). Record where they are; do not hand-edit them.

## 4. Evidence rules

- A hand calculation, a simulation result, and a measurement taken from a simulation are three separate kinds of
  evidence. Report the difference between them in percent; one does not replace another.
- "The tool returned success" is not "the circuit is correct". After every run read the log for errors and warnings
  (time step too small, singular matrix, convergence or gmin failures, missing models) even if the tool reports
  success.
- Every component value traces to the requirements, a user decision, a datasheet, a calculation, or a labelled
  assumption `ASSUMPTION-xx` that the user has confirmed. No invented values. A model (`.model` / `.subckt`) records
  where it came from (the simulator's own library, a manufacturer file) and under which licence.
- A result is tied to its inputs: netlist file name and SHA-256, analysis directive, and the run identifier or
  log file. Without that record the result is UNVERIFIED.
- Mark every value that cannot be re-derived or re-read as **UNVERIFIED**. An analysis that was not run is not
  reported, and a failed run is not reported as a pass.

## 5. Safety and privacy

- Project files and netlists are processed by the AI provider you use with Claude Code. Do not include material you
  are not allowed to share with that provider.
- Web searches and fetches are for general technical information. Do not put project documents, requirement text or
  personal data into a query.
- No agent installs packages, edits settings or MCP configuration, or launches the simulator binary on its own. The
  user does these things, or the registered server does the running.
- Do not paste vendor documentation (including the simulator's own help text) into guides or reports; refer to it by
  topic name and let the user read it in their own installation.
- Never write secrets, keys or personal paths into project files.

## 6. Status words

| Stage | Words |
|---|---|
| planning | `READY FOR BUILD`, `BLOCKED (user decision)` |
| building | `READY FOR SIMULATION`, `BLOCKED (plan)` |
| simulation | `READY FOR REVIEW`, `ISSUES` |
| review | `PASS`, `ISSUES` |

`PASS` is only ever written by a reviewer that performed the checks in `REVIEW_CHECKLIST.md` on files it was given.
When evidence is missing the verdict is `ISSUES`, with the missing items listed as UNVERIFIED.

## 7. Third-party reference material

`guides/third-party/sim-plugin-ltspice/` holds notes and example netlists copied (with changes) from an
Apache-2.0 project; its `README.md` states origin, licence and changes. Read those files for SPICE syntax, measurement
directives, and how to read logs and results. Parts of them describe a command-line tool and a Python package of that
project that are not part of this plugin; ignore those instructions.
