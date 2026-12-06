---
name: gate-process
description: General six-gate process (G1 requirements, G2 design approval, G3 implementation, G4 verification, G5 independent review, G6 user acceptance) for engineering projects. Use before starting, advancing, closing or reopening any gate, or when the user asks how the workflow runs.
---

# Gate process (G1 to G6)

The process is domain-neutral. An "item" is the unit that goes through the gates: a mechanical part or assembly, a circuit, a script or model, a controller design. A project has one or more items. Each item passes G3 to G6 on its own; G1 and G2 may cover several items.

## Overview

| Gate | Name | Owner role | Output (see `artefact-contract`) | Passes when |
|---|---|---|---|---|
| G1 | Requirements review | planner | `01-requirements.md` | Every must-requirement has a verification method and an acceptance criterion; every critical value has a source, an `ASSUMPTION-nn` or a `Q-nn`; open questions were put to the user |
| G2 | Design review and approval | planner (plus consulted specialists) | `02-design-plan.md`, `03-calculations/` | The user explicitly approves the plan; the approval is written to `STATUS.md` with date and scope |
| G3 | Implementation | implementer (single writer) | `04-implementation-log.md` and the item's files | Work matches the approved plan; any deviation was approved first |
| G4 | Verification | implementer, using `engineering-verification` skills | `05-verification.md` | Every planned check ran and passed, or is listed as UNVERIFIED with the reason |
| G5 | Independent review | reviewer outside the producing team | `reviews/<item>-G5.md` | No open CRITICAL or HIGH finding and the review was actually performed |
| G6 | User acceptance | user | `STATUS.md` | The user explicitly accepts the item |

## Rules that apply to every gate
1. Gates run in order. A gate may be reopened, never skipped.
2. The orchestrator updates `STATUS.md` at the end of every gate and gives the user a short summary and the next step.
3. Values are never invented. Missing or ambiguous inputs become questions (`Q-nn`) or labelled assumptions (`ASSUMPTION-nn`) that wait for the user.
4. A plan change after approval, a new assumption, or a new external dependency sends the item back to G2.
5. One writer at a time per artefact set and per external application.
6. Calculation results, readings from a model or tool, and simulation results are kept as separate evidence. A tool call that returned success is not proof that the result is right.
7. Anything not checked is labelled UNVERIFIED. An unrun check is never reported as passed.

## G1 requirements review
- Planner extracts requirements from the user's brief into a table with an ID, type, statement, source location, whether the value is given or derived, verification method, acceptance criterion and priority (must, should, could).
- Requirement types: F functional, G geometric or structural, P performance, M material or manufacturing, D deliverable, S standard or method, E evaluation or grading.
- Use `engineering-verification:acceptance-criteria` to make criteria measurable.
- Open questions go to the user in one batch with the reason each one matters. Answers are written into the requirements file.
- Result is `READY` or `BLOCKED - <reason>`.

## G2 design review and approval
- Planner proposes alternatives with a decision matrix, the architecture, a parameter table (value, unit, source, tolerance), calculations (`CALC-nn`), item implementation plans, a risk register and a verification plan.
- Specialists may be consulted in parallel for their part (for example assembly degrees of freedom, analysis plan, drawing requirements). They write to separate files.
- The orchestrator presents the plan and asks for explicit approval of: the concept, critical values, materials or components, assumptions, deviations from the brief, and capabilities that are unavailable or unverified.
- The approval text and scope go to `STATUS.md`. A change request returns to the planner and needs approval again.

## G3 implementation
- Precondition: recorded G2 approval and a working environment that the user prepared.
- One implementer works on the item. If something outside the approved plan is needed, the implementer stops and asks through the orchestrator.
- Every step is logged: what was done, with which tool, key arguments, short result.
- Revisions use a new name or version, never an overwrite of the previous one.

## G4 verification
- The implementer runs the planned checks and records expected value, measured value, difference and result for each. Typical checks are listed in `engineering-verification:deterministic-checks`.
- A failed check returns the item to G3 with a new revision.
- Independently recompute at least the critical values from the inputs, with a method different from the one used in the model.
- The result is `READY FOR REVIEW` or `BLOCKED - <reason>`.

## G5 independent review
- The reviewer did not produce the work, starts with a fresh context, and is read-only on the work under review. It does not fix what it finds.
- Report format and decision rules: `engineering-verification:g5-report`. Decisions: PASS, PASS WITH ISSUES, BLOCK, NOT PERFORMED.
- A domain reviewer agent working in a fresh Claude context is a useful engineering review. It is not an independent review in the sense of this process unless the report states how independence was achieved. The optional Codex step in `engineering-verification` is the independent review route that these plugins provide.
- If no independent review was performed, G5 stays open. The user may waive it for their project. A waiver is recorded as "G5 waived by user, independent review NOT performed", with date and reason. It is never recorded as a pass.
- BLOCK sends each finding to the role that owns the artefact, then G4 again, then a fresh review.
- If one finding survives two rounds, escalate to the user.

## G6 user acceptance
- The orchestrator presents: file locations, the key values table, the review decision, deviations, open risks and UNVERIFIED items.
- The user checks the result in their own tools and accepts explicitly. The acceptance is written to `STATUS.md`.
- Do not start the next item, or assembly or integration work, before acceptance.

## After the items
- Assembly or integration, system-level simulation and drawings follow the same principle: plan, analytic reference, execution, verification, independent review, acceptance.
- Closing a project: delivery checklist in `deliverables/`, all gates closed in `STATUS.md`, no open CRITICAL or HIGH finding, remaining UNVERIFIED items listed for the user.

## What "implementation" means per domain
| Domain | Implementation artefact | Typical verification evidence |
|---|---|---|
| Mechanical | model file, assembly, drawing | dimensions, volume and mass against hand calculation, tool errors or warnings, reopen check |
| Electronics | netlist or schematic, simulation setup | operating point and waveform checks against hand calculation, model and parameter audit |
| Control and numerical | scripts, functions, models | unit tests, stability and step-response checks against analytic results |

These are examples of the evidence types, not a promise that a given tool or integration can produce them. Capabilities depend on the user's installed software and are labelled UNVERIFIED unless checked.
