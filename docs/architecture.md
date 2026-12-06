# Architecture

AI Engineering Studio 0.1.0 is five Claude Code plugins published from one marketplace named
`ai-engineering-studio`. This page describes the pieces, how they relate, and which design decisions follow from
what was observed on Claude Code 2.1.334. Verification labels are explained in
[verification-methodology.md](verification-methodology.md).

## 1. Components

| Plugin | Agents | Skills | Other content |
|---|---|---|---|
| `engineering-orchestrator` | `orchestrator` | `gate-process`, `artefact-contract`, `routing`, `model-routing`, `new-project`, `doctor`, `status`, `research` | `templates/project/` (generic project folder) |
| `mechanical-engineering` | `requirements-and-design-planner`, `assembly-planner`, `simulation-planner`, `drawing-planner`, `design-reviewer` | `engineering-requirements`, `mechanical-calculations`, `engineering-standards-use` | none |
| `electronics-engineering` | `circuit-planner`, `circuit-builder`, `circuit-simulation-engineer`, `circuit-reviewer` | none | `guides/` (role guides and third-party reference notes), `examples/rc-lowpass/` |
| `control-systems` | `matlab-engineer`, `simulink-engineer`, `control-systems-engineer` | none | `guides/` (agent rules, install and dependencies, model specification template), `examples/first-order-pid/` |
| `engineering-verification` | `independent-review-coordinator` | `evidence-ledger`, `g5-report`, `deterministic-checks`, `acceptance-criteria` | none |

Dependencies: `mechanical-engineering`, `electronics-engineering` and `control-systems` each declare
`engineering-orchestrator` and `engineering-verification` in `plugin.json`. The plain-name dependency form passed
`claude plugin validate --strict` and auto-installed the dependency in a plugin-mechanics test on Claude Code
2.1.334 (macOS, local-directory marketplace). Version constraints and cross-marketplace dependencies were not
tested.

Beyond the plugins, each platform package adds installer, uninstaller and doctor scripts and MCP configuration
templates under `platform/windows/` (PowerShell) and `platform/macos/` (zsh or bash). The plugin source is shared.

### Scope: public plugin capabilities and private infrastructure

This repository is the public release and contains only the plugins above and their platform packages.

| Public release (this repository) | Not part of this release |
|---|---|
| Planning, calculation, review and workflow method for mechanical, electronics and control-systems work | CAD execution: no plugin in this repository drives a CAD system, and the mechanical agents list no CAD tools |
| The `mechanical-engineering` plugin: 5 agents and 3 method skills, CAD-independent | CAD-specific content: CAD-tool recipes, CAD-specific skills, any part-modelling agent, any bridge or launcher layer |
| The `cad` MCP configuration template: a placeholder for a server that **you** provide and register; UNVERIFIED | Any CAD server, and any claim about the behaviour of a CAD product |
| | The author's private engineering setup, a separate project that is not published and is not a dependency of anything here |

The diagrams in sections 2 and 3 show everything that can be reached from this release. What is drawn outside the
repository boundary is provided, licensed and registered by you; nothing in it is shipped. The private setup is
drawn only to mark that it is outside the release.

## 2. Architecture diagram (Mermaid)

```mermaid
flowchart TD
  USER["You<br/>(claude --agent engineering-orchestrator:orchestrator)"]

  subgraph MKT["Marketplace: ai-engineering-studio"]
    ORCH["engineering-orchestrator<br/>agent: orchestrator<br/>skills: gate-process, artefact-contract, routing,<br/>model-routing, new-project, doctor, status, research<br/>templates/project/"]
    VER["engineering-verification<br/>agent: independent-review-coordinator<br/>skills: evidence-ledger, g5-report,<br/>deterministic-checks, acceptance-criteria"]
    MECH["mechanical-engineering<br/>requirements-and-design-planner, assembly-planner,<br/>simulation-planner, drawing-planner, design-reviewer<br/>3 method skills"]
    ELEC["electronics-engineering<br/>circuit-planner, circuit-builder,<br/>circuit-simulation-engineer, circuit-reviewer<br/>guides + example"]
    CTRL["control-systems<br/>matlab-engineer, simulink-engineer,<br/>control-systems-engineer<br/>guides + example"]
  end

  USER --> ORCH
  ORCH -->|"routes by task"| MECH
  ORCH -->|"routes by task"| ELEC
  ORCH -->|"routes by task"| CTRL
  ORCH -->|"G5 review"| VER
  MECH -. "declared dependency" .-> ORCH
  ELEC -. "declared dependency" .-> ORCH
  CTRL -. "declared dependency" .-> ORCH
  MECH -. "declared dependency" .-> VER
  ELEC -. "declared dependency" .-> VER
  CTRL -. "declared dependency" .-> VER

  subgraph EXT["Outside this repository: yours, user-licensed, user-registered"]
    CADS["Your own MCP server 'cad'<br/>mcp__cad__*<br/>template placeholder only, UNVERIFIED"]
    LTS["MCP server 'ltspice'<br/>mcp__ltspice__*<br/>EXPERIMENTAL / UNVERIFIED"]
    MLS["MCP server 'matlab'<br/>mcp__matlab__*<br/>UNVERIFIED"]
    SW[("Your own CAD application")]
    LT[("LTspice")]
    ML[("MATLAB / Simulink")]
    CODEX["Codex CLI<br/>optional, read-only review"]
    PPLX["Perplexity MCP server<br/>optional research"]
  end

  subgraph NOTREL["Not part of this release"]
    PRIV["Author's private engineering setup<br/>separate project, not published"]
    CADSK["CAD-specific skills, recipes,<br/>bridge or launcher layers"]
  end

  MECH -. "only if you add tools to an agent" .-> CADS --> SW
  ELEC -. "builder, simulation engineer" .-> LTS --> LT
  CTRL -. "three agents" .-> MLS --> ML
  VER -. "codex exec, read-only sandbox" .-> CODEX
  PPLX -. "not visible to the orchestrator agent" .-> ORCH
```

