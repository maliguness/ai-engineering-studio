# Capabilities and limitations

This page separates three things that are easy to confuse:

1. **What the plugins provide** (agent definitions, skills, guides, templates, installer scripts) and how far each
   has been checked.
2. **What external software and MCP servers can do** (a capability of that product, not of this repository).
3. **What is unverified, experimental or not supported.**

Tiers: `Not supported`, `UNVERIFIED`, `Static-verified`, `Owner-verified (public build)`. They are defined in
[verification-methodology.md](verification-methodology.md). Items marked Owner-verified come from the macOS runtime
tests of 2026-12-06 ([runtime-verification-macos.md](runtime-verification-macos.md)): Claude Code 2.1.334, Apple
Silicon, the macOS package installed with its installer into an isolated configuration directory, scratch projects,
stand-in MCP servers, not a clean machine. Those tests used stand-in servers and synthetic projects; they do not
verify any engineering result. All observations come from Claude Code 2.1.334 on macOS (Apple Silicon); nothing was
run on Windows.

## 1. What the plugins provide

### 1.1 Workflow and method content

| Capability | What it is | Status |
|---|---|---|
| Gated process | Six gates (G1 requirements, G2 design approval, G3 implementation, G4 verification, G5 independent review, G6 user acceptance), `STATUS.md` rules, project folder contract, ID schemes (`REQ-`, `ASSUMPTION-`, `Q-`, `CALC-`, `ITEM-`, `F-`, `EV-`) | Text content. Owner-verified for the start of a project: the orchestrator created the folder, recorded only stated requirements, listed 11 open questions and stopped at G1 (RT-07a). Later gates were not exercised with a real project (UNVERIFIED) |
| Routing | The orchestrator routes tasks to listed specialist agent types and prints install commands when a plugin or dependency is missing | Owner-verified: it started listed types as subagents across the plugins (RT-02) and could not start `general-purpose` or `Explore` (RT-03). The `routing` skill and the missing-plugin messages were not exercised (UNVERIFIED) |
| Project creation | `new-project` builds a folder from a generic template, with a fallback built from the contract text if the template cannot be read | Owner-verified: the template was read through the plugin root variable and the project was created (RT-06b, RT-07a); tested with the in-place marketplace install, not with a cache copied from a remote repository |
| Setup check | `doctor` skill (read-only; prints commands for you to run) and a standalone doctor script per platform | The skill ran without a shell, reported what it could read and told the user to run the platform doctor script (Owner-verified, RT-07b). macOS commands: Static-verified in part (version, `plugin list`, `plugin marketplace list`, existence and listing commands were run by hand once; the skill did not run them). Windows PowerShell: UNVERIFIED |
| Mechanical method | Requirements, design plan, hand calculations, assembly and tolerance planning, FEA planning with analytic cross-checks, drawing planning, read-only design review | Static-verified target; final tier assigned at release |
| Electronics method | Plan, build, simulate, review chain with hand-offs, evidence rules, file areas and status words | Manifest and agents passed `claude plugin validate --strict` on the plugin folder; method itself is a Static-verified target, not a test of results |
| Control-systems method | Three agents with working agreements (one MATLAB-using agent at a time, one `.slx` writer, state exchanged through files), model specification template, agent rules | Manifest and agent files Static-verified |
| Evidence discipline | Evidence classes CALC, MODEL, SIM, USER, REVIEW kept separate; UNVERIFIED labelling; review report template with severities and decisions | The skills were loaded and used in the synthetic review runs (RT-08) and agents labelled hand arithmetic as not evidence when a dependency was missing (RT-09). Not exercised on real projects (UNVERIFIED) |
| Honest review status | Without a performed independent review the report is `NOT PERFORMED`, never PASS | Owner-verified on a synthetic project (RT-08): NOT PERFORMED without Codex, without consent and after a failed Codex run; BLOCK with the independent review recorded as performed after a working run. A rule of the agent text, not a technical lock |

### 1.2 Installation and discovery

