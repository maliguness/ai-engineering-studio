---
name: status
description: Read-only summary of a project's gate state, approvals, open findings, UNVERIFIED items and next action, built from its STATUS.md and related files. Use when the user asks where the project stands or what to do next.
---

# Status

Read-only. Do not edit any file while producing a status summary. If a file is inconsistent with another, report the inconsistency; do not repair it silently.

## Steps
1. Find the project folder: the one the user names, or Glob for `**/STATUS.md` under the working directory. If several match, ask which one.
2. Read `STATUS.md`. Then read only what is needed to confirm each claim: the heading and result lines of `01-requirements.md`, `02-design-plan.md`, `05-verification.md`, and the decision lines of files in `reviews/`.
3. Check the status file against the evidence:
   - A gate marked closed must point to a file that exists and ends in a passing status line.
   - G2 closed requires a recorded approval with date and scope.
   - G5 closed requires a review report whose decision is PASS or PASS WITH ISSUES and which states that independent review was performed, or a recorded user waiver.
   - G6 closed requires a recorded user acceptance.
4. Build the summary.

## Output
```
PROJECT <id>   units: <system>
Gates:  G1 <state>  G2 <state, approval date>   (items below)
| Item | G3 | G4 | G5 (decision, independent: yes/no) | G6 |
Open CRITICAL/HIGH findings: <list with file or none>
Pending user decisions: <approvals, assumptions, questions>
UNVERIFIED items: <list>
Inconsistencies found: <list or none>
Next action: <one step, owner, and which agent or skill to use>
```

Be exact about states: use the words in `STATUS.md`. Do not turn "not performed" into "passed" or "waived" into "reviewed".
