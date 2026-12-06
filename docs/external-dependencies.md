# External dependencies

AI Engineering Studio **includes none** of the software on this page. Every item below is something you obtain,
license, install and (for MCP servers) register yourself. What an external product can do is a capability of that
product, not of this repository; this page keeps the two apart. Anything not tested with this release is labelled
UNVERIFIED.

## Summary

| Dependency | Needed for | Provided by | Included here? | Required? |
|---|---|---|---|---|
| Claude Code `>=2.1.334` | everything | Anthropic | No | Yes |
| Python 3 | mechanical calculation scripts (`python3 -I`, standard library only) and the platform helper scripts | You | No | Only for those parts; minimum version not yet determined |
| A CAD application of your choice | Optional, only for your own CAD tool route | You, with your own licence | No | No. Planning, calculation and review work without it |
| Your own CAD MCP server (`cad`) | A slot for a server you provide | You | No | No. UNVERIFIED. The `cad` configuration template is a placeholder only |
| LTspice | Circuit simulation | You | No | No. The guides are written for LTspice and general SPICE syntax |
| LTspice or SPICE MCP server (`ltspice`) | Executing netlists through tools | You | No | No. EXPERIMENTAL / UNVERIFIED |
| MATLAB and Simulink | The control-systems plugin | You, with your own MathWorks licence | No | Yes for any execution |
| MATLAB MCP Server (`matlab`) | Running MATLAB from the agents | MathWorks (official upstream), installed by you | No | Yes for any execution |
| Simulink Agentic Toolkit | The `model_*` tools used by `simulink-engineer` | MathWorks, installed by you | No | Only for Simulink model work |
| MATLAB Agentic Toolkit and official MathWorks skills | Optional skills the agents may load by name | MathWorks, installed by you | No | No |
| Codex CLI | Independent review step | You (install and sign in yourself) | No | No. Without it: independent review NOT PERFORMED |
| Perplexity MCP server | Optional research route | You | No | No |
| Parallels Desktop and a Windows 11 ARM VM | Reaching a Windows-only CAD application from an Apple Silicon Mac | You | No | No. Only for the unverified CAD route |

## Claude Code

Version 2.1.334 or newer is declared in every plugin manifest. All observed behaviour is from 2.1.334 on macOS.
Other versions and Windows were not tested.

## CAD application and your own MCP server

- The mechanical plugin is CAD-independent method content. It ships no CAD tools and no MCP server, and the
  planning, calculation and review workflow does not need CAD software.
- CAD-specific content is not part of this release. If you want an agent to read from a CAD system, you register
  your own MCP server under the fixed name `cad` (outside the plugin) and add only read-only inspection tools of
  that server to the agent's tool list yourself. Review the server's complete tool list first: a server can expose
  write operations and macro or script execution that a policy-restricted setup would block. Never enable macro or script execution tools for
  these agents.
- The mechanical agents label any value obtained from such a server as "tool-reported, not independently
  verified". CAD execution through such a server is UNVERIFIED.
- Some CAD applications are Windows applications. On Windows you register the server directly; on an Apple Silicon
  Mac you need your own Windows 11 ARM virtual machine and a launcher command of your own. Neither route is
  provided or tested here, and a Windows 11 ARM VM is not native Windows x64.
- The licence terms of your CAD application and of your server are yours to check.

## LTspice and SPICE MCP servers

- LTspice is a product of Analog Devices, Inc. You need your own installation and you accept the vendor's licence
  terms yourself. LTspice runs natively on macOS and on Windows; the guides contain no platform-specific commands.
- No MCP server is bundled, registered by default, or recommended as verified. Without one, the agents work
  **file-based**: they write netlists and tell you how to run them, and you return logs and exported data.
- Register a server under the fixed name `ltspice` so the agents' `mcp__ltspice__*` tool names match. Tool names
  differ between servers, so the agents read their own tool list and map it to the capabilities in the plugin's
  `guides/COMMON_RULES.md`. The general Claude Code form is
  `claude mcp add --scope project ltspice -- <command-of-your-server> <arguments>`; it was not tested with any
  LTspice server.
- Community projects that describe themselves as LTspice or SPICE servers, as stated by each project's own
  repository page. They were **not verified, not installed and not tried**; check licence, platform, file access
  and network behaviour yourself. This list is not a recommendation.