## 3. Architecture diagram (ASCII fallback)

```
                           You
        claude --agent engineering-orchestrator:orchestrator
                            |
                            v
   +--------------------------------------------------------+
   | engineering-orchestrator  (required)                   |
   |  agent: orchestrator   skills: gate-process, routing,  |
   |  artefact-contract, model-routing, new-project,        |
   |  doctor, status, research     templates/project/       |
   +-----+------------------+------------------+-----+------+
         |                  |                  |     |
         | routes           | routes           |     | G5 review
         v                  v                  v     v
 +---------------+  +----------------+  +--------------+  +---------------------------+
 | mechanical-   |  | electronics-   |  | control-     |  | engineering-verification  |
 | engineering   |  | engineering    |  | systems      |  | independent-review-       |
 | 5 agents      |  | 4 agents       |  | 3 agents     |  | coordinator + 4 skills    |
 | 3 skills      |  | guides         |  | guides       |  | (evidence-ledger, g5-     |
 | (method only) |  | example        |  | example      |  | report, deterministic-    |
 +-------.-------+  +--------.-------+  +------.-------+  | checks, acceptance-       |
         .                   .                  .          | criteria)                 |
         .                   .                  .          +-------------.-------------+
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -  . - - - - - - -
   OUTSIDE THIS REPOSITORY (you install, license and register these)      .
         .                   .                  .                         .
   your own MCP 'cad'   MCP 'ltspice'      MCP 'matlab'              Codex CLI (optional,
   (template only,      mcp__ltspice__*    mcp__matlab__*            read-only sandbox)
   UNVERIFIED)          EXPERIMENTAL /     UNVERIFIED
   mcp__cad__*          UNVERIFIED
         .                   .                  .
         v                   v                  v
   your CAD application   LTspice         MATLAB / Simulink

 NOT PART OF THIS RELEASE: the author's private engineering setup (separate project, not published) and any
 CAD-specific skills, recipes, bridge or launcher layers.

 Each domain plugin also depends on engineering-orchestrator and engineering-verification
 (declared in plugin.json). Dotted lines (.) are optional and are not set up by the plugins.
 Perplexity MCP (optional) is not visible to the orchestrator agent; see external-dependencies.md.
```

## 4. The gate process

The orchestrator runs one process for every domain. An "item" (a part, a circuit, a script or model, a controller
design) goes through G3 to G6 on its own; G1 and G2 may cover several items.

| Gate | Name | Output in the project folder |
|---|---|---|
| G1 | Requirements review | `01-requirements.md` |
| G2 | Design review and approval (explicit user approval) | `02-design-plan.md`, `03-calculations/` |
| G3 | Implementation (one writer at a time) | `04-implementation-log.md` and the item's files |
| G4 | Verification | `05-verification.md` |
| G5 | Independent review | `reviews/<item>-G5.md` |
| G6 | User acceptance | `STATUS.md` |

`STATUS.md` is written by the orchestrator. A plan change after approval, a new assumption or a new external
dependency sends the item back to G2. Details are in the `gate-process` and `artefact-contract` skills of the
orchestrator plugin.

## 5. Agent roster and configured tools

Tool lists are what each agent definition configures. They are a convenience scoping, not a security boundary
(see [security-and-permissions.md](security-and-permissions.md)). Model aliases are `opus` for planners and
reviewers and `sonnet` for implementers and builders; no full model identifiers are pinned.

