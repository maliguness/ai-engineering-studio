> **Notice (Apache License 2.0, section 4(b)).** This file is a modified copy of `reference/spice_directives.md` from sim-plugin-ltspice v0.2.3 (commit 927a3fc23f18a43433febeebfc4f8c2b3434975c), Copyright © 2026 Weiqi Ji, licensed under the Apache License, Version 2.0 (see `../LICENSE`). Changes: this notice was added; the subsection about a measurement quirk in AC analysis (it reports observed numbers from tests of the simulator) was removed. Where this file mentions the upstream `sim` command-line tool or the `sim_plugin_ltspice` Python package, those tools are not part of this plugin.

# SPICE directives — LTspice cheat sheet

All directives start with `.` and live anywhere in the netlist (but
convention is near the bottom, after the element list). Case-insensitive.

## Analysis (you must have at least one)

| Directive | Purpose | Typical form |
|---|---|---|
| `.tran` | Time-domain transient | `.tran 5m` — run for 5 ms with auto timestep |
| `.tran <tstep> <tstop>` | With explicit step | `.tran 1u 5m` — 1 µs step, 5 ms end |
| `.ac dec N fstart fstop` | Small-signal AC sweep | `.ac dec 20 10 100k` — 20 points/decade, 10 Hz to 100 kHz |
| `.dc Vsrc start stop step` | DC sweep | `.dc V1 0 5 0.1` |
| `.op` | Quiescent operating point | `.op` |
| `.noise V(out) Vsrc dec N fstart fstop` | Noise analysis | `.noise V(out) V1 dec 20 10 100k` |
| `.tf V(out) Vsrc` | Small-signal transfer function | `.tf V(out) V1` |
| `.four freq V(out)` | Fourier analysis on transient | `.four 1k V(out)` (must follow `.tran`) |

## Measurements (`.meas` / `.measure`)

Single value:

```
.meas TRAN vout_pk  MAX V(out)                              ; peak
.meas TRAN vout_rms RMS V(out) FROM 1m TO 5m                ; RMS over window
.meas TRAN t_settle WHEN V(out)=4.95 RISE=1                 ; time to reach 4.95 V on rising edge
.meas AC   fc       WHEN Vdb(out)=-3                        ; -3 dB corner
.meas AC   gain     MAX Vdb(out)                            ; peak gain (dB)
.meas DC   ithresh  FIND I(R1) WHEN V(out)=2.5              ; current at specific output level
```

Common operators: `MAX`, `MIN`, `AVG`, `RMS`, `PP` (peak-to-peak),
`INTEG`, `DERIV`, `WHEN`, `FIND`, `FIND...AT`, `PARAM`.

Window modifiers: `FROM <t1> TO <t2>`, `RISE=n`, `FALL=n`, `CROSS=n`.

Results appear in the `.log` and in `sim logs last --field measures`:
```json
{"vout_pk": {"expr": "MAX(V(out))", "value": 4.97, "from": 0, "to": 0.005}}
```

## Parameters and sweeps

```
.param R_feedback = 10k               ; named constant
.param R_in = {R_feedback / 10}        ; expression

.step param R_feedback 1k 100k dec 5  ; logarithmic sweep, 5 points/decade
.step param VIN list 1.8 3.3 5.0 12   ; explicit list

.step dec param C 10p 10n 10           ; equivalent syntax
```

Each step writes its own section in the `.raw`; `.meas` runs once per
step; results appear as arrays in the log.

## Initial conditions

```
.ic V(vcap) = 0                        ; force node voltage at t=0
.ic I(L1) = 1m                         ; force inductor current
.nodeset V(x) = 1.2                    ; solver hint for DC op-point
```

## Models and libraries

```
.model MyDiode D(Is=1e-14 Rs=0.1 N=1.05)          ; inline model
.include standard.dio                              ; include a model file
.lib LTC.lib                                       ; library of subcircuits
```

## Save / output control

```
.save V(out) V(in) I(R1)              ; limit what's written to .raw
.save all                              ; default
.print TRAN V(out) V(in)               ; legacy text table — prefer .meas
```

## Options

```
.options abstol=1e-12 reltol=1e-4 vntol=1e-6
.options method=trap                   ; or gear / modifiedtrap
.options nolongnames                   ; PSpice compat
.options plotwinsize=0                 ; compact raw file (uncompressed)
```

## End

```
.end
```

Ending `.end` is optional for LTspice (unlike classic SPICE3), but
include it for portability across simulators.
