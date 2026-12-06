# AI Engineering Studio

**Version 0.1.0 (release candidate).** A set of five [Claude Code](https://code.claude.com) plugins that put a
gated, evidence-first workflow around engineering work: requirements, design approval, implementation,
verification, independent review and user acceptance, for mechanical, electronics and control-systems tasks.

AI Engineering Studio is text and configuration: agent definitions, skills, guides, project templates and
installer scripts. It does **not** contain any CAD, circuit-simulation or MATLAB/Simulink software, and it does
not start any MCP server. You bring your own licensed engineering software and your own Claude Code.

> **Read this first.** The workflow and its documents are the product. Running real CAD, SPICE or
> MATLAB/Simulink jobs through MCP servers is **UNVERIFIED or EXPERIMENTAL** in this release, and Windows is
> **NOT TESTED**. See [Verified capabilities and limitations](#verified-capabilities-and-limitations).

## What it is, and why it exists

AI assistants are fast at producing engineering artefacts and just as fast at producing plausible but
unsupported ones. This project is a set of working rules, expressed as Claude Code agents and skills, that aim
to make an AI-assisted engineering session honest about what it knows:

- Work moves through six gates (G1 requirements, G2 design approval, G3 implementation, G4 verification,
  G5 independent review, G6 user acceptance). Gates run in order; a gate may be reopened, never skipped.
- Values are never invented. Missing inputs become open questions or labelled assumptions that wait for you.
- Calculation results, readings from a model or tool, and simulation results are kept as **separate evidence**.
  A tool call that returned success is not treated as proof that the result is right.
- Anything not checked is labelled UNVERIFIED. An unrun check is never reported as passed.
- If no independent review was performed, the report says so and never reports PASS.

## Architecture: five plugins in one marketplace

| Plugin | Role | Contents |
|---|---|---|
| `engineering-orchestrator` | Required. Main-thread coordinator and process skills | 1 agent, 8 skills, project templates |
| `mechanical-engineering` | CAD-independent mechanical design method | 5 agents, 3 skills |
| `electronics-engineering` | Circuit workflow written for SPICE-class simulation (LTspice) | 4 agents, role guides, one synthetic example |
| `control-systems` | Control, numerical computing and block-diagram work with MATLAB and Simulink | 3 agents, 3 guides, one synthetic example |
| `engineering-verification` | Evidence discipline and independent-review reporting | 1 agent, 4 skills |

The three domain plugins declare `engineering-orchestrator` and `engineering-verification` as dependencies.

```mermaid
flowchart TD
  U["You"] --> O["engineering-orchestrator<br/>main-thread agent: gates, routing, STATUS.md"]
  O --> M["mechanical-engineering"]
  O --> E["electronics-engineering"]
  O --> C["control-systems"]
  O --> V["engineering-verification<br/>evidence ledger, G5 report, optional Codex review"]
  M -.-> V
  E -.-> V
  C -.-> V
  subgraph OUT["Outside this repository: yours, user-licensed, user-registered"]
    LT[("LTspice")]
    ML[("MATLAB / Simulink")]
    CAD[("Your own CAD server<br/>template placeholder only")]
  end
  E -. "optional, you register: mcp__ltspice__*" .-> LT
  C -. "optional, you register: mcp__matlab__*" .-> ML
  M -. "optional, UNVERIFIED, you register: mcp__cad__*" .-> CAD
```

The full diagram, an ASCII fallback and the design reasoning are in [docs/architecture.md](docs/architecture.md).

### Scope of this release

| In this release | Not in this release |
|---|---|
| Agent definitions, skills, guides and templates for planning, calculation, review, circuit workflows and MATLAB/Simulink work | CAD execution of any kind: the mechanical plugin has no CAD tools, no CAD recipes and no CAD-specific skills |
| One optional MCP configuration template named `cad`, a placeholder for **your own** server, UNVERIFIED | Any CAD server, bridge or launcher layer, and any claim about a CAD product |
| Documents that state what was and was not verified | The author's own private engineering setup, which is a separate project and is not published here |

CAD-specific content is not part of this release.

## Supported disciplines

| Discipline | Plugin | What the plugin provides (method and agents) |
|---|---|---|
| Mechanical design | `mechanical-engineering` | Requirements and design plan, hand calculations, assembly and tolerance planning, FEA planning with analytic cross-checks, drawing planning, read-only design review. Plans and reviews only; it does not drive CAD |
| Electronics | `electronics-engineering` | Plan, build, simulate, review workflow for SPICE-class circuits; works file-based without an MCP server |
| Control systems, numerical computing, block diagrams | `control-systems` | MATLAB scripting and analysis, PID and feedback design, stability and performance analysis, Simulink model specification and building (needs MATLAB and Simulink on your machine) |

Details per plugin: [docs/plugins.md](docs/plugins.md).

## Installation

There are two routes. Both need Claude Code **2.1.334 or newer**. Behaviour was observed on 2.1.334 only.

### Route A: marketplace commands

The commands use the GitHub account `maliguness/ai-engineering-studio`. If you install from a fork or mirror, use the
owner shown by the repository you install from.

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install engineering-orchestrator@ai-engineering-studio
claude plugin install engineering-verification@ai-engineering-studio
claude plugin install mechanical-engineering@ai-engineering-studio
claude plugin install electronics-engineering@ai-engineering-studio
claude plugin install control-systems@ai-engineering-studio
```

Install only the domain plugins you need. Inside a session the equivalent form is
`/plugin marketplace add maliguness/ai-engineering-studio` and `/plugin install <plugin>@ai-engineering-studio`.
The install and discovery checks that were run used a local-directory marketplace; a marketplace read from
GitHub was not tested.

### Route B: platform packages

Two separate packages hold the same plugins plus installer, uninstaller, doctor and MCP configuration
templates for one platform each:

| Platform | Archive | Status | Guide |
|---|---|---|---|
| Windows x64 (native) | `ai-engineering-studio-v0.1.0-windows-x64.zip` | **NOT TESTED**; PowerShell scripts were statically reviewed only; runtime compatibility is UNVERIFIED | [docs/installation-windows.md](docs/installation-windows.md) |
| macOS Apple Silicon (arm64) | `ai-engineering-studio-v0.1.0-macos-arm64.zip` | Package scripts described as owner-tested, not verified on a clean machine; behaviour observed on Claude Code 2.1.334 only | [docs/installation-macos.md](docs/installation-macos.md) |

Extract the archive to a folder you will keep (the marketplace is read from that folder in place), then run the
installer script of your platform with its dry-run option first. Windows 11 on ARM, including a Windows 11 ARM
virtual machine on a Mac, is not native Windows x64 and is not a tested target.

## External software requirements

AI Engineering Studio **includes none** of the following. You obtain, license and install them yourself.

| Software | Needed for | Notes |
|---|---|---|
| Claude Code `>=2.1.334` | everything | Anthropic |
| A CAD application and your own MCP server (`cad`) | optional, only for your own CAD tool route | Not required for planning, calculation and review. CAD-specific content is not part of this release; CAD execution is UNVERIFIED |
| LTspice | optional circuit simulation | The electronics guides are written for LTspice and general SPICE syntax |
| MATLAB and Simulink | the control-systems plugin | Your own MathWorks licence; MathWorks tooling is installed from MathWorks |
| MCP servers (`cad`, `ltspice`, `matlab`) | any tool execution | User-supplied. None is bundled and none is registered for you |
| Codex CLI | optional independent review | Without it, reviews are reported as NOT PERFORMED |
| Perplexity MCP server | optional research route | You install it yourself; see the limitation in [docs/external-dependencies.md](docs/external-dependencies.md) |
| Python 3 | mechanical calculation scripts (`python3 -I`, standard library only) and the platform helper scripts | Minimum version not yet determined |

Details, sources and licence cautions: [docs/external-dependencies.md](docs/external-dependencies.md).

## Quick start

1. Install the plugins (above).
2. Start Claude Code in your project folder with the orchestrator as the main agent:

   ```
   claude --agent engineering-orchestrator:orchestrator
   ```

3. Ask it to check your setup (`doctor` skill; it prints commands for you to run, because the orchestrator has no
   shell), then start a project: "Start a new project for ...". It creates a project folder from a generic
   template and sets G1 as the next gate.
4. Follow the gates. Approve the design plan explicitly at G2; accept the result explicitly at G6.

Walkthrough: [docs/quick-start.md](docs/quick-start.md).

## Verification methodology

Every capability in this repository carries one of four tiers. A tier describes what was actually checked on the
public build, not what the underlying product can do.

| Tier | Meaning |
|---|---|
| Not supported | Not shipped or not intended to work |
| UNVERIFIED | Ships, but was not tested on the public build |
| Static-verified | Checked without a model run: `claude plugin validate --strict` and lints pass; install and discovery in a scratch project; tool list as resolved by the CLI |
| Owner-verified (public build) | A test by the project owner on the public build, with only user-obtainable dependencies or harmless stand-ins, with CLI version, date and scope recorded |

The Owner-verified items of this release candidate come from one series of model-run tests on macOS (Apple Silicon,
Claude Code 2.1.334, 2026-12-06): the macOS package installed with its installer into an isolated configuration
directory, scratch projects, stand-in MCP servers, **not a clean machine**. They are listed in
[docs/runtime-verification-macos.md](docs/runtime-verification-macos.md). These tests used stand-in servers and
synthetic projects; they do not verify any engineering result. Independent review means a read-only review by the
Codex CLI that actually ran and returned an answer; otherwise the review is reported as **NOT PERFORMED**. Full
method: [docs/verification-methodology.md](docs/verification-methodology.md).

## Verified capabilities and limitations

| Area | Status |
|---|---|
| Plugin manifests and layout | Static-verified for orchestrator and verification (install from a local-directory marketplace into a scratch project); manifests validated with `claude plugin validate --strict` for electronics and control-systems on Claude Code 2.1.334 (macOS) |
| Discovery of all 14 agents and all skills after install (15 skills in the current tree); the orchestrator's allowlist names all resolve | The owner-verified run (macOS, Claude Code 2.1.334, isolated configuration, not a clean machine) was re-run on the final package build (14 agents, 15 skills) |
| Delegation across plugins; the orchestrator cannot start other agent types (`general-purpose`, `Explore`) | Owner-verified (public build), same scope |
| Tool access by role: orchestrator has no MCP tools; a wildcard grant (`mcp__ltspice__*`) admits every tool of a server you registered under that name; an ordinary session sees every registered server | Owner-verified (public build), same scope, with stand-in servers. No isolation of user-registered servers is claimed |
| Skill preloading (`skills:`) as a subagent; not preloaded as the main-thread agent; `${CLAUDE_PLUGIN_ROOT}` in agent and skill bodies | Owner-verified (public build), same scope. A cache installed from a remote repository was not tested |
| Orchestrator project start and `doctor` skill; verification workflow (NOT PERFORMED without Codex or consent or after a failed run; BLOCK after a working Codex run); behaviour with a missing engine | Owner-verified (public build), same scope, synthetic projects |
| Skills and agents on real engineering projects | UNVERIFIED |
| Mechanical planning, calculation and review workflow | Static-verified target; final tier assigned at release |
| CAD execution through a user-registered `cad` server (parts, assemblies, simulation, drawings) | UNVERIFIED |
| Motion-solver execution; any intermediary wrapper layer for a CAD product | Not supported (not shipped) |
| Circuit execution through any SPICE or LTspice MCP server, or file-based with a real LTspice run | EXPERIMENTAL / UNVERIFIED |
| MATLAB MCP execution, Simulink `model_*` tools, example scripts on the public build | UNVERIFIED |
| Codex review step (`codex exec -s read-only` with input closed, Codex CLI 0.157.0) | Owner-verified (public build) on macOS, one run on a synthetic plan; Windows form NOT TESTED |
| Windows (everything) | NOT TESTED (PowerShell scripts were parse-checked on macOS only) |
| Clean-machine install; installation from a remote GitHub repository; Intel Macs | NOT TESTED |
| Claude Code versions other than 2.1.334 | NOT TESTED |

Full table with explanations: [docs/capabilities-and-limitations.md](docs/capabilities-and-limitations.md).

## Security and permissions

- This repository does not start any MCP server automatically. MCP connection settings are provided as optional
  templates that you copy into your own project and approve yourself. No plugin ships a `.mcp.json`.
- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
  lists, not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start
  the session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main
  session can use every enabled server.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Your project files are processed by the AI provider you use with Claude Code, and by Codex if you run the
  optional review step.

Details: [docs/security-and-permissions.md](docs/security-and-permissions.md).

## Licensing and third-party attribution

- Own code and documents are licensed under the **Apache License 2.0** (see [LICENSE](LICENSE)).
- Third-party material that is included is Apache-2.0-licensed and is listed with its licence texts in
  [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) and [NOTICE](NOTICE): the electronics plugin ships modified copies
  of Apache-2.0 reference notes and example netlists with a change statement.
- MathWorks skills, toolkits and the MATLAB MCP Server are **not** included or relicensed. They are an external
  install from the official MathWorks repositories, under MathWorks' own terms.
- LTspice, MATLAB, Simulink and other product names are trademarks or marks of their respective
  owners. This project is independent and is **not affiliated with, endorsed by or sponsored by** any of them.
  Names are used only to describe compatibility.

## Documentation index

| Document | Content |
|---|---|
| [docs/architecture.md](docs/architecture.md) | Components, diagram (Mermaid and ASCII), design decisions |
| [docs/installation-windows.md](docs/installation-windows.md) | Windows x64 install (NOT TESTED) |
| [docs/installation-macos.md](docs/installation-macos.md) | macOS Apple Silicon install |
| [docs/quick-start.md](docs/quick-start.md) | First session walkthrough |
| [docs/plugins.md](docs/plugins.md) | What each plugin contains |
| [docs/external-dependencies.md](docs/external-dependencies.md) | Software you must supply |
| [docs/capabilities-and-limitations.md](docs/capabilities-and-limitations.md) | What works, what is unverified |
| [docs/verification-methodology.md](docs/verification-methodology.md) | Tiers, evidence classes, independent review |
| [docs/runtime-verification-macos.md](docs/runtime-verification-macos.md) | The macOS runtime tests: what was run, results, limits |
| [docs/security-and-permissions.md](docs/security-and-permissions.md) | Tool scoping, MCP, data handling |
