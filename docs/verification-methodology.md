# Verification methodology

There are two different things called "verification" in this project, and this page covers both:

1. **How the repository itself is labelled**: the four tiers that say what was actually checked on the public
   build.
2. **How the plugins verify engineering work**: evidence classes, deterministic checks, acceptance criteria and
   the G5 independent review.

## 1. Tiers for this repository

| Tier | Meaning |
|---|---|
| `Not supported` | Not shipped, or not intended to work |
| `UNVERIFIED` | Ships, but was not tested on the public build. The README says so |
| `Static-verified` | Checked without a model run: `claude plugin validate --strict` and lints pass; install and discovery in a scratch project; the tool list as resolved by the CLI. This is not a test of results |
| `Owner-verified (public build)` | A test by the project owner on the public build, in a scratch project, with only user-obtainable dependencies or harmless stand-ins; the record names the CLI version, the date and the scope (what was and was not part of the setup, for example an isolated configuration directory, stand-in servers, not a clean machine) |

Rules for using the tiers:

- A tier describes the **public build**, not the product behind it. A result obtained in a private development
  setup never raises a public tier.
- Windows has its own label. Anything not run on a native Windows x64 machine is `NOT TESTED`, and the PowerShell
  scripts, which were only reviewed by hand, have unverified runtime compatibility.
- The macOS statements apply only to Apple Silicon with Claude Code 2.1.334 and only to what was actually tested.
  Other architectures and CLI versions are untested.
- `Owner-verified` rows in this release candidate come from one series of model-run tests on macOS (Apple
  Silicon, Claude Code 2.1.334, 2026-12-06), described in [runtime-verification-macos.md](runtime-verification-macos.md).
  Their scope: the macOS package installed with its installer into an isolated configuration directory, scratch
  projects, stand-in MCP servers named `matlab`, `cad` and `ltspice`, not a clean machine. They test behaviour of
  the plugins as Claude Code configuration, not engineering results.
- A claim that cannot be traced to a recorded check carries `UNVERIFIED`. The plugin READMEs and the
  [capabilities table](capabilities-and-limitations.md) list each item with its tier.

### What the static checks consisted of

On Claude Code 2.1.334 (macOS, Apple Silicon): `claude plugin validate --strict` on the marketplace and on plugin
folders; installation from a local-directory marketplace into a scratch project with a clean configuration;
discovery of agents and skills; resolution of `--agent <plugin>:<agent>`; the tool list each main-thread agent is
given, as reported by the CLI. None of these checks calls a model.

### What the runtime tests consisted of

The model-run tests of 2026-12-06 (RT-01 to RT-09 in [runtime-verification-macos.md](runtime-verification-macos.md))
covered discovery of all plugin agents and skills, routing and the delegation allowlist, MCP tool access by role,
skill preloading, `${CLAUDE_PLUGIN_ROOT}` expansion, the orchestrator's project start and `doctor` skill, the
verification workflow with and without Codex, and the behaviour of agents when an external dependency is missing.
They used stand-in servers and synthetic projects; they do not verify any engineering result. What a model run
did not cover stays `UNVERIFIED` or `NOT TESTED`: real LTspice, MATLAB, Simulink or CAD execution, a clean-machine
install, installation from a remote repository, other Claude Code versions, Intel Macs and everything on Windows.

## 2. How the plugins verify engineering work

### 2.1 Evidence classes

The `evidence-ledger` skill keeps five classes of evidence apart. One class never stands in for another.

| Class | Meaning | Example |
|---|---|---|
| CALC | Hand or script calculation from stated inputs | Volume from the dimensions; expected gain from component values |
| MODEL | A reading taken from the model or tool state | Reported mass, parsed netlist, workspace variable, feature list |
| SIM | Output of a solver or simulation | Von Mises stress, node voltage waveform, step response |
| USER | A value or observation supplied by you | A measurement on your own screen |
| REVIEW | An observation by a reviewer | An inspection note; a Codex finding that was reproduced |

Two principles run through all of it:

- **A successful tool call is not a correct result.** "The command returned OK" proves the command ran, not that
  the geometry, circuit, model or number is right. It is checked against an expectation from a different source.
- **Different questions need different evidence.** A simulation result does not prove a model's mass; a model's
  mass does not prove a stress margin. When two classes disagree, the difference is reported, not resolved by
  picking the convenient one.