| Agent | Alias | Configured tools (summary) |
|---|---|---|
| `engineering-orchestrator:orchestrator` | `opus` | Delegation to the 13 listed specialist agent types, Read, Grep, Glob, Write, Edit, Skill, WebSearch, WebFetch. No shell, no MCP tools (`disallowedTools: mcp__*`) |
| `engineering-verification:independent-review-coordinator` | `opus` | Read, Grep, Glob, Write, Bash (read-only use is an instruction, not enforced), Skill. No MCP tools |
| `mechanical-engineering:requirements-and-design-planner` | `opus` | Read, Grep, Glob, Write, Edit, Bash, Skill, WebSearch, WebFetch. No CAD tools |
| `mechanical-engineering:assembly-planner` | `opus` | Read, Grep, Glob, Write, Edit, Bash, Skill, WebSearch. No CAD tools |
| `mechanical-engineering:simulation-planner` | `opus` | Read, Grep, Glob, Write, Edit, Bash, Skill, WebSearch, WebFetch. Never runs a solver |
| `mechanical-engineering:drawing-planner` | `opus` | Read, Grep, Glob, Write, Edit, Skill, WebSearch. Does not create drawings |
| `mechanical-engineering:design-reviewer` | `opus` | Read, Grep, Glob, Skill (read-only) |
| `electronics-engineering:circuit-planner` | `opus` | Read, Grep, Glob, WebSearch, WebFetch. Writes no files |
| `electronics-engineering:circuit-builder` | `sonnet` | Read, Grep, Glob, Write, Edit, Bash, `mcp__ltspice__*` |
| `electronics-engineering:circuit-simulation-engineer` | `sonnet` | Read, Grep, Glob, Write, Edit, Bash, `mcp__ltspice__*` |
| `electronics-engineering:circuit-reviewer` | `opus` | Read, Grep, Glob (read-only) |
| `control-systems:matlab-engineer` | `sonnet` | Read, Grep, Glob, Write, Edit, Skill and selected `mcp__matlab__*` tools |
| `control-systems:simulink-engineer` | `sonnet` | As above plus `mcp__matlab__model_*` read tools and `model_edit`; the only agent that edits `.slx` files by working agreement |
| `control-systems:control-systems-engineer` | `opus` | Selected `mcp__matlab__*` tools including `model_*` read tools; `model_edit` and `model_test` are disallowed |

Because the electronics builder and simulation engineer list `mcp__ltspice__*`, they can use every tool of a
registered `ltspice` server; keeping to the role is a rule the agent follows, not a technical limit.

## 6. Project folder contract

The `new-project` skill creates this layout from the orchestrator's template. Agents find each other's work by
these names.

```
<project-root>/
  STATUS.md                 gate states, approvals, open findings (orchestrator writes)
  00-brief/                 your inputs; never modified
  01-requirements.md        G1
  02-design-plan.md         G2
  03-calculations/          CALC-nn-<topic>.md plus optional scripts
  04-implementation-log.md  G3
  05-verification.md        G4
  reviews/<item>-G5.md      G5
  deliverables/             final files and delivery checklist
```

Each file has one owner role; a reviewer never edits the work it reviews; a new revision is a new name or
version, never an overwrite.

## 7. Design decisions and their evidence

| Decision | Reason. Observations were made on Claude Code 2.1.334 on macOS, in an isolated test configuration |
|---|---|
| No plugin ships a `.mcp.json`; MCP servers are user-registered from templates | A plugin's MCP servers start automatically for every project where the plugin is enabled, without a prompt, and their tools join one session-wide pool. A project `.mcp.json` entry is "Pending approval" and does not start until you approve it |
| Fixed server names `cad`, `ltspice`, `matlab` | Agents refer to tools named `mcp__<server>__*`; under another name the agents do not see them |
| Plugin agents carry no `mcpServers`, `hooks` or `permissionMode` | Claude Code ignores these fields in plugin agent files |
| Working directory is passed as an argument or environment variable | `cwd` and `workdir` in an MCP entry are not supported (silently stripped) |
| Model aliases only | No agent pins a full model identifier; an alias follows what the installed release maps it to |
| Start with `--agent`, not the `agent` setting | A misspelled `agent` value in settings silently falls back to the default agent with all tools; a misspelled `--agent` value is a hard error |
| No `memory` on read-only agents | The `memory` field adds Write and Edit tools to an agent |
| Domain reviewers live in the domain plugins; cross-domain evidence rules live in `engineering-verification` | Design choice: a domain reviewer needs read access matching its own domain, while the evidence rules apply to every domain |

Observed on macOS with Claude Code 2.1.334 (see [runtime-verification-macos.md](runtime-verification-macos.md)):
subagents started by the orchestrator get the tool list of their own agent file and do not inherit its restrictions,
and the delegation allowlist refused `general-purpose` and `Explore`. Other versions and Windows were not tested.

## 8. Distribution

Two routes ship the same plugin source: marketplace commands (`claude plugin marketplace add ...`) and two
platform packages with installer scripts. Install, discovery and tool-list checks were made with a local-directory
marketplace on macOS; a GitHub-sourced marketplace and Windows were not tested. See the installation guides.
