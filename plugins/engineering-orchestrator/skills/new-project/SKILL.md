---
name: new-project
description: Create a new engineering project folder from the plugin's generic template (STATUS, requirements, design plan, calculations, implementation log, verification, reviews, deliverables). Use when the user starts a new assignment, design task or analysis and no project folder exists yet.
---

# New project

## Inputs to confirm with the user
1. Project short name. Build the folder name as `<year>-<short-name>`: lowercase letters, digits and hyphens only, no spaces, at most 40 characters.
2. Parent folder. Default `projects/` under the current working directory. Use another parent only if the user names it.
3. Unit system and language of the documents (default SI, English).
4. The input documents (brief, data sheets, drawings). The user places them in `00-brief/` themselves; you do not alter or move their originals.

## Procedure
1. Use Glob to check that `<parent>/<year>-<short-name>` does not exist. If it exists, stop and ask; never overwrite.
2. Locate the template folder: `${CLAUDE_PLUGIN_ROOT}/templates/project/`. Use Glob to list it and Read to read each file.
3. For every template file, Write the same relative path under the new project folder, replacing the header placeholders (project name, date, unit system). Leave all other placeholders for the gate owners to fill in.
4. Create `00-brief/README.md`, `03-calculations/README.md`, `reviews/README.md` and `deliverables/README.md` from the template so that no folder is empty.
5. Tell the user which files were created and where to put the brief. Set G1 as the next gate in `STATUS.md`.

## If the template folder cannot be read
The substitution of `${CLAUDE_PLUGIN_ROOT}` in skill text, and read access to the plugin directory, were not verified for these plugins. If the path is unresolved or reading it is refused, do not guess a path. Say so, and create the files from the section lists in `engineering-orchestrator:artefact-contract` instead. Tell the user the result is built from the contract text, not from the template files.

## Rules
- Do not run commands; this skill needs only Glob, Read and Write.
- Do not copy anything outside the template and the user's own inputs into the project.
- Do not put secrets or personal data in the project files.
- After creation, offer the next step: `G1`, with the planner agent of the project's domain (see `routing`).
