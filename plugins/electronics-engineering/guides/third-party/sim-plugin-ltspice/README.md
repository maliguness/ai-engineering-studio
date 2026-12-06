# Third-party reference material: sim-plugin-ltspice

This directory contains modified copies of a subset of the Markdown notes and example netlists of the open-source
project **sim-plugin-ltspice**.

| | |
|---|---|
| Upstream project | sim-plugin-ltspice (https://github.com/svd-ai-lab/sim-plugin-ltspice) |
| Version and commit | v0.2.3, commit `927a3fc23f18a43433febeebfc4f8c2b3434975c` |
| Copyright | Copyright © 2026 Weiqi Ji |
| Licence | Apache License, Version 2.0; the full text is in `LICENSE` in this directory (unchanged copy) |
| NOTICE file upstream | none found when this package was prepared (repository listing checked 2026-12-06) |
| Relationship | independent; this plugin is not affiliated with, endorsed by, or sponsored by the upstream authors |

## Statement of changes (Apache License 2.0, section 4(b))

The files below were changed by the authors of this plugin. Each changed file carries its own notice at the top that
repeats the change. The text of the licence was not changed.

| File | Change |
|---|---|
| `reference/component_models.md` | notice added |
| `reference/element_syntax.md` | notice added |
| `reference/search_path_resolution.md` | notice added |
| `reference/log_channel_limits.md` | notice added; one bullet reporting a version-specific failure of an LTspice command-line option removed; two other mentions of that failure shortened |
| `reference/result_extraction.md` | notice added; one relative path corrected |
| `reference/spice_directives.md` | notice added; subsection on an AC measurement quirk removed |
| `workflows/meas_based_acceptance.md` | notice added |
| `workflows/param_sweep_postprocess.md` | notice added; one relative path corrected |
| `workflows/regression_diff.md` | notice added; one cross-reference to an omitted file removed |
| `snippets/inverting_amp.net`, `snippets/param_sweep.net` | notice comment line added |
| `snippets/rc_lowpass.net`, `snippets/rlc_ac.net` | notice comment line added; one reference to the upstream tools removed from a comment |

Upstream files **not** copied: the upstream index (its `SKILL.md`), the command-line switch table, the platform
dispatch note, the GUI hand-off workflow, binary example result files, and the Python package. The upstream
command-line tool `sim` and the Python package `sim_plugin_ltspice` are not part of this plugin; wherever a copied file
shows commands or code for them, read it as background on how LTspice behaves, not as an instruction for this plugin.

## Cautions

- These notes describe the LTspice versions and installation layouts that the upstream authors looked at (library file
  counts, search order, file encodings). Your installation may differ. The notes are not verified for this plugin and
  are not vendor documentation.
- LTspice and Analog Devices are names and marks of Analog Devices, Inc. This plugin is independent of that company.
  Use of LTspice is governed by the licence you accepted when you installed it.
- This plugin does not reproduce the simulator's own help text. For command-line options and other documented
  behaviour, use the Help of your installed version.
