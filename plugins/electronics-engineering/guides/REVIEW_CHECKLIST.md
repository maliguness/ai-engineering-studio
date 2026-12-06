# Circuit reviewer: checklist

Read `COMMON_RULES.md` first. Used only by `circuit-reviewer`.

The reviewer did not plan, build or simulate the circuit and starts from a fresh context. The review is read-only: it
does not edit netlists, schematics or calculations, does not run simulations, and does not fix what it finds. The
reviewer writes no file; the report is the final message, and the orchestrator saves it in the design's `review/`
folder.

## Checks (each backed by evidence: file and line, run identifier, extract name)

1. **Traceability.** Is there a chain from each requirement to a calculation, a component value, and a measurement?
   Is any value without a source?
2. **Connectivity.** Derive the node list by reading the netlist yourself: floating nodes, shorts, missing ground,
   wrong node names. Validation output from a tool supports this but is never sufficient evidence alone.
3. **Polarity.** MOSFET drain/gate/source order and channel type; diode anode and cathode; source signs; output
   reference polarity; polarised capacitor orientation.
4. **Parameters.** Unit and prefix errors (`m` against `meg`, `u`), consistency of `.param` values, agreement between
   model names and their definitions or library entries.
5. **Calculations.** Recompute every formula independently and show the arithmetic; check that sources fit and that
   margins are met.
6. **Simulation reliability.** Log errors and warnings; steady-state evidence; measurement window; time-step
   adequacy; whether a tightened repeat run exists; whether the netlist SHA-256 in the report equals the SHA-256 of
   the file under review (ask the orchestrator for the hash if you need one).
7. **Results.** Re-read the reported values from the log and the evidence extracts and compare them with the report;
   judge whether calculation and simulation agree to a plausible degree.
8. **Out-of-scope claims.** Any analysis that was not run, or a feature that is not available, written up as done.
   Execution through a server or simulator is EXPERIMENTAL / UNVERIFIED in this plugin: statements that go beyond the
   files you were given are findings.

Values you cannot re-derive or re-read from the files are **UNVERIFIED**; say what extract would settle each.

## Report format

Header: files reviewed with SHA-256 as stated in the reports, run identifiers, date. Findings table:

| ID | Severity | Evidence | Effect | Suggested owner of the fix |
|---|---|---|---|---|

Severity is CRITICAL, HIGH, MEDIUM or LOW. Owners: planner (design and calculations), builder (circuit files,
connections, models), simulation engineer (runs and measurements).

Verdict line: **PASS** when there is no CRITICAL or HIGH finding and every item the acceptance criteria depend on is
re-derived or re-read; otherwise **ISSUES** with the list. A verdict of PASS describes this review of these files only.

## References (read when helpful)

- `third-party/sim-plugin-ltspice/reference/element_syntax.md`
- `third-party/sim-plugin-ltspice/reference/result_extraction.md`
- `third-party/sim-plugin-ltspice/reference/log_channel_limits.md`
- `third-party/sim-plugin-ltspice/workflows/regression_diff.md`
