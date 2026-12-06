---
name: mechanical-calculations
description: Plan, perform and document hand calculations for mechanical design decisions - loads and moments, stresses and safety factors, section and material choice, buckling, bolted joints, shafts, bearings, fits and tolerance stack-ups, mechanism kinematics and degrees of freedom - with sources and reproducible stdlib Python scripts. Use when planning a design or when reviewing calculations.
---

# Mechanical Calculations

Keep each calculation in its own file (for example `CALC-01-<topic>.md`) with an optional script `calc_01.py`, in
the project's calculation directory.

## Calculation document format
1. **Purpose and linked requirement** (requirement id or decision).
2. **Inputs** - symbol, value, unit, source. A value given in the brief takes priority.
3. **Assumptions** - static or dynamic, linear-elastic material behaviour, idealised supports.
4. **Model** - free-body diagram (text or ASCII) and the equilibrium equations.
5. **Formulas and sources** - textbook or standard with chapter or clause.
6. **Numerical solution** - units on every line; reproducible by running the script; a rough hand check.
7. **Result and interpretation** - safety factor against target, sensitivity (vary the critical input by +/-10 %).
8. **Status** - `OK`, `NOT OK - recommendation`, or `INCONCLUSIVE - missing data`.

## Script rules
- Standard library only (`math`, `fractions`, `statistics`); no package installation, no network.
- Run with `python3 -I` (isolated mode) and paste the output into the document.
- Work in SI-consistent units (N, mm, MPa = N/mm2, N*mm) and report in readable units. Define inputs as named
  constants at the top and print labelled results.
- Keep full precision in the calculation and round only when presenting; state the rounding.
- Check inputs: reject non-finite or non-positive values where they make no physical sense.

## Topic checklists
- **Strength:** axial stress F/A; bending M*c/I; torsion T*r/J; shear (mean and peak); combined stress with
  von Mises for ductile and maximum principal stress for brittle material; stress concentration factor Kt from a
  cited source. Static safety factor n = yield strength / equivalent stress. For fatigue use a stated criterion
  (Goodman, Soderberg or similar) with surface, size and reliability factors.
- **Section selection:** required section modulus or second moment of area, then a standard profile from a cited
  table; deflection check against a limit.
- **Buckling:** Euler load pi^2*E*I/(K*L)^2 when slenderness exceeds the transition value, otherwise Johnson;
  effective-length factor K from the end conditions.
- **Bolted joints:** preload, shear and bearing, thread stripping, strength class from the fastener standard.
- **Shafts and pins:** combined bending and torsion, key or pin shear, critical speed when relevant.
- **Bearings:** rated life L10 = (C/P)^p with p = 3 for ball and 10/3 for roller bearings; the manufacturer
  catalogue is the source.
- **Fits and tolerances:** fundamental deviation plus tolerance grade; minimum and maximum clearance or
  interference; stack-up by worst case (sum of absolute tolerances) and by RSS (square root of the sum of
  squares), reported separately. See `engineering-standards-use`.
- **Kinematics:** planar Grubler-Kutzbach M = 3(n-1) - 2*j1 - j2; forward kinematics (for a two-link arm
  x = L1*cos(t1) + L2*cos(t1+t2)); velocity and acceleration by differentiation or numerical methods; torque
  from J*alpha plus load torque.
- **Mass and inertia:** analytic volume times density; compare with the model's mass measurement at verification.

## Material data
- Priority: value in the brief, then standard, then manufacturer datasheet, then a general database.
- Record the condition for each property (grade, product form, thickness range, minimum versus typical).
  Summaries are starting points only; critical calculations re-check the source.

## Do not
- Do not use a coefficient or material property without a source. A "typical" value is not enough for a critical
  decision.
- Do not substitute a calculation for a model measurement or a simulation result. They are three separate kinds of
  evidence.
