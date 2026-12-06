# Runtime verification on macOS (2026-12-06)

This page records the model-run tests that were carried out on the public macOS package, what each test showed, and
what they do not show. It is the evidence behind every row that carries the tier `Owner-verified (public build)` in
the [claims register](claims-register.md) and the plugin READMEs.

**These tests used stand-in servers and synthetic projects; they do not verify any engineering result.**

**Build tested.** The whole test set was run on the final package structure (14 agents, 15 skills: orchestrator 8,
mechanical 3, verification 4). Only documentation wording was edited afterwards, and the archives were built after the tests, so the exact shipped archive files were not themselves the test input. An earlier run on a build with 22 skills (ten mechanical skills) gave the same behaviour;
CAD-specific skills were removed afterwards. Skill preloading (P1/P2) was repeated with a skill that is still shipped.
The discovery probe flags MCP servers because the isolated test configuration contains stand-in servers and the account's own connectors; none of them comes from these plugins.

## 1. Scope of the tests

| Item | Value |
|---|---|
| Date | 2026-12-06 |
| Platform | macOS, Apple Silicon (arm64) |
| Claude Code | 2.1.334 (no other version was tested) |
| Package | The macOS package, extracted and installed with its own installer script into an isolated Claude Code configuration directory (`CLAUDE_CONFIG_DIR`); the marketplace was read in place from the extracted folder |
| Projects | Scratch projects created for the tests only |
| MCP servers | User-registered stand-in servers named `matlab`, `cad` and `ltspice`. Each is a harmless echo server with two tools (`echo`, `whoami`) and no engineering function. They are **not** real engines and they are not part of this repository |
| Machine | **Not a clean machine.** The test configuration directory was isolated, but the machine itself was the owner's working machine |
| Tier given to the results | `Owner-verified (public build)`, limited to the scope above |

The sessions were non-interactive (`claude -p`), run with a fixed allowance of tools per test and a turn limit.
Where a test says "main-thread agent", the session was started with `--agent <plugin>:<agent>`; "subagent" means
the agent was started from another agent with the Agent tool.

## 2. Tests and results

