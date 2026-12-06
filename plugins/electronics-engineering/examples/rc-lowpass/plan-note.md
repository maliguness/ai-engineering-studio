# Example: Design Specification for an RC low-pass filter

**Synthetic teaching example.** The requirements are made up for this plugin, there is no real project behind them, and
the netlist `rc_lowpass.cir` has **not been simulated** by the authors. All numbers below are hand calculations.
Simulator syntax in the netlist is UNVERIFIED until a run record exists. The example shows the shape of the
planner's output (see `guides/PLANNING_GUIDE.md`) in a size that fits on one page.

## 1. Requirements

| ID | Requirement | Source |
|---|---|---|
| REQ-1 | First-order passive low-pass filter, -3 dB corner frequency of 500 Hz | Example brief (synthetic) |
| REQ-2 | Corner frequency tolerance +/- 10 % (450 Hz to 550 Hz) | Example brief (synthetic) |
| REQ-3 | Source: ideal small-signal AC source; load: none (open output) | `ASSUMPTION-01` |

`ASSUMPTION-01`: the output is unloaded. A real load of resistance R_L would shift the corner; this assumption stays
open until the user confirms it.

## 2. Topology decision

| Option | Corner formula | Remarks |
|---|---|---|
| A. Series R, shunt C (RC) | fc = 1 / (2 pi R C) | Fewest parts; passive; chosen |
| B. Series L, shunt C (LC, second order) | fc = 1 / (2 pi sqrt(L C)) | Steeper roll-off than the brief asks for; more parts |

Chosen: A, because the brief asks for first order and a single corner.

## 3. Calculations

Choose C1 = 100 nF (preferred value). Required R for 500 Hz: R = 1 / (2 pi fc C) = 1 / (2 pi * 500 * 100e-9) = 3183 ohm.
Nearest value of the E24 series: 3.3 kohm.

With R1 = 3.3 kohm and C1 = 100 nF:
- fc = 1 / (2 pi * 3300 * 100e-9) = 482.3 Hz (deviation from 500 Hz: -3.54 %, inside REQ-2)
- time constant = R1 * C1 = 0.33 ms
- gain magnitude at frequency f: |H| = 1 / sqrt(1 + (f / fc)^2)
- at 10 Hz: -0.0019 dB; at 5 kHz: -20.35 dB; phase at fc: -45 degrees
- Effect of component tolerance (worst case, both parts at the same end of their tolerance): with 5 % parts fc lies
  between 437.4 Hz and 534.4 Hz, and the lower end (437.4 Hz) is outside REQ-2 (450 Hz minimum). With 1 % parts fc
  lies between 472.8 Hz and 492.1 Hz, inside REQ-2. Recommendation: 1 % parts.

## 4. Component table

| Ref | Value | Part or model | Source | Stress | Margin |
|---|---|---|---|---|---|
| R1 | 3.3 kohm | ideal resistor | calculation, section 3 | negligible | n/a |
| C1 | 100 nF | ideal capacitor | chosen preferred value | negligible | n/a |
| V1 | AC 1 V | ideal AC source | REQ-3 / ASSUMPTION-01 | n/a | n/a |

## 5. Connection table

| Ref | Pin | Node |
|---|---|---|
| V1 | positive | `in` |
| V1 | negative | `0` (ground) |
| R1 | pin 1 | `in` |
| R1 | pin 2 | `out` |
| C1 | pin 1 | `out` |
| C1 | pin 2 | `0` (ground) |

## 6. Sources and drive

V1: small-signal AC magnitude 1, phase 0. No transient drive.

## 7. Simulation plan and measurement list

- Analysis: AC sweep, 40 points per decade, 10 Hz to 100 kHz.
- `gain_lf`: gain in dB at 10 Hz (expect about -0.002 dB).
- `fc_hz`: frequency at which the gain crosses -3 dB (expect about 481 Hz; the exact -3.000 dB point lies 0.24 %
  below the 3.0103 dB point at 482.3 Hz).

## 8. Acceptance criteria

- `fc_hz` between 450 Hz and 550 Hz (REQ-2).
- `gain_lf` between -0.1 dB and 0 dB (passive filter, no gain).
- Difference between simulated `fc_hz` and the hand value 482.3 Hz below 2 %; larger differences are explained.

## 9. Open questions and user decisions

- Confirm `ASSUMPTION-01` (unloaded output).
- Confirm the component tolerance class: 1 % parts are needed to guarantee REQ-2 (see section 3).

## 10. Status

`READY FOR BUILD` (the open items of section 9 do not change connectivity or values and are confirmed in parallel;
the netlist `rc_lowpass.cir` is the hand-written implementation of sections 4 and 5; it must still
go through the builder's consistency check and the simulation engineer's run).
