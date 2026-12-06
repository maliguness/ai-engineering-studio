# Contributing to AI Engineering Studio

Thank you for considering a contribution. This project is a set of Claude Code plugins made of text and configuration
(agent definitions, skills, guides, templates, installer scripts). Contributions are welcome if they keep the project
honest about what is verified and what is not, and if their provenance and licence are clear.

## Ground rules

1. **Language.** Documentation, agent text, skills and comments are written in English.
2. **Licence.** By submitting a contribution you state that you have the right to submit it and that it is licensed
   under the Apache License 2.0 (see [LICENSE](LICENSE)), in line with section 5 of that licence.
3. **No personal information.** No personal names (other than upstream authors in required notices), e-mail
   addresses, user names, absolute paths from your machine, machine names, account or tenant identifiers, UUIDs, or
   links to private workspaces.
4. **No secrets.** No passwords, tokens, API keys, licence keys, lease or session identifiers, or `.env` files. If you
   find one that is already in the repository, report it as described in [SECURITY.md](SECURITY.md).
5. **Text only.** The repository accepts text files only. No CAD files, models (`.slx`, `.mat`), binaries, archives,
   images, PDFs, logs or tool output dumps.
6. **Keep it small.** One topic per pull request. Do not mix a rewrite with a content change.

## Provenance and licence rules

Every file must have a known origin.

- **Your own text.** Write it yourself. Do not paste text from AI output that reproduces a source you cannot name.
- **Third-party text.** Do not copy third-party text, code, tables, prompts or documentation into the repository
  unless its licence allows redistribution and you add all of the following in the same pull request:
  1. the upstream project, version or commit, and licence;
  2. the unchanged upstream licence text under `licenses/` (or beside the material, as for existing reference
     material), and the upstream NOTICE file if one exists;
  3. an entry in `THIRD-PARTY-NOTICES.md`, and in `NOTICE` when the licence requires it (for Apache-2.0 material:
     a statement of every change you made, per section 4(b));
  4. an in-file note naming the source, if the file is derived from it.
- **Not acceptable:** material without a licence or under a licence that forbids redistribution or modification;
  vendor documentation, vendor help text, vendor libraries or vendor skills (for example MathWorks or Analog Devices
  material) unless the vendor's licence explicitly permits it and you have checked it; text of
  standards (ISO, DIN, ASME and similar) or tables copied from them. Standards may be referred to by identifier, with
  formulas and individually cited values.
- **Rewritten material.** Restating ideas from a source in your own words and structure is allowed where the source
  licence allows derived works, but it still needs the notice entries above. Say so in the pull request.
- Do not remove or shorten existing notices.

## Claims and tier labels

Do not state that something works unless it was checked on the public build. Use these labels, and keep them consistent
with [docs/claims-register.md](docs/claims-register.md):

| Label | Meaning |
|---|---|
| `Static-verified` | Checked without a model run: `claude plugin validate --strict` passes, files pass the repository lints, install and discovery were observed. |
| `Owner-verified (public build)` | Observed by the project owner in a real session on the public build, with a recorded result, CLI version, date and stated scope (for example an isolated configuration directory, stand-in servers, not a clean machine). See [docs/runtime-verification-macos.md](docs/runtime-verification-macos.md). |
| `UNVERIFIED` | Shipped, but not tested on the public build. |
| `EXPERIMENTAL` | Shipped for trying out; behaviour may change or fail. |
| `NOT TESTED` | No test was possible (for example Windows). |
| `Not supported` | Not provided in this release. |

Rules for claims:

- A tool call that returned success is not proof that a result is correct. Keep calculation results, model or tool
  readings and simulation results as separate evidence.
- Never report a check as passed if it was not run. Never report PASS for a review that was not performed.
- State the version and platform a statement was observed on. Do not generalise to other versions or platforms.
- Do not claim that agent tool lists are a security boundary or sandbox. They are a convenience scoping of tools.
- Do not publish benchmark, performance or test results of a third-party product.
- Update `docs/claims-register.md` and the plugin README when you change a claim.

## Agent and skill files

- Use model aliases only (`opus`, `sonnet`, `inherit`), never full model identifiers.
- Do not add `mcpServers`, `hooks`, `permissionMode`, `memory`, `initialPrompt` or `isolation` to plugin agent
  frontmatter; Claude Code ignores or restricts them for plugin agents. Plugins ship no `.mcp.json`.
- Use fixed MCP server names (`cad`, `ltspice`, `matlab`) in tool allowlists and templates.
- Keep agent names and skill names generic and role-based.

## Scripts and templates

- macOS scripts target zsh or bash; Windows scripts target PowerShell. Scripts must support a dry run for any change
  they make, must not change system-wide settings, and must not overwrite user files.
- Windows scripts are `NOT TESTED` until someone has run them on Windows and recorded the result. Say so.
- Configuration templates use `<PLACEHOLDER>` values only. They never contain real paths of a person, credentials or
  server addresses.

## Before you open a pull request

1. Run `claude plugin validate <plugin directory> --strict` for every plugin you changed and note the Claude Code
   version.
2. Check that the changed files contain no personal data, secrets or non-English text by reading the diff.
3. List in the pull request description: what changed, the source and licence of any third-party material, which
   tier labels you changed, and what you did not verify.

## Reporting problems

Use the issue tracker for bugs and questions. Report suspected vulnerabilities and accidentally committed secrets
privately, as described in [SECURITY.md](SECURITY.md).
