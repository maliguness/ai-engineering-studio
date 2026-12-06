---
name: artefact-contract
description: Project folder layout, file names, ID schemes and STATUS.md rules shared by all engineering agents. Use before creating, editing or reading project files, and when checking that a project folder is complete.
---

# Artefact contract

Every project lives in one folder. Agents find each other's work by these names, so do not rename them. Blank starting files are in `${CLAUDE_PLUGIN_ROOT}/templates/project/` (see the `new-project` skill).

## Folder layout

```
<project-root>/                  default parent folder: projects/<year>-<short-name>/
  STATUS.md                      gate states, approvals, open findings (orchestrator writes)
  00-brief/                      the user's inputs; never modified, never sent to external services without asking
  01-requirements.md             G1 (planner)
  02-design-plan.md              G2 (planner)
  03-calculations/               G2 and later: CALC-nn-<topic>.md plus optional scripts
  04-implementation-log.md       G3 (implementer): one section per item
  05-verification.md             G4 (implementer): one section per item
  reviews/<item>-G5.md           G5 (reviewer): one report per item and round
  deliverables/                  final files and the delivery checklist
```

Paths in the project use forward slashes in the documents; agents translate for the platform they run on.

## Ownership
| File or folder | Written by | Read by |
|---|---|---|
| `STATUS.md` | orchestrator | everyone |
| `00-brief/` | user | everyone, read-only |
| `01-requirements.md`, `02-design-plan.md` | planner role | all |
| `03-calculations/` | planner, analysis roles | all |
| `04-implementation-log.md` | implementer for the item | reviewer, orchestrator |
| `05-verification.md` | implementer for the item | reviewer, orchestrator |
| `reviews/` | reviewer only | all |
| `deliverables/` | orchestrator with the user | user |

A role writes only the files it owns. A reviewer never edits the work it reviews. A new revision of an item is a new name or version, never an overwrite.

## ID schemes
| Prefix | Meaning | Where defined |
|---|---|---|
| `REQ-<type>-nn` | requirement; type letters F, G, P, M, D, S, E | `01-requirements.md` |
| `ASSUMPTION-nn` | labelled assumption; needs the user's approval | `01-requirements.md`, `02-design-plan.md` |
| `Q-nn` | open question to the user | `01-requirements.md` |
| `CALC-nn` | calculation | `03-calculations/` |
| `I-nn` | interface between two items | `02-design-plan.md` |
| `ITEM-nn` | a unit that goes through G3 to G6 | `02-design-plan.md` |
| `F-nn` | review finding | `reviews/` |
| `EV-nn` | evidence ledger row | `05-verification.md` |

IDs are never reused. A withdrawn ID is marked withdrawn, not deleted.

## Required content of each file
- `01-requirements.md`: source of the brief, summary, requirement table (ID, type, statement, source location, given or derived, verification method, acceptance criterion, priority), critical values (symbol, value, unit, source, tolerance, affected items), assumptions awaiting approval, open questions with answers, deliverables, capability mapping (what can be done with the installed tools, what is planning-only, what the user must do by hand), gate result.
- `02-design-plan.md`: traceability from requirements, alternatives and decision matrix with the reasoning, architecture and interfaces, parameter table (value, unit, source, tolerance), calculation index, per-item plan, expected check values, deviations and unavailable capabilities, risk register, review plan, list of points for approval, status `READY FOR APPROVAL` or `BLOCKED - <reason>`.
- `03-calculations/CALC-nn-<topic>.md`: purpose, inputs with sources and units, method and reference, steps, result with units, sanity check, limits of validity.
- `04-implementation-log.md`: per item: approved plan reference, tool or environment, numbered steps with key arguments and short result, deviations (each with who approved).
- `05-verification.md`: per item: evidence ledger (see `engineering-verification:evidence-ledger`), checks table, items that could not be verified and why, deviations, status `READY FOR REVIEW` or `BLOCKED - <reason>`.
- `reviews/<item>-G5.md`: format in `engineering-verification:g5-report`.

## STATUS.md rules
- One gate table for G1 and G2, one row per item for G3 to G6.
- Each closed gate has a date and a pointer to the evidence file.
- User approvals are quoted briefly with date and scope. An approval covers only what was named.
- Waivers are written as waivers (for example "G5 waived by user, independent review NOT performed").
- Open CRITICAL and HIGH findings are listed at the bottom with owner and file.
- UNVERIFIED items are listed so they cannot be forgotten at G6.

## Numbers and units
- Every number carries a unit. Keep the full-precision value where it was computed; round only when presenting.
- State the unit system of the project once, in `01-requirements.md`.
- Keep inputs that came from the user's brief separate from derived values and from assumptions.

## Sensitive data
- Files in `00-brief/` and the user's project data are not sent to outside services, and web queries contain only general engineering terms, not brief text.
- No secrets, access tokens or personal data in project files.
