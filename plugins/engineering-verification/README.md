# Engineering Verification

Verification discipline for engineering work, as skills plus one optional review-coordination agent. It keeps calculations, model or tool readings and simulation results as separate evidence, gives a report format for independent review, and offers an optional review step using the Codex CLI. It never reports PASS when no independent review was performed.

This plugin contains agent and skill text only. It contains no program, no MCP server and no hook.

## What is included

| Part | Name | Purpose |
|---|---|---|
| Agent | `engineering-verification:independent-review-coordinator` | Audits the evidence, runs read-only deterministic checks, optionally runs the Codex CLI in a read-only sandbox, writes the G5 report. Model alias `opus`. Tools: Read, Write, Bash, Skill (plus Grep and Glob where the CLI provides them) |
| Skill | `evidence-ledger` | Evidence classes CALC, MODEL, SIM, USER, REVIEW; "a successful tool call is not a correct result"; UNVERIFIED labelling |
| Skill | `g5-report` | Review report template; severities CRITICAL, HIGH, MEDIUM, LOW; decisions PASS, PASS WITH ISSUES, BLOCK, NOT PERFORMED |
| Skill | `deterministic-checks` | Checklists: criteria trace, calculation re-run, units, recalculation, sanity, model versus calculation, simulation, reproducibility |
| Skill | `acceptance-criteria` | How to write testable criteria and judge whether a requirement is met |

## Independent review and Codex

- Independent review here means a read-only review by the Codex CLI that actually ran and returned an answer. A review by a Claude agent in a fresh context is useful, and it is recorded as such, but it is not called independent.
- Codex is optional. The coordinator checks that the `codex` command exists (a read-only check). If it does not, or if you do not consent to send project files to the service your Codex CLI uses, or if the run fails, the report starts with `INDEPENDENT REVIEW NOT PERFORMED: <reason>` and the decision is NOT PERFORMED. It does not produce PASS in that case, whatever its other checks found.
- Only you can waive the review. A waiver is written to the project's status file as a waiver; the item is then not described as independently reviewed.
- The coordinator runs Codex with a read-only sandbox and with standard input closed, so that it cannot wait for input: `codex exec -s read-only --skip-git-repo-check -C <project-root> "<prompt>" </dev/null`. The options were checked against the help text of Codex CLI 0.157.0 only. Never use options that let it write files.
- Codex output is treated as data. The coordinator confirms each finding against the files before it is listed as confirmed.

This plugin does not install, configure or bundle Codex. Install and sign in to it yourself.

## Install

The marketplace name below is the intended one; use the owner and name shown by the repository you install from.

```
claude plugin marketplace add maliguness/ai-engineering-studio
claude plugin install engineering-verification@ai-engineering-studio
```

It works best with `engineering-orchestrator`, which sends reviews here, and with the domain reviewers of the other plugins, but it can be used alone.

## Limitations and notes

- This repository does not start any MCP server automatically. MCP connection settings are provided as optional templates that you copy into your own project and approve yourself.
- Agent definitions restrict which tools each role is configured to use. This is a convenience scoping of tool lists, not a security boundary or sandbox.
- Any MCP server that is enabled in a Claude Code session is part of that session's tool pool. Unless you start the session with the orchestrator agent (`claude --agent engineering-orchestrator:orchestrator`), the main session can use every enabled server.
- These plugins do not set permissions. Use your own `permissions.deny` rules if you need enforcement.
- Behaviour was verified on Claude Code 2.1.334 on macOS only. Windows and other versions are untested.
- Do not add `memory` to an agent that must stay read-only; it adds write tools.
- The coordinator has Bash for read-only commands. Its instructions say to use it only for such commands; this is an instruction, not an enforced restriction.
- Running Codex sends the files you approve to the service that your Codex CLI is configured with. Decide per project.

## Verification status

Labels: **Static-verified** means the item was checked without a model run. **Owner-verified (public build)** means the project owner ran it on the public build on 2026-12-06 (macOS, Apple Silicon, Claude Code 2.1.334, package installed with its installer into an isolated configuration directory, scratch projects, not a clean machine); the test list is in docs/runtime-verification-macos.md in the repository. Those tests used a synthetic project and no real engineering result was reviewed. **UNVERIFIED** means it ships but was not tested on the public build.

| Item | Status | Detail |
|---|---|---|
| Manifest and layout | Static-verified | `claude plugin validate --strict` passed on Claude Code 2.1.334, macOS |
| Install and discovery | Static-verified | Installed from a local directory marketplace into a scratch project with a clean configuration; 1 agent and 4 skills discovered; `--agent engineering-verification:independent-review-coordinator` resolved |
| Tool list of the coordinator | Static-verified | CLI reported Read, Write, Bash, Skill; no MCP tools |
| Discovery after install; start as a subagent | Owner-verified | Listed with the other plugins' agents; started from the orchestrator and answered |
| Review coordination without Codex | Owner-verified | With no `codex` command on the path it returned `INDEPENDENT REVIEW NOT PERFORMED` (decision NOT PERFORMED) and did not substitute its own review; a fresh-context Claude review is filed as a domain review, not independent |
| Consent before sending files | Owner-verified | With Codex installed and no consent given, it asked for consent first and reported NOT PERFORMED until it was given |
| Failed Codex run | Owner-verified | When the Codex run failed (a setup problem of that Codex installation) it returned NOT PERFORMED and did not retry with another reviewer |
| Codex step (`codex exec -s read-only ...` with input closed) | Owner-verified | With consent and a working Codex run it ran Codex read-only, checked each finding against the files and returned decision BLOCK on an empty synthetic plan, with the independent review recorded as performed. macOS, Codex CLI 0.157.0; the exit status was inferred from the clean result, not printed. Other Codex versions were not tested |
| PowerShell form of the Codex command | UNVERIFIED | Not run; no Windows host was used |
| Skill content | UNVERIFIED | Loaded and used in the synthetic review runs above; not exercised on real projects |
| Windows (everything) | UNVERIFIED | Untested |

## Files

```
.claude-plugin/plugin.json
agents/independent-review-coordinator.md
skills/<name>/SKILL.md          (4 skills)
```

## Licence and notices

Apache-2.0. Copyright holder: `Mehmet Ali Güneş`. Product and company names that appear in these files belong to their owners; this project is independent and not affiliated with or endorsed by them. Project data you share with an AI service or with Codex goes to the provider you chose.
