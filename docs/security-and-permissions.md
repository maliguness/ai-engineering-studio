# Security and permissions

This page states what the plugins and installer scripts do and do not do about security. The short version:
**these plugins narrow what each agent role is configured to use; they do not isolate anything and they set no
permissions.** If you need enforcement, you must configure it yourself.

Behaviour described here was observed on Claude Code 2.1.334 on macOS, in an isolated test configuration, in
scratch projects, with harmless stand-in MCP servers (see [runtime-verification-macos.md](runtime-verification-macos.md)).
It was not observed on a clean machine. Windows and other versions are untested.

## 1. Statements that apply to the whole repository

1. This repository does not start any MCP server automatically. MCP connection settings are provided as optional
   templates that you copy into your own project and approve yourself.
2. Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool
   lists, not a security boundary or sandbox.
3. Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start
   the session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main
   session can use every enabled server.
4. Claude Code ignores `mcpServers`, `hooks` and `permissionMode` in plugin agent files, so plugin agents cannot
   carry their own MCP servers.
5. Use `--agent` rather than the `agent` setting: a misspelled `agent` value in settings silently falls back to
   the default agent with all tools.
6. These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
7. Behaviour was verified on Claude Code 2.1.334 on macOS only (not on a clean machine). Windows and other versions are untested.
8. Do not add `memory` to an agent that must stay read-only; it adds write tools.

## 2. MCP servers

- **No plugin ships a `.mcp.json`, and none registers a server.** Plugin-level MCP servers would start
  automatically for every project in which the plugin is enabled, without an approval prompt, and their tools
  would join the one session-wide tool pool. Because that cannot be isolated per agent, this release does not use
  it.
- Instead, the platform packages provide **configuration templates** (`ltspice`, `matlab`, `cad`) with
  placeholders only: no real paths and no server code. You copy one into your own project. A new project-level
  server is listed as "Pending approval" and does not start until you approve it. `claude mcp list` starts the
  servers, so run it only for servers you intend to start.
- Server names are fixed (`cad`, `ltspice`, `matlab`) because the agents refer to tools named `mcp__<server>__*`.
- A working directory cannot be set with `cwd` or `workdir` in an MCP entry (Claude Code ignores both); pass it
  as an argument or environment variable of the server.
- The installers, the uninstallers and the doctor scripts never write MCP settings. The doctor only reads the text
  of the project `.mcp.json` to report whether entries named `cad`, `ltspice` and `matlab` exist and whether
  `<PLACEHOLDER>` values remain.
- **Distribution rights, licence terms, safety and behaviour of an MCP server, and of the product behind it, are
  your responsibility.** Check what the server's tool list exposes before you register it. A plain server may
  expose write operations and macro or script execution.

## 3. What an agent tool list does and does not do

What was observed:

- For a main-thread agent, a `tools` allowlist narrows the resolved tool list to exactly the listed tools,
  including MCP tools listed by name or by server wildcard, and `disallowedTools: mcp__*` removes all MCP tools.
  The orchestrator is configured this way: no shell and no MCP tools.
- A session started without `--agent` is unrestricted. The agent restriction exists only while that agent is the
  main-thread agent of the session.
- The orchestrator's delegation allowlist works: asked to start the built-in `general-purpose` agent and `Explore`,
  it was refused with an error that lists only the plugin agents (RT-03). From the orchestrator, only the listed
  agents are reachable.
- Subagents started by the orchestrator get the tool list of their own agent file. The orchestrator's restrictions
  (no shell, no MCP tools) are not inherited by them (RT-02, RT-04c).
- The orchestrator could not call the tools of the registered stand-in servers. Subagents whose list names explicit
  `mcp__matlab__` tools, or lists no MCP tools, did not receive the stand-in tools. A subagent that lists
  `mcp__ltspice__*` received every tool of the stand-in server registered under that name (RT-04).
- An ordinary session, and its built-in `general-purpose` subagent, can see and call every MCP server the user
  registered (RT-04d). The plugin cannot restrict that and ships no MCP server.

Consequence: plugin agents hold only the tools their lists grant, and that is all. **No isolation of
user-registered MCP servers from other sessions or other agents is claimed.** A wildcard entry such as
`mcp__ltspice__*` admits every tool of a server the user registered under that name; check the server's tool list
before you register it.

What was **not** established:

- Behaviour on Claude Code versions other than 2.1.334, on Windows, or on a clean machine.
- Behaviour of a plugin cache installed from a remote repository (the tests read the marketplace in place from
  the extracted package).

What a tool list never does:

