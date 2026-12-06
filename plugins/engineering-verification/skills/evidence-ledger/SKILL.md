---
name: evidence-ledger
description: Keep calculation, model or tool readings, simulation results, user-supplied values and review observations as separate kinds of evidence, record each claim with its source, and label what is UNVERIFIED. Use when writing or auditing a verification record, before reporting that something is correct, or when a tool call "succeeded".
---

# Evidence ledger

## Principles
1. **A successful tool call is not a correct result.** "The command returned OK" proves the command ran. It does not prove that the geometry, circuit, model or number is right. Check the result against an expectation from another source.
2. **Evidence classes stay separate.** One class never stands in for another.

| Class | Meaning | Example |
|---|---|---|
| CALC | hand or script calculation from stated inputs | volume from the dimensions, expected gain from component values |
| MODEL | reading taken from the model or tool state | reported mass, parsed netlist, workspace variable, feature list |
| SIM | output of a solver or simulation | von Mises stress, node voltage waveform, step response |
| USER | value or observation supplied by the user | measurement on the user's own screen, a statement about the setup |
| REVIEW | observation by a reviewer | an inspection note, a Codex finding that was reproduced |

3. **Different questions, different evidence.** A simulation result does not prove the model's mass. A model's mass does not prove a stress margin. A calculation does not prove that the model was built to match it. When two classes disagree, report the difference; do not pick the convenient one.
4. **Everything unchecked is UNVERIFIED.** Say so in the ledger and again in the summary.

## Ledger format
One row per claim. Put the ledger in `05-verification.md`.

| EV | Claim | Class | Source | Value and unit | Expected (from which class) | Difference | State |
|---|---|---|---|---|---|---|---|
| EV-01 | Body volume equals the plan | MODEL | tool reading of the mass properties, item file, time | full-precision value with unit | CALC-03 result | absolute and relative | VERIFIED |

- **Source** names the file, tool, command class and time, or the document and location. A source someone else can repeat.
- **State** is one of VERIFIED, UNVERIFIED, DISCREPANCY.
  - VERIFIED: the value was compared with an expectation from a different class or an independent method, within the stated tolerance.
  - UNVERIFIED: no comparison was possible or done. Give the reason in a note.
  - DISCREPANCY: compared and outside tolerance. It stays visible until resolved, with the owner.
- Keep full-precision values in the ledger. Round only in summaries, and state the unit with every number.

## Cross-class pairs worth checking
| Quantity | Class A | Class B |
|---|---|---|
| Size, volume, mass | CALC from the plan | MODEL reading |
| Stress, deflection | CALC closed-form estimate | SIM result |
| Gain, cutoff, operating point | CALC from component values | SIM result |
| Pole locations, margins | CALC from the transfer function | SIM or script result |
| Reaction totals and load balance | applied loads (USER or CALC) | SIM reported reactions |
| Deliverable matches the plan | plan parameter table | MODEL reading of the saved and reopened file |

For an analysis, also compare the result at two mesh sizes or step sizes, or with two solvers or settings. One run is a single data point.

## Labelling rules
- Write "UNVERIFIED" in the ledger and in the top summary, not only in a footnote.
- A value copied from a tool's own summary that you cannot reproduce is UNVERIFIED, even if it looks plausible.
- A value derived by a tool from other results (for example a factor of safety derived from stress and yield) is labelled derived and is checked by hand once.
- A step that could not be run because software or a server is missing is "not executed", and its expected results are "not checked". Never fill them in from expectation.
- Do not report a capability as supported unless a check in this project showed it working. Nothing is verified because it is listed in documentation.
- Results from an unfinished, interrupted or ambiguous run are not used. Record the failure and rerun with a new name or version.

## Using the ledger
- The implementer fills it during G4; the reviewer audits it during G5 and may add REVIEW rows but does not rewrite existing rows.
- Any claim in a report to the user that is not in the ledger is either added or removed.
- At G6, list all UNVERIFIED rows for the user.