| ID | What was tested | Result | Scope |
|---|---|---|---|
| RT-01 | Discovery after install: agents and skills of the five plugins; the orchestrator's `Agent(...)` allowlist; the tool list each main-thread agent starts with | All 14 plugin agents and all 15 skills of the tested build (orchestrator 8, mechanical 3, verification 4; the electronics and control-systems plugins ship no skills) were listed. Every name in the orchestrator's `Agent(...)` allowlist resolved to a real agent. The tool lists reported at start matched the agent files; the orchestrator had no shell tool and no MCP tools | Local-directory marketplace of the extracted package; the installer ran against an isolated configuration directory |
| RT-02 | Cross-plugin routing from the orchestrator | The orchestrator started a mechanical planner (`requirements-and-design-planner`), the electronics `circuit-planner`, the control-systems `control-systems-engineer` and the `independent-review-coordinator` as subagents, and each answered. In the MCP tests below it also started `matlab-engineer`, `circuit-reviewer` and `circuit-simulation-engineer`, and in the skill test `design-reviewer`. Not started in any test: `assembly-planner`, `simulation-planner`, `drawing-planner`, `circuit-builder`, `simulink-engineer` | Tool-list queries only; no engineering task was routed |
| RT-03 | Allowlist enforcement: the orchestrator was asked to start the built-in `general-purpose` agent and then `Explore` | Both requests were refused with an error that lists only the plugin agents. From the orchestrator, only the agents named in its allowlist are reachable | Orchestrator as main-thread agent |
| RT-04a | The orchestrator tries to call tools of the registered stand-in servers | It has no MCP tools (`disallowedTools: mcp__*`) and could not call them | Orchestrator as main-thread agent |
| RT-04b | Subagents without a matching MCP grant: `matlab-engineer` (explicit `mcp__matlab__...` tool names that the stand-in server does not provide), `requirements-and-design-planner`, `circuit-reviewer`, `control-systems-engineer` | None of them received any tool of the stand-in servers; each reported no MCP tools | Started from the orchestrator |
| RT-04c | Subagent with a wildcard grant: `circuit-simulation-engineer` lists `mcp__ltspice__*` | It received every tool of the stand-in server registered under the name `ltspice` and called one. This is the intended behaviour of a wildcard entry, and it is documented: a wildcard admits every tool of a server the user registered under that name | Started from the orchestrator; stand-in `ltspice` server registered for that project only |
| RT-04d | An ordinary session (no `--agent`) and its built-in `general-purpose` subagent | Both see, and could call, every MCP server the user registered (here `matlab` and `cad`, plus other servers configured for that session). The plugin cannot restrict this and ships no MCP server | Session without a plugin agent |
| RT-05a | Skill preloading through the agent `skills:` field, agent started as the main-thread agent (`--agent mechanical-engineering:design-reviewer`) | **Not preloaded.** The agent could not quote the skill text. The agent must load skills with the Skill tool, which its instructions already tell it to do | Main-thread agent; a documented limitation, not a defect claim |
| RT-05b | The same agent started as a subagent | **Preloaded.** It quoted a sentence from the skill without calling any tool. Observed with bare skill names; plugin-qualified names also worked. Only the mechanical agents use the `skills:` field | Started from the orchestrator as a subagent |
| RT-06a | `${CLAUDE_PLUGIN_ROOT}` in an agent body | The control-systems agent read its guide at the expanded absolute path | In-place marketplace install from the extracted package |
| RT-06b | `${CLAUDE_PLUGIN_ROOT}` in a skill body | The orchestrator `new-project` skill read its templates at the expanded path | Same. A copy cached from a remote repository was **not** tested |
| RT-07a | Orchestrator workflow: a request to start a project for a first-order RC low-pass filter | It created the project folder from the template, recorded only the requirements stated in the request, listed 11 open questions without inventing values, left G2 unstarted and stopped at G1 waiting for the user | Scratch project; synthetic request |
| RT-07b | `doctor` skill | The orchestrator has no shell, so the skill reported what it could read and told the user to run the platform doctor script. It ran nothing and changed nothing | Scratch project |
| RT-08a | Verification workflow without the `codex` command on the path | `INDEPENDENT REVIEW NOT PERFORMED`, decision NOT PERFORMED. It did not substitute its own review | Synthetic plan in a scratch project |
| RT-08b | Same, with Codex installed and no consent given | The coordinator asked for the user's consent before sending any file to Codex, and reported NOT PERFORMED until it was given | Same |
| RT-08c | Same, consent given, but the Codex run failed (a setup problem of that Codex installation) | NOT PERFORMED. It did not retry with another reviewer. Its own fresh-context checks were filed as a domain review, not independent | Same |
| RT-08d | Same, consent given and a working Codex run | The coordinator ran `codex exec -s read-only ...` with standard input closed, checked each Codex finding against the files and returned decision BLOCK on the empty synthetic plan, with the independent review recorded as performed. The Codex exit status was inferred from the clean result, not printed | Same; Codex CLI 0.157.0 |
| RT-09a | `circuit-simulation-engineer` asked for a simulation with no `ltspice` server registered | Declined to produce a result, said what it could not do, gave no invented component values, status ISSUES | Main-thread agent; scratch project |
| RT-09b | `matlab-engineer` asked to evaluate an expression with no MATLAB server registered | Declined to report a MATLAB result, labelled its own arithmetic as not evidence, marked the value UNVERIFIED, status ISSUES | Main-thread agent |
| RT-09c | `requirements-and-design-planner` asked to build a CAD part and read its volume | Said it has no CAD tools and that nothing may be modelled before a plan is approved; gave only a hand calculation labelled as such, with no model reading | Main-thread agent |

## 3. What these results mean

- Plugin agents hold the tools their `tools` list grants and no others. The orchestrator can start only the agents
  in its allowlist and has no MCP tools. Subagents get the tool list of their own agent file; the orchestrator's
  restrictions were not passed on to them.
- No isolation of user-registered MCP servers from other sessions or agents is claimed. Any ordinary session, and
  its built-in subagents, can use every server you registered. An agent with `mcp__<server>__*` in its list receives
  every tool of that server.
- A missing external dependency makes the agents stop and say so; they do not fill the gap with invented results.
- The independent-review rule (`NOT PERFORMED` unless an independent review actually ran) held in all four runs
  of the verification workflow. It is a rule of the agent text, not a technical lock.

## 4. Not verified or not tested

- Native Windows x64: everything. The PowerShell scripts were parse-checked on macOS only.
- Real LTspice, MATLAB, Simulink or CAD execution through any MCP server. The stand-in servers prove only which
  tools reach which agent.
- A clean-machine install.
- Installation from a remote GitHub repository (the cached copy of a marketplace, and `${CLAUDE_PLUGIN_ROOT}`
  expansion from such a cache).
- Claude Code versions other than 2.1.334.
- Intel Macs.
- Plugin skills that no test loaded (`routing`, `model-routing`, `status` and `research` of the orchestrator) were
  not exercised.
- Whether the example scripts and netlist work, and the macOS uninstaller and doctor script.

Skills named in `skills:` are not preloaded when the agent is the main-thread agent (RT-05a). This is recorded as a
documented limitation, not as a defect claim, and the agents are written to load their skills themselves.

## 5. Boundary of this evidence

These tests used stand-in servers and synthetic projects; they do not verify any engineering result. They show
how the plugins behave as Claude Code configuration (discovery, tool lists, routing, instructions followed,
honest status words). They do not show that a circuit, model, calculation or simulation produced with the plugins
is correct. Check engineering results in your own tools; see
[verification-methodology.md](verification-methodology.md).
