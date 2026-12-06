# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-12-06 (release candidate, unreleased)

First public release candidate. Not yet tagged or published.

### Added

- Marketplace `ai-engineering-studio` with five plugins, each at version 0.1.0:
  - `engineering-orchestrator`: main-thread coordinator agent, process skills (gates, artefact contract, routing, model
    routing, new project, doctor, status, research) and generic project templates.
  - `mechanical-engineering`: CAD-independent planning, calculation, assembly, simulation-planning, drawing-planning and
    design-review method (5 agents, 3 skills). CAD-specific content is not part of this release.
  - `electronics-engineering`: plan, build, simulate, review workflow for SPICE-class simulation (4 agents, role
    guides, one synthetic example), with modified Apache-2.0 reference notes from sim-plugin-ltspice v0.2.3.
  - `control-systems`: MATLAB, Simulink and control-systems agents, three guides and one synthetic example
    (3 agents).
  - `engineering-verification`: evidence discipline and G5 review-report skills, plus an optional review-coordination
    agent that uses the Codex CLI when it is available (1 agent, 4 skills).
- Platform packages: `platform/macos` (Apple Silicon; shell installer, uninstaller, doctor) and `platform/windows`
  (native x64; PowerShell installer, uninstaller, doctor), with optional MCP configuration templates for the fixed
  server names `cad`, `ltspice` and `matlab`.
- Legal and governance files: Apache-2.0 `LICENSE`, `NOTICE`, `THIRD-PARTY-NOTICES.md`, `licenses/`, `SECURITY.md`,
  `CONTRIBUTING.md`, and a claims register (`docs/claims-register.md`).

### Known limitations

- Windows is NOT TESTED: the Windows scripts were never run on Windows.
- Execution of CAD, LTspice and MATLAB/Simulink jobs through MCP servers is UNVERIFIED or EXPERIMENTAL; no MCP server
  is bundled or registered by default.
- Independent review is performed only when the Codex CLI is installed and the user consents; otherwise reports state
  that independent review was NOT performed and never state PASS.
- Behaviour was observed on Claude Code 2.1.334 on macOS only.
- The copyright holder named in `NOTICE` is a placeholder until the owner confirms it.
