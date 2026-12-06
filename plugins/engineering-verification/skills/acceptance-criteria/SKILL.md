---
name: acceptance-criteria
description: How to turn engineering requirements into testable acceptance criteria with quantity, unit, tolerance, method, evidence class and owner, and how to handle vague or missing criteria without inventing values. Use in G1 when writing requirements, and in G4 and G5 when judging whether a requirement was met.
---

# Acceptance criteria

An acceptance criterion says how anyone can decide, with evidence, that a requirement is met. A requirement without one is not ready for G1.

## Anatomy
| Field | Content |
|---|---|
| Requirement | ID and statement, quoted or paraphrased from the brief with its source location |
| Quantity | what is measured or observed |
| Limit | target value, range or condition, with unit and tolerance |
| Method | how it is determined: calculation, reading from the model or file, simulation, inspection, user check |
| Evidence class | CALC, MODEL, SIM, USER or REVIEW (see `evidence-ledger`) |
| Conditions | load case, temperature, operating point, configuration, version |
| Owner | role that produces the evidence |
| Priority | must, should, could |

## Writing rules
1. One criterion tests one thing. Split compound statements.
2. State the unit and the tolerance. If the brief gives none, ask (Q-nn) or propose a labelled assumption (`ASSUMPTION-nn`) for the user's approval. Do not fill it in silently.
3. Choose a method that is available in this project. If the available tools cannot produce the evidence, mark the criterion "check by hand or UNVERIFIED" and say who can check it.
4. Use at least two independent kinds of evidence for critical quantities: a calculation and a reading, or a calculation and a simulation.
5. Say what happens at the boundary: "at most" or "less than"; inclusive or exclusive.
6. Keep the criterion independent of the way the work was done, unless the brief requires a method.
7. Number criteria so that each is traceable to its requirement, and back from the evidence.

## Replace vague words
| Vague | Ask or write instead |
|---|---|
| strong enough, safe | factor of safety at least X against allowable Y under load case Z |
| fits, assembles | clearance or interference between X and Y within a given range at the stated conditions |
| accurate | error of quantity Q at most X units or Y percent against reference R |
| fast, stable | settling time, overshoot, gain margin and phase margin with limits |
| low noise, low ripple | peak-to-peak or RMS value at most X, bandwidth B, measured at node N |
| lightweight | mass at most X, including which components |
| standard compliant | named standard, edition and clause, and which check shows compliance |

## Examples
Mechanical: "REQ-G-02: shaft shoulder diameter 30 mm +0.00/-0.05 mm. Method: reading from the reopened model file, MODEL class; check with CALC from the drawing. Owner: implementer."

Electronics: "REQ-P-01: output ripple at most 50 mV peak-to-peak at 2 A load, input 12 V. Method: simulation of the stated load step, SIM class; check with CALC from inductor and capacitor values. Owner: simulation role."

Control: "REQ-P-03: closed-loop step response overshoot at most 10 percent and 2 percent settling time at most 1.5 s for the nominal plant. Method: SIM class script result; check with CALC from the second-order approximation. Owner: control design role."

These are format examples with illustrative numbers, not recommended values.

## Judging whether a requirement was met
- Compare the evidence value with the limit using the stated tolerance and unit, at full precision.
- Met: evidence of the required class exists and is inside the limit. Not met: outside. Not verified: no evidence or the required class is missing.
- A requirement is not met because a tool reported success; it is met when the value in evidence is inside the limit.
- If two evidence classes disagree, the requirement is not verified until the difference is explained.

## Checklist before leaving G1
- [ ] Every must-requirement has a criterion with quantity, unit, limit and tolerance.
- [ ] Every method can be carried out with the tools that the user has, or is marked as a by-hand step.
- [ ] Every assumption and open question is listed for the user.
- [ ] No criterion contains a value that came from nowhere.
