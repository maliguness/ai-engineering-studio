---
name: g5-report
description: Template and decision rules for the G5 review report of an engineering item, with severity levels CRITICAL, HIGH, MEDIUM, LOW and decisions PASS, PASS WITH ISSUES, BLOCK and NOT PERFORMED. Use when writing, reading or acting on a review report.
---

# G5 review report

## Reviewer conduct
- The reviewer did not produce the work and does not fix it. Findings go back to the owner.
- The review is based on the files, not on summaries of them. Every finding cites evidence a reader can find again.
- State what was checked and what was not. A review that checked less than it could have says so.
- Independence is stated, not implied (see below).

## Severity
| Level | Meaning | Examples |
|---|---|---|
| CRITICAL | The result is wrong or unsafe to use, or a must-requirement is clearly violated | wrong dimension that breaks fit or function, circuit that cannot work as specified, result that contradicts the analytic reference by a large margin |
| HIGH | Likely wrong, or the evidence needed to trust it is missing | critical value without a source, check passed on one evidence class only, deviation without approval |
| MEDIUM | Correct result but a weakness that should be fixed before delivery | unclear naming, missing tolerance, incomplete log, a check that is not repeatable |
| LOW | Minor; no effect on correctness | wording, formatting, optional improvement |

## Decisions
| Decision | Rule |
|---|---|
| PASS | An independent review was performed; every must-requirement is traced to evidence; no CRITICAL, HIGH or MEDIUM finding is open (LOW findings may remain, listed) |
| PASS WITH ISSUES | An independent review was performed; no CRITICAL or HIGH finding is open; MEDIUM or LOW findings remain, each with an owner |
| BLOCK | At least one CRITICAL or HIGH finding is open, or a must-requirement has no evidence |
| NOT PERFORMED | No independent review ran (tool missing, no consent, run failed, output unusable). This decision cannot be turned into PASS by other evidence |

Rules:
1. **Never PASS without a performed independent review.** If the independent step did not run, the decision is NOT PERFORMED. The first line of the report reads `INDEPENDENT REVIEW NOT PERFORMED: <reason>`.
2. A fresh-context review by a Claude agent is recorded under "Domain review (fresh context, not independent)". It informs the decision on findings but cannot raise NOT PERFORMED to a pass.
3. An item with open CRITICAL or HIGH findings is not complete. After the owner fixes them, G4 reruns and a new review round is written to a new file (`-r02`, `-r03`); earlier reports are kept.
4. The user may waive G5. The waiver is written to `STATUS.md` as a waiver. A waived G5 is not a PASS and is not described as one.
5. An unclear result is BLOCK, not PASS.

## Template
```
INDEPENDENT REVIEW <PERFORMED (<method>) | NOT PERFORMED: <reason>>

# G5 review - <project id> / <item>   (round <n>)

Reviewer: <agent or person> | Date: | Reviewed: <files with versions or checksums>
Produced by: <agents or people who produced the work>

## Decision: PASS | PASS WITH ISSUES | BLOCK | NOT PERFORMED

## Independence
How independence was achieved (for example "read-only Codex CLI run, output captured on <date>"), or why it was not.

## Requirement compliance
| REQ | Evidence class (CALC, MODEL, SIM, USER, none) | Value and unit | Result (met, not met, not verified) |
|---|---|---|---|

## Findings
| ID | Severity | Category | Evidence (file, location, value) | Expected | Observed | Recommendation | Owner role |
|---|---|---|---|---|---|---|---|
| F-01 | | | | | | | |

Categories: requirement, calculation, model or file, units, evidence, process, documentation.

## Independent recalculation
| Quantity | Method (different from the original) | Result | Original | Difference |
|---|---|---|---|---|

## Not verified, and why

## Domain review (fresh context, not independent)
Only if one was done; findings listed here are also entered in the table above when confirmed.

## Counts
CRITICAL: n | HIGH: n | MEDIUM: n | LOW: n
```

## Reading a report
- Look at the first line before the decision. If it says NOT PERFORMED, the item has not been independently reviewed whatever the rest says.
- Route each open finding to its owner role. Use the finding ID in the next verification record to show how it was closed.
- A closed finding needs evidence, not a statement that it was fixed.
