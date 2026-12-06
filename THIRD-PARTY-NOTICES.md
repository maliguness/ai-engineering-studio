# Third-party notices

AI Engineering Studio is licensed under the Apache License 2.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
This file lists the third-party material that is included in, derived into, or referred to by this repository, with
the licence that applies to each item. The licence texts are stored unchanged in [`licenses/`](licenses/) or, for the
Apache-2.0 reference material, next to the files concerned.

Contents

1. Material included (Apache-2.0): sim-plugin-ltspice
2. External dependencies, not distributed (MathWorks and others)
3. Not included
4. Trademarks and non-affiliation

---

## 1. Material included (Apache-2.0): sim-plugin-ltspice

- Project: sim-plugin-ltspice, <https://github.com/svd-ai-lab/sim-plugin-ltspice>
- Version and commit: v0.2.3, `927a3fc23f18a43433febeebfc4f8c2b3434975c`
- Copyright: Copyright © 2026 Weiqi Ji
- Licence: Apache License, Version 2.0. Licence text, unchanged:
  [`plugins/electronics-engineering/guides/third-party/sim-plugin-ltspice/LICENSE`](plugins/electronics-engineering/guides/third-party/sim-plugin-ltspice/LICENSE);
  an identical copy is in [`licenses/LICENSE-Apache-2.0-sim-plugin-ltspice`](licenses/LICENSE-Apache-2.0-sim-plugin-ltspice).
- Upstream NOTICE file: none found when the package was prepared (repository listing checked 2026-12-06; not
  re-verified at release time).
- Location: `plugins/electronics-engineering/guides/third-party/sim-plugin-ltspice/`

Apache-2.0 section 4(b) change notice: sim-plugin-ltspice v0.2.3 - the files under
`plugins/electronics-engineering/guides/third-party/sim-plugin-ltspice/` (except `LICENSE` and `README.md`) are modified
copies of upstream Markdown notes and example netlists. Changes:

- an in-file notice was added to each file;
- one bullet and two mentions of a version-specific command-line failure were removed from `reference/log_channel_limits.md`;
- the subsection on an AC measurement quirk was removed from `reference/spice_directives.md`;
- three relative paths and one cross-reference were corrected or removed;
- two references to the upstream tools were removed from comments in `snippets/rc_lowpass.net` and `snippets/rlc_ac.net`.

Upstream files not copied: the index file, the command-line switch table, the platform dispatch note, the GUI hand-off
workflow, binary example results, and the Python package. Each changed file states its own changes at the top. The text
of the licence was not changed. No endorsement by the upstream authors is implied.

Note on the licence file: the Apache-2.0 text shipped there is the upstream copy as received (its closing boilerplate
carries the upstream copyright line above). The repository-level [LICENSE](LICENSE) contains the licence terms only,
without that boilerplate.

---

## 2. External dependencies, not distributed

The following are installed by the user from their official sources, under their own terms. None of them is included in
this repository, downloaded by it, or relicensed by it.

### MathWorks (MATLAB, Simulink and related tooling)

- MATLAB and Simulink are registered trademarks of The MathWorks, Inc. This project is not affiliated with, endorsed by
  or sponsored by The MathWorks, Inc.
- MATLAB MCP Server, Simulink Agentic Toolkit, MATLAB Agentic Toolkit and the official MathWorks skills are installed by
  the user from the official upstream repositories and remain under MathWorks' licence terms (notice-retention
  conditions plus a limitation to use with MathWorks products and services; the separate `simulink/skills` repository
  carries its own BSD-3-Clause file). They are not redistributed here. Upstream locations referred to in the
  `control-systems` plugin:
  - <https://github.com/matlab/matlab-mcp-server>
  - <https://github.com/matlab/simulink-agentic-toolkit>
  - <https://github.com/matlab/matlab-agentic-toolkit>
  - <https://github.com/simulink/skills>
- The `control-systems` plugin names MathWorks skills and tools only as identifiers (agent tables, install guide). No
  MathWorks skill, README, guideline, source or binary is included. Read the licence file of every upstream repository
  you install from; if you redistribute any MathWorks file, you are responsible for meeting its requirements. Your use
  of MATLAB and Simulink stays under your own MathWorks Software License Agreement.
- Upstream notes users should know: MathWorks limits the MCP server to local use by a single person, and the server can
  send anonymised usage data to MathWorks unless you opt out (the registration example sets `--disable-telemetry=true`).

### CAD, simulator and other software

- LTspice, MATLAB/Simulink, any CAD application, Claude Code and the Codex CLI are not part of this repository. Their
  licence terms are for each user to check.
- MCP servers are not bundled. Any server a user registers (for example an LTspice server or a CAD server of their
  own) is a separate work under its own licence.

---

## 3. Not included

- No code, patches, tool-name lists or other material of xuio/ltspice-mcp is included in this repository.
- No MathWorks software, skills, toolkits, MCP server binaries or documentation are included.
- No standard text and no standard tables are reproduced; standards appear as identifiers, formulas and individually
  cited values only.

---

## 4. Trademarks and non-affiliation

All product and company names are the property of their owners and are used only to identify the software the agents
work with. This project is independent and is not affiliated with, endorsed by or sponsored by any of the owners
below. Mentioning a product does not imply compatibility, certification or approval by its vendor.

| Name | Owner |
|---|---|
| LTspice | Analog Devices, Inc. This project is independent of, and not affiliated with, endorsed by, or sponsored by, Analog Devices, Inc. The plugins contain no simulator software, no vendor help text and no vendor library. |
| MATLAB, Simulink | The MathWorks, Inc. This project is not affiliated with, endorsed by or sponsored by The MathWorks, Inc. |
| Claude, Claude Code | Anthropic, PBC |
| Codex | OpenAI |