Each ledger row records the claim, its class, a source someone else can repeat, the value with its unit, the
expected value and which class it came from, the difference, and a state: `VERIFIED` (compared with an
expectation from a different class or an independent method, within tolerance), `UNVERIFIED` (not compared) or
`DISCREPANCY` (compared and outside tolerance; stays visible until resolved). Values derived by a tool from other
results are labelled derived and checked by hand once. A step that could not run because software or a server is
missing is "not executed", and its expected results are "not checked".

### 2.2 Deterministic checks and acceptance criteria

The `deterministic-checks` skill provides checklists for criteria trace, calculation re-run, units, recalculation,
sanity checks, model versus calculation, simulation checks and reproducibility. The `acceptance-criteria` skill
describes how to write testable criteria and judge whether a requirement is met. In G1, every must-requirement
needs a verification method and an acceptance criterion. In G4, every planned check ran and passed, or is listed
as UNVERIFIED with the reason. Critical values are recomputed with a method different from the one used in the
model.

### 2.3 Independent review (G5)

**Independent review means a read-only review by the Codex CLI that actually ran and returned an answer.**

- A review by a Claude agent in a fresh context is useful engineering review. It is recorded under "Domain review
  (fresh context, not independent)" and is not called independent, because it cannot raise a NOT PERFORMED
  decision to a pass.
- The `independent-review-coordinator` audits the evidence, runs read-only checks and, if the `codex` command
  exists and you consent to sending the named project files to the service your Codex CLI uses, runs Codex in a
  read-only sandbox with standard input closed. It treats Codex output as data and marks each finding CONFIRMED,
  NOT REPRODUCED or UNVERIFIED after checking it against the files.
- **If the review did not run** (Codex missing, no consent, run failed, output unusable), the report's first line
  is `INDEPENDENT REVIEW NOT PERFORMED: <reason>` and the decision is `NOT PERFORMED`. No other evidence can turn
  this into a PASS.
- Only you can waive G5. A waiver is written to `STATUS.md` as "G5 waived by user, independent review NOT
  performed", with date and reason. It is never recorded as a pass, and the item is not described as
  independently reviewed.

Decisions and severities follow the `g5-report` skill:

| Decision | Rule |
|---|---|
| PASS | An independent review was performed; every must-requirement is traced to evidence; no CRITICAL, HIGH or MEDIUM finding is open |
| PASS WITH ISSUES | An independent review was performed; no CRITICAL or HIGH finding is open; MEDIUM or LOW findings remain, each with an owner |
| BLOCK | A CRITICAL or HIGH finding is open, or a must-requirement has no evidence |
| NOT PERFORMED | No independent review ran |

Severities are CRITICAL, HIGH, MEDIUM and LOW. A BLOCK sends each finding to the role that owns the artefact, then
G4 again, then a fresh review round written to a new file; earlier reports are kept. A finding that survives two
rounds is escalated to you. An unclear result is BLOCK, not PASS.

Domain reviewers (`design-reviewer` for mechanical, `circuit-reviewer` for electronics) are read-only and never fix
what they review.

### 2.4 What is not verified about the review step itself

The Codex options were read from the help text of Codex CLI 0.157.0, and one run to a result was observed on macOS
on a synthetic plan (RT-08d; the exit status was inferred from the clean result, not printed). The PowerShell form of
the command was not tested. The coordinator has a Bash tool and its instructions restrict it to read-only commands;
that restriction is an instruction, not an enforced limit. The four observed runs (no Codex, no consent, failed
Codex run, working Codex run) behaved as the agent text specifies; they involved no real project, so a review of real
engineering work is `UNVERIFIED`.

## 3. Reading a verification claim in this repository

1. Find the tier. If there is none, treat the claim as `UNVERIFIED`.
2. Check the platform. Only macOS on Apple Silicon with Claude Code 2.1.334 has any recorded checks, and the runtime
   tests were not run on a clean machine.
3. Check whether the item needed a model run or an external product. If it needed an external product (a simulator,
   MATLAB, a CAD system), it is `UNVERIFIED` unless the plugin README says otherwise; the runtime tests used
   stand-in servers. If it needed only a model run, look for an `RT-` identifier in the plugin README.
4. In a project, read the first line of a G5 report before its decision.