| Project | Licence as stated by the project | Platform and notes as stated by the project |
|---|---|---|
| Cognitohazard/ltspice-mcp | GPL-3.0 | LTspice and ngspice; Windows, WSL2, Linux/Wine |
| oniondas/SpiceMCP | MIT | LTspice on Windows; ngspice elsewhere |
| doublesecretlabs/dsl-ltspice-mcp | MIT | batch mode; Windows x64 and ARM64 |
| guirguispierre/ltspice-agents | MIT | ngspice by default; bring your own LTspice binary |
| AbiyuLingga/LTSpice-MCP | MIT | command-line tool and stdio server |

No candidate was confirmed for native macOS LTspice in batch mode.

## MATLAB, Simulink and MathWorks tooling

MathWorks software, skills, toolkits and the MCP server are not included, not downloaded by the plugin and not
relicensed. You obtain them from the official repositories under MathWorks' own terms:

| Component | Source | Needed for |
|---|---|---|
| MATLAB and Simulink | MathWorks, with your own licence | Everything in the module |
| MATLAB MCP Server (official) | `https://github.com/matlab/matlab-mcp-server` | Running MATLAB code from the agents (`mcp__matlab__*` tools) |
| Simulink Agentic Toolkit (official) | `https://github.com/matlab/simulink-agentic-toolkit` | The model inspection and editing tools (`model_*`) that the server loads as an extension |
| MATLAB Agentic Toolkit (official, optional) | `https://github.com/matlab/matlab-agentic-toolkit` | MATLAB skills the agents can load by name |
| Simulink skills repository (official, optional) | `https://github.com/simulink/skills` | One additional Simulink skill |

Points to know, as stated by MathWorks and repeated in the plugin guide:

- The MCP server is meant for local use by one person with that person's own MATLAB. Do not host one server
  instance for a group.
- The server can send anonymised usage data to MathWorks unless you opt out. Keep `--disable-telemetry=true`
  (the registration example sets it). Remove it only if you accept collection.
- Each upstream repository carries its own licence file, with notice-retention conditions and a limitation to use
  together with MathWorks products and services. If you redistribute a MathWorks file, you are responsible for
  meeting those requirements.
- Register the server under the fixed name `matlab`. Without the server the agents can still write scripts, but
  nothing is executed and every result is reported as not executed. Without the Simulink toolkit extension the
  `model_*` tools are missing and `simulink-engineer` cannot build or inspect models.
- Tasks that depend on another MathWorks product return `BLOCKED` or `DEFERRED` with a list of needed products.
- Whether the server starts MATLAB at session start or on first use was not measured for this package; register
  it only in projects that need it.

The full registration steps and the setup check are in the control-systems plugin's
`guides/install-and-dependencies.md`.

## Codex CLI

- Optional. The `independent-review-coordinator` checks that the `codex` command exists. It runs Codex with a
  read-only sandbox and with standard input closed:
  `codex exec -s read-only --skip-git-repo-check -C <project-root> "<prompt>" </dev/null`.
- The options were read from the help text of Codex CLI 0.157.0. One review run to a result was observed on macOS
  on a synthetic plan (see [runtime-verification-macos.md](runtime-verification-macos.md)); other Codex versions
  were not tested, and the PowerShell form of the command is UNVERIFIED.
- Running Codex sends the files you approve to the service that your Codex CLI is configured with. Decide per
  project. You install and sign in to Codex yourself; the plugin does not bundle or configure it.
- If Codex is missing, if you do not consent, or if the run fails, the report states
  `INDEPENDENT REVIEW NOT PERFORMED: <reason>`.

## Perplexity MCP server (optional research route)

- Not shipped, no key. It is available only if you installed and approved a Perplexity MCP server of your own.
- The orchestrator agent is configured without MCP tools, so in a session started with
  `--agent engineering-orchestrator:orchestrator` Perplexity tools are **not visible** to it. The `research` skill
  uses the built-in web search and fetch tools by default. To use Perplexity, run the skill in a session that
  exposes those tools, or copy the orchestrator agent file under another name and adjust its tool lists on your own
  responsibility.
- If you ask for Perplexity and its tools are not visible, the skill says so and offers the built-in tools instead.
- The route is UNVERIFIED: no Perplexity server was installed or run.

## Third-party reference material that is included

Not a runtime dependency, but part of the tree: the electronics plugin ships modified copies of Apache-2.0
reference notes and example netlists.
Licence texts and change statements are in [NOTICE](../NOTICE) and
[THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md).

## Trademarks

LTspice, MATLAB, Simulink and the other product names on this page are trademarks or marks of their
respective owners and are used only to describe compatibility. This project is independent and is not affiliated
with, endorsed by or sponsored by any of them. No product, licence or MCP server of those vendors is included.