| Item | Status |
|---|---|
| Manifest and layout of the orchestrator and verification plugins | Static-verified: `claude plugin validate --strict` passed on Claude Code 2.1.334, macOS |
| Install and discovery of those two plugins from a local-directory marketplace into a scratch project with a clean configuration | Static-verified: orchestrator 1 agent and 8 skills, verification 1 agent and 4 skills; `--agent <plugin>:<agent>` resolved |
| Install of all five plugins with the macOS installer into an isolated configuration directory, and discovery | Owner-verified (RT-01) on the final package build: 14 agents and 15 skills listed; every name in the orchestrator's `Agent(...)` allowlist resolved. Not a clean machine |
| Tool lists as resolved by the CLI | Static-verified: orchestrator Task (the delegation tool), Read, Write, Edit, Skill, WebSearch, WebFetch, Grep, Glob, no shell and no MCP tools; coordinator Read, Write, Bash, Skill, no MCP tools |
| Dependency auto-install (plain-name array form) | Passed `--strict` and auto-installed in a plugin-mechanics test; version constraints and cross-marketplace dependencies not tested |
| Marketplace read from GitHub | Not tested |
| macOS package scripts (install, uninstall, doctor) | Described as owner-tested, not clean-machine verified; the installer was used again in the runtime tests against an isolated configuration directory |
| Windows package scripts | **NOT TESTED**; statically reviewed only; runtime compatibility UNVERIFIED |

### 1.3 Behaviours that were observed (Claude Code 2.1.334, macOS, isolated test configuration)

- A tool allowlist (`tools`) in an agent definition narrows that agent's tools as resolved for a main-thread
  session; `disallowedTools: mcp__*` removes all MCP tools there.
- A session started without `--agent` has the full tool pool.
- Plugin agents' `mcpServers`, `hooks` and `permissionMode` fields are ignored with a runtime warning.
- Project `.mcp.json` servers are "Pending approval" and do not start until approved.

Observed in the runtime tests (stand-in servers; [runtime-verification-macos.md](runtime-verification-macos.md)):

- The orchestrator can start only the agents named in its allowlist; `general-purpose` and `Explore` were refused
  (RT-03). Subagents get the tool list of their own agent file; the orchestrator's restrictions were not passed
  on to them (RT-02, RT-04c).
- The orchestrator has no MCP tools. Agents whose list names explicit `mcp__matlab__` tools or no MCP tools did
  not receive the tools of a stand-in server; agents listing `mcp__ltspice__*` receive every tool of a server the
  user registered under that name (RT-04).
- An ordinary session and its built-in subagent see every MCP server the user registered. The plugin cannot
  restrict that and ships no MCP server; no isolation of user-registered servers is claimed (RT-04d).
- Skills named in an agent's `skills:` field are preloaded when the agent runs as a subagent and are not
  preloaded when it is the main-thread agent (RT-05). The agents also instruct themselves to load their skills
  with the Skill tool.
- `${CLAUDE_PLUGIN_ROOT}` expands in an agent body and in a skill body (RT-06), tested with the in-place install.

## 2. What external software can do

These are capabilities of products you supply. This repository does not include, test or warrant them.

| Product | What you can do with it | What this repository contributes |
|---|---|---|
| LTspice (Analog Devices) | Run SPICE simulations (transient, AC, DC, sweeps, measurements) | Guides and agents that write and review netlists and compare results with hand calculations |
| An LTspice or SPICE MCP server (yours) | Let tools build or run circuits | Agents that look for `mcp__ltspice__*` tools; no server |
| MATLAB and Simulink (MathWorks) | Numerical computing, control design, block-diagram modelling and simulation | Agents, rules and a specification template that work with them |
| MATLAB MCP Server and Simulink Agentic Toolkit (MathWorks) | Run MATLAB code and inspect or edit Simulink models through tools | Tool lists in the three control agents; registration guide; no server |
| A CAD system and a CAD MCP server (yours) | Whatever that server exposes, possibly including write operations and script execution | Method content only; agents list no CAD tools |
| Codex CLI | Read-only review of project files | The coordinator's instructions for running it and for treating its output as data |