- It does not stop an MCP server process from running or other agents, or the main session, from calling the same
  tools (observed: an ordinary session and its built-in subagent called a stand-in server's tool).
- It does not make a role's rules technical locks. "One writer per file", "one MATLAB agent at a time", "only the
  simulink-engineer edits `.slx` files" and "use Bash only for read-only commands" are instructions the agents
  follow. For example, the electronics builder and simulation engineer list `mcp__ltspice__*`, which admits every
  tool of a registered `ltspice` server.

## 4. Code execution and write access

| Where | What can happen | What this repository does about it |
|---|---|---|
| MATLAB server tools `evaluate_matlab_code` and `run_matlab_file` | Run arbitrary MATLAB code with your MATLAB privileges | The agent rules (`guides/agent-rules.md`, section 2) are instructions to the agents, not restrictions imposed by the server |
| A CAD MCP server (your own) | May expose write operations and macro or script execution | The mechanical agents list no CAD tools. If you add tools, add only read-only inspection tools, review the server's full tool list first, and never enable macro or script execution tools |
| `Bash` in some agents | Three mechanical planners (`requirements-and-design-planner`, `assembly-planner`, `simulation-planner`), the electronics `circuit-builder` and `circuit-simulation-engineer`, and the `independent-review-coordinator` have a shell tool | The coordinator's instructions limit it to read-only commands and no file writes through Bash; this is an instruction, not an enforced restriction. The orchestrator, `drawing-planner`, `design-reviewer`, `circuit-planner`, `circuit-reviewer` and the three control-systems agents are configured without a shell tool |
| `Write` and `Edit` | Agents that own files write project artefacts | Each file has one owner role; a reviewer never edits the work it reviews. Procedural, not enforced |
| Codex CLI step | Reads named files and sends their content to the service your Codex CLI is signed in to | Runs with a read-only sandbox and closed standard input; asks for your consent first, naming the files; never uses options that let it write. Observed on macOS with Codex CLI 0.157.0: the coordinator asked for consent before sending files, and ran `codex exec -s read-only ...` with input closed (RT-08b, RT-08d). The read-only setting is the one Codex applies; this repository does not enforce it |

## 5. The installer scripts

The scripts live under `platform/windows/` (PowerShell, **NOT TESTED**, statically reviewed only) and
`platform/macos/` (zsh or bash). Read them before you run them. As documented:

- They register the repository folder as a Claude Code marketplace named `ai-engineering-studio` and install the
  plugins you choose, at user or project scope. The marketplace is read in place from the folder you extracted, so
  keep that folder while the plugins are installed.
- `--dry-run` / `-DryRun` prints every change without making it. Use it first.
- They honour `CLAUDE_CONFIG_DIR`, so you can try them against a throwaway configuration directory.
- They never change the PowerShell execution policy. `-ExecutionPolicy Bypass` on the command line applies to that
  single process only. They never unblock downloaded files for you.
- They never write MCP settings, never overwrite your `.mcp.json`, and never touch your project files.
- The uninstallers remove only plugins installed from the `ai-engineering-studio` marketplace at the chosen scope,
  and the marketplace registration only for a full user-scope removal when nothing of ours remains.
- The doctor scripts are read-only.

Verify the archive you downloaded comes from the repository you trust before running anything from it.

## 6. Plugin activation

Enabling a plugin is the unit of activation: its agents and skills are registered, and any hooks or MCP servers it
declares would start without a further prompt. No plugin in this repository ships an MCP server, and the
orchestrator and verification READMEs state that those plugins contain no program and no hook. Install only
plugins you trust, and read agent and skill files before enabling them, as for any plugin.

## 7. Data handling

- Your project files, netlists, scripts and notes are processed by the AI provider you use with Claude Code. If
  you run the optional Codex review, the files you approve are sent to the service your Codex CLI is configured
  with. Decide per project.
- The orchestrator and some planners have web search and fetch tools. The `research` skill tells the agent to
  send only general engineering terms to outside services and never text from `00-brief/`, file names, names of
  people or institutions, or project identifiers. Nothing technical enforces that.
- The MATLAB MCP Server can send anonymised usage data to MathWorks unless you opt out. The registration example
  uses `--disable-telemetry=true`; keep it unless you accept collection. MathWorks limits the server to local use
  by a single person; do not expose one instance to others.
- The repository contains no credentials and asks for none. Do not put secrets or personal data in project files
  that you share with an AI service.

## 8. Hardening checklist (your choices)

- Start sessions with `claude --agent engineering-orchestrator:orchestrator` rather than relying on the `agent`
  setting, and check the available tools if a session looks unrestricted.
- Register only the engine servers you need, only in the projects that need them (a project-level entry needs your
  approval), and check each server's full tool list.
- Add your own `permissions.deny` rules for tools you never want used. The plugins cannot set them for you.
- Keep Claude Code up to date and note that behaviour was observed on 2.1.334 only.
- Keep backups of any `.mcp.json` before editing it; the scripts never edit it for you.

## 9. Reporting a vulnerability

See [SECURITY.md](../SECURITY.md) at the repository root.
