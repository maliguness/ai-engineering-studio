# Security policy

## Supported versions

| Version | Status |
|---|---|
| 0.1.x | Release candidate. Security reports are accepted; fixes are made on a best-effort basis, with no response-time commitment. |

## Scope

This repository contains text (agent definitions, skills, guides, templates), example files, optional MCP
configuration templates, and installer, uninstaller and diagnostic scripts for macOS (shell) and Windows
(PowerShell). It contains no compiled program and starts no MCP server by itself.

In scope for a report:

- A script under `platform/` that does something other than what its documentation says: writes outside the intended
  Claude Code configuration, overwrites or deletes user files, changes system-wide settings (for example an execution
  policy), sends data over the network, or runs a downloaded file.
- A configuration template under `platform/*/config-templates/` that would register a server with broader access than
  documented, or that contains a credential, token or personal path.
- A secret, credential, personal data or private path accidentally committed to the repository or to a release archive.
- Agent or skill text that instructs an agent to bypass a stated safety rule, exfiltrate project data, or run
  destructive commands without the user's consent.
- A third-party component included in the repository with a known vulnerability or an unmet licence obligation.

Out of scope:

- Vulnerabilities in Claude Code, MATLAB, Simulink, LTspice, your CAD application, the Codex CLI or any MCP server that you
  install yourself. Report those to their vendors or maintainers.
- The fact that MCP servers you enable can execute code with your user privileges (for example MATLAB code
  evaluation). Agent definitions only scope the tool lists of agents; this is a convenience, not a security boundary or
  sandbox. Use your own permission rules if you need enforcement.
- Results of AI-generated engineering work. Verify every engineering result independently; this project does not
  guarantee correctness.

## How to report

Please report privately and do not open a public issue for a suspected vulnerability.

Use the private security advisories of the GitHub repository `maliguness/ai-engineering-studio` (the "Report a vulnerability"
function on the repository's Security tab; it must be enabled in the repository settings). No e-mail address is published for this purpose.

Include: the affected file and version or commit, what you observed, the steps to reproduce, and the impact you expect.
Do not include real credentials or other people's data in a report; describe where they are instead.

## What to expect

Reports are read on a best-effort basis. If a report is accepted, the fix is released in a new version and noted in
[CHANGELOG.md](CHANGELOG.md). Please allow reasonable time for a fix before public disclosure.
