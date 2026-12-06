---
name: engineering-standards-use
description: How to use engineering standards in design work without copying them - which standards cover which topic, source priority, how to estimate ISO 286 tolerance grades and fundamental deviations by formula, units and conventions, and default verification tolerances. Use whenever a plan, calculation or drawing cites a standard, a fit, a general tolerance or a material property.
---

# Using Engineering Standards

This skill gives identifiers and methods, not standard text. It does not reproduce tables or wording of any
standard. Check the current edition and exact title of a standard before citing it. Values here are starting
points; critical values are re-read from the standard itself.

## Source priority
Brief or assignment, then the current edition of the relevant standard, then textbook or manufacturer data, then
summaries such as this one. A value without a source is not used; it becomes a question or an `ASSUMPTION-xx`.

## Standards by topic (identifiers only)
| Topic | Standard |
|---|---|
| General drawing presentation, line types, sections and hatching | ISO 128 series |
| Projection methods | ISO 5456-2 (first angle and third angle); ASME Y14.3 for views |
| Sheet size and layout; scale; lettering; title block | ISO 5457; ISO 5455; ISO 3098; ISO 7200 |
| Dimensioning | ISO 129-1; ASME Y14.5 |
| Thread notation on drawings; weld symbols | ISO 6410; ISO 2553 |
| Geometrical tolerancing; datums | ISO 1101; ISO 5459 |
| Size tolerances and fits | ISO 286-1 and ISO 286-2 |
| General tolerances | ISO 2768-1 (linear, angular); ISO 2768-2 (geometrical) |
| Surface texture notation | ISO 21920-1 (earlier ISO 1302) |
| Metric threads: plan, selected sizes, tolerances | ISO 261; ISO 262; ISO 965-1 |
| Clearance holes for bolts; drills for tapping | ISO 273; ISO 2306 |
| Fastener mechanical properties; socket head and countersunk screws | ISO 898-1; ISO 4762; ISO 10642 |
| Structural steel; steel and aluminium material data sources | EN 10025-2; EN 1993-1-1; EN 755-2; EN 485-2; ASTM A240; ASM Handbook |

## Estimating ISO 286 values by formula
Use these only to plan and to cross-check; read the final values from ISO 286-2 for the nominal size range in
question. The tabulated values are rounded, so a formula result can differ by about 1 micrometre. Valid for
nominal sizes up to 500 mm. Let D be the geometric mean of the size range limits in mm (for 18 to 30 mm:
D = sqrt(18*30) = 23.24 mm).
- Standard tolerance unit: i = 0.45 * D^(1/3) + 0.001 * D micrometres.
- Grades: IT6 = 10 i, IT7 = 16 i, IT8 = 25 i. For 18 to 30 mm: i = 1.307, so IT6 = 13.1, IT7 = 20.9, IT8 = 32.7
  micrometres; the standard rounds these to 13, 21 and 33.
- Hole H: lower deviation EI = 0; the upper deviation is EI + IT.
- Shaft fundamental deviations (upper deviation es for f, g, h; lower deviation ei for k, n), approximate:
  f: es = -5.5 * D^0.41; g: es = -2.5 * D^0.34; h: es = 0; k (grades 4 to 7): ei = +0.6 * D^(1/3);
  n: ei = +5 * D^0.34. For 18 to 30 mm this gives f -20.0, g -7.3, k +1.7, n +14.6 micrometres (the standard
  lists -20, -7, +2, +15). There is no simple formula for p; read it from ISO 286-2.
- The other limit of a shaft: for f, g, h the lower deviation is ei = es - IT; for k and n the upper is es = ei + IT.
- Worked example, 25 H7/g6 (range 18 to 30 mm): hole 25.000 to 25.021 mm; shaft es = -7 micrometres and
  ei = -7 - 13 = -20 micrometres, so 24.980 to 24.993 mm; clearance 7 to 41 micrometres (sliding fit).
- Typical selection by function: H7/g6 precise sliding (pins, joints), H7/h6 location, H7/k6 transition (bearing
  inner ring under light load), H7/p6 press fit. For bearing seats the bearing manufacturer's catalogue comes first.
- General tolerance: name the class in the title block (for example the medium class of ISO 2768-1) and read the
  values for the dimension range from the standard.
- Tolerance stack-up: worst case T = sum of |t_i|; RSS T = sqrt(sum of t_i^2). Report both; design critical
  clearances for the worst case and use RSS only with a stated reason.

## Material properties
Record for each property the grade, product form, thickness range and whether the value is a guaranteed minimum or a
typical value; design with minimum values. Polymers for additive manufacturing depend strongly on process and
orientation: the manufacturer's data sheet is mandatory and no value is invented. Where the modelling tool cannot
assign materials, mass is measured with a default density; compute the true mass as volume times the sourced density.

## Units and conventions (project defaults, may be overridden by the plan)
- Calculation units: N, mm, MPa (= N/mm2), N*mm; mass in kg; density in kg/m3 (1 kg/m3 = 1e-9 kg/mm3). Write the
  unit next to every number.
- Model units: millimetre, gram, second. Angles in degrees at the tool interface.
- Names: parts and files `<project>_<part>[_rNN]`; model elements in a readable style such as `Base_Plate`, `Bore_D20`;
  parameters in snake case such as `link_length_L1`. Use a new revision suffix instead of overwriting a file.
- Presentation: lengths 0.01 mm, stress 0.1 MPa, safety factor two decimals; calculation keeps full precision.
- Illustrative verification tolerances only (length +/-0.01 mm, angle +/-0.01 degree, volume 0.5 mm3 or 0.05 %): they have no standard behind them and must never be used as acceptance limits. The acceptance limits come from the approved plan or the requirement source, together with the measurement uncertainty of the tool used; if the plan states none, report the difference and ask.
