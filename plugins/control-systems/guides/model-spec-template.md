# Model specification template

`control-systems-engineer` fills this in and hands it to `simulink-engineer` as a file in the work area
(for example `matlab-work/<task>/model-spec.md`). `simulink-engineer` builds only what is written here.
Copy the headings; delete nothing. Write `none` or `not applicable` instead of leaving a section empty.

## 1. Purpose and scope
One paragraph: what the model is for, what question the simulation answers, what is deliberately left out.

## 2. Products
List the MATLAB products the build needs (for example: MATLAB, Simulink). If anything else is required,
the specification is `BLOCKED` until the user confirms the product is present.

## 3. Signals and units
| Signal | Symbol | Unit | Direction (in / out / internal) | Sign convention |
|---|---|---|---|---|

## 4. Parameters
| Name | Value | Unit | Source (input, datasheet, calculation, `ASSUMPTION-nn`) |
|---|---|---|---|

Every row needs a source. Assumptions are listed again in section 9.

## 5. Structure
Blocks or subsystems, their connections and the equation each one implements. A block diagram sketch in text is
enough. State sample times (continuous or discrete), initial conditions, saturation limits and any rate limits.

## 6. Solver and simulation settings
Solver type and name, step size or tolerances, stop time, signals to log, output format.

## 7. Acceptance checks
| Check | Expected value | Tolerance | How it is obtained (closed form, limiting case, second method) |
|---|---|---|---|

At least one check must be independent of the model (analytic or from a different numerical method).

## 8. Files
Names of the model, scripts and data files to be written, with revision suffixes. Existing files that must stay
unchanged.

## 9. Assumptions and open questions
`ASSUMPTION-nn`: statement, reason, who confirms it.

## 10. Out of scope and blocked items
Anything that needs a product or decision that is not available.
