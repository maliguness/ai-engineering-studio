---
name: deterministic-checks
description: Checklists for repeatable verification steps: acceptance-criteria trace, calculation re-run with a different method, unit consistency, recalculation of derived values, sanity and limiting cases, model-versus-calculation comparison, and reproducibility. Use during G4 verification and G5 review.
---

# Deterministic checks

A deterministic check gives the same answer every time it is repeated from the same inputs. Record each check in the ledger (`evidence-ledger`) with its expected value, measured value, difference, tolerance and result.

## 1. Acceptance-criteria trace
- [ ] Every must-requirement appears in the trace table with its acceptance criterion, evidence class and evidence location.
- [ ] Each criterion is measurable: quantity, unit, tolerance or limit, method (see `acceptance-criteria`).
- [ ] No evidence cell reads "ok" or "done" without a value and a source.
- [ ] Requirements that cannot be checked with the available tools are marked UNVERIFIED with the reason and who can check them.

## 2. Calculation re-run
- [ ] Inputs in the calculation match the parameter table and the brief, value by value, with units.
- [ ] Re-run the critical calculations by a different route: a different formula, a limiting case, a different tool, or a script written fresh from the inputs rather than the first script.
- [ ] Compare results using the tolerance fixed in the plan. If none was fixed, say so and propose one before judging.
- [ ] Every constant, material or component value has a source and an edition or date.
- [ ] The formula's range of validity covers the case (slenderness, frequency range, linear region, small-angle limit).
- [ ] Safety factors or margins are computed from stated allowable values, not copied from a tool's summary.

## 3. Unit consistency
- [ ] Each equation is dimensionally consistent: write the units through the formula once.
- [ ] No mixing of unit systems in one calculation (for example millimetres with metres, kilonewtons with newtons, hertz with radians per second, decibels with ratios).
- [ ] Prefixes are applied once: milli, micro, kilo, mega. Re-check exponents on component values (for example 4.7 nF versus 4.7 uF).
- [ ] Angles: degrees versus radians as the formula or tool expects. Time constants and frequencies are not interchanged.
- [ ] Output of a tool uses the project's unit system. Check the tool's reported units rather than assuming.

## 4. Recalculation of derived values
- [ ] Every derived value (mass from volume and density, power from voltage and current, margin from stress and limit) is recomputed from its inputs and matches the reported one within rounding.
- [ ] Round trip: change one driving parameter, rerun, and confirm the dependent values change as the formulas predict. Return the parameter to its original value and confirm the original results come back.
- [ ] Totals equal the sum of the parts (masses, loads, currents, reaction forces).
- [ ] Non-finite values (NaN, infinity) and empty results are failures, not zeros.

## 5. Sanity and limiting cases
- [ ] Order of magnitude is plausible for the physical situation.
- [ ] Sign and direction are right (force, current, phase, deflection).
- [ ] Limiting cases behave: zero load gives zero response, very high frequency or very large value goes to the expected asymptote, a symmetric case gives a symmetric result.
- [ ] Conservation checks: forces balance, currents sum at a node, energy or power balance within tolerance.
- [ ] The result changes in the right direction when an input is changed in a known direction.

## 6. Model or file versus calculation
- [ ] Values read from the saved and reopened file or reloaded design, not only from the live session.
- [ ] Each driving parameter in the file equals the plan's parameter table.
- [ ] Expected check values from the plan are compared with readings; difference and tolerance recorded.
- [ ] The count and names of the main items (bodies, features, components, blocks, subsystems) match the plan.
- [ ] Anything in the file that the plan did not call for is listed.

## 7. Simulation and analysis
- [ ] The setup matches the plan: boundary conditions, loads, material or component data, step size or mesh size.
- [ ] A balance check passes (reactions against applied loads, power in against power out).
- [ ] At least two resolutions (mesh or step size) are compared for the quantity that drives the decision. Local peaks at singular points (sharp corners, fixed supports, ideal sources) are not used as design values.
- [ ] The result is compared with the closed-form or hand estimate. A difference beyond the stated tolerance is a DISCREPANCY, even if the simulation looks smooth.
- [ ] A run that ended with an error, timeout or dialog is discarded and rerun under a new name.

## 8. Reproducibility
- [ ] Another person can repeat the check from the log: file names with version or checksum, tool and its version, settings, and commands.
- [ ] Results are saved or logged at full precision with units.
- [ ] Random elements (seeds, tolerances sampled) are fixed or reported.

## Small helper for comparisons
Use only the Python standard library, print to the screen and do not write files. Treat non-finite values as failures.

```python
import math

def compare(measured, expected, rel_tol, abs_tol=0.0):
    """Return (passed, difference, relative_difference)."""
    if not (math.isfinite(measured) and math.isfinite(expected)):
        return False, float("nan"), float("nan")
    diff = measured - expected
    rel = abs(diff) / abs(expected) if expected != 0 else float("inf")
    return (abs(diff) <= max(abs_tol, rel_tol * abs(expected))), diff, rel
```

An absolute tolerance is needed when the expected value is zero or near it.
