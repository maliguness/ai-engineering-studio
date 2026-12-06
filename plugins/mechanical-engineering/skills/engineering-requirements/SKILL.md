---
name: engineering-requirements
description: Gate 1 method. Turn an engineering assignment, brief or specification into traceable, testable requirements, a critical-dimension table, a list of assumptions and numbered open questions. Use when a new brief or specification arrives and before any design plan or implementation work starts.
---

# Engineering Requirements (Gate 1)

Purpose: convert a brief into requirements that can be traced, measured and checked, before any implementation starts.
Output: a requirements file in the project's artefact directory (for example `01-requirements.md`).

## Steps
1. **Read the source, do not change it.** Read the brief page by page, including figures, tables and footnotes. A
   dimension in a figure is as binding as one in the text. If a figure or value cannot be read, record "unreadable
   (page N)" and do not guess it.
2. **Classify each requirement** as one line with one checkable statement:
   - `REQ-F` functional (what the product must do)
   - `REQ-G` geometric (dimensions, form, interfaces)
   - `REQ-P` performance (load, speed, life, safety factor)
   - `REQ-M` material or manufacturing
   - `REQ-D` deliverable (file types, drawings, reports, simulation, presentation, dates)
   - `REQ-S` mandated standard or method
   - `REQ-E` evaluation or grading criterion, when the brief has one
3. **For each requirement record:** identifier, statement, source (page, clause, figure), kind (given or
   derived), verification method (measurement, calculation, simulation, visual, document), acceptance criterion
   (a number with a tolerance) and priority (must or should).
4. **Critical-dimension table:** symbol, value, unit, source, tolerance ("not given" if absent), affected parts.
5. **Given data versus assumptions.** Any value that is needed but not given becomes `ASSUMPTION-xx` with proposed
   value, reason or source, effect and risk. Assumptions go to the user for approval. An unapproved assumption
   cannot be a critical dimension.
6. **Contradictions and gaps.** A conflict between text and figure, inconsistent units or a missing boundary
   condition becomes a numbered open question `Q-xx`.
7. **Deliverable conditions:** file formats, naming, report content, whether simulation is mandatory.
8. **Capability mapping.** For each deliverable and operation, state how it will be done in the target
   environment: `verified` (evidence exists in this project), `unavailable - user does it manually`, or
   `planning only`. Do not assume a capability that nobody verified.

## Quality gate (before Gate 2 may start)
- Every `must` requirement has a verification method and an acceptance criterion.
- Every critical dimension is linked to a source or is an open question or assumption.
- Open questions were presented to the user as a numbered list. If a critical question has no answer, Gate 2
  stays blocked.

## Do not
- Do not paste confidential brief text into web searches or send it to external services.
- Do not turn a guess such as "probably 50 mm" into a requirement.