## 3. Unverified, experimental and not supported

Rows marked Owner-verified were open questions before the macOS runtime tests of 2026-12-06 and stay in this table
so that the earlier question remains traceable.

| Area | Status | Notes |
|---|---|---|
| CAD execution through a user-registered `cad` server (parts, assemblies, simulation, drawings) | UNVERIFIED | No CAD tool is bundled or required; no benchmark or test result of any CAD product is claimed |
| Motion-solver execution | Not supported | |
| Any intermediary wrapper layer for a specific CAD product | Not supported | Not shipped |
| Circuit execution through any SPICE or LTspice MCP server | EXPERIMENTAL / UNVERIFIED | No server verified with this release |
| File-based mode with a real LTspice run; the example netlist | UNVERIFIED | The example `rc_lowpass.cir` was not simulated and its syntax is unchecked |
| MATLAB MCP execution, Simulink `model_*` tools | UNVERIFIED | A development test on a private machine does not verify the public package |
| Control-systems example scripts | UNVERIFIED | Run once in a private development setup; not repeated from the exported repository |
| Codex review step | Owner-verified on macOS with Codex CLI 0.157.0 (RT-08d); Windows PowerShell form NOT TESTED | One run to a result on a synthetic plan with `-s read-only` and input closed; the exit status was inferred, not printed. Other Codex versions untested |
| Optional Perplexity route | UNVERIFIED | Not visible to the orchestrator agent by design |
| Skill preloading from agent frontmatter (`skills:`) | Owner-verified (RT-05): preloaded as a subagent, not preloaded as the main-thread agent | A documented limitation, not a defect claim. Agents also instruct themselves to load the skills with the Skill tool |
| Whether subagents inherit the orchestrator's restrictions | Owner-verified (RT-02, RT-04c): they do not; each gets the tool list of its own agent file | The orchestrator's lack of shell and MCP tools does not extend to the agents it starts |
| Windows (everything), including `doctor` PowerShell commands | NOT TESTED / UNVERIFIED | PowerShell scripts were parse-checked on macOS only |
| Clean-machine install; installation from a remote GitHub repository (cached copy of the marketplace) | NOT TESTED | The runtime tests used the extracted package in place, on a machine that is not clean |
| Real LTspice, MATLAB, Simulink or CAD execution through an MCP server | UNVERIFIED | The runtime tests used stand-in echo servers named `ltspice`, `matlab` and `cad`; they show which tools reach which agent, not any engineering result |
| Intel Macs | NOT TESTED | |
| Windows 11 ARM and Windows 11 ARM VM as a target | Not a tested target | Not native Windows x64 |
| Claude Code versions other than 2.1.334 | NOT TESTED | |
| Independent review of the control-systems plugin | NOT PERFORMED here (as stated in its README) | Performed only by the reviewer role of `engineering-verification` when it is installed and configured |

## 4. Limits that apply regardless of tier

- **No engineering guarantee.** Outputs are drafts produced by an AI model under a process. The process makes
  gaps visible; it does not certify a design. Check results in your own tools before relying on them.
- **Standards content is limited** to identifiers, formulas and individually cited values, with no standard text
  or tables. It may contain errors; check the current edition of each standard.
- **A tool call that returned success is not proof that a result is right.** Calculation, tool readings and
  simulation results are separate evidence, and differences between them are reported.
- **Procedural rules are not locks.** One writer per file, one MATLAB agent at a time and "use Bash only for
  read-only commands" are instructions the agents follow, not technical restrictions.
- **Your data goes to the AI provider you use with Claude Code**, and to Codex if you run that step. The agents
  are told not to send project text into web queries, but nothing technical enforces that.
- **`design-reviewer` has no shell** and lists anything that needs a script as "not recomputed - script needed".
- **Tools added to an upstream server in later versions** are not in the agents' `tools` lists and are therefore
  not offered to them until the lists are updated.
