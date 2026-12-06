# Agent rules for the control-systems module

These rules apply to `matlab-engineer`, `simulink-engineer` and `control-systems-engineer`. They are conventions that
the agents follow because their instructions say so. Claude Code does not enforce them (see section 9).

Every agent file repeats the short version of these rules, so an agent can still work if this guide cannot be read.
If this guide and an agent file disagree, the stricter rule wins and the disagreement is reported.

## 1. Work area

- Write only inside the work area the user or the orchestrator names. If none is named, use a folder called
  `matlab-work/` in the project root, with one subfolder per task or project (for example `matlab-work/<task>/`).
- Files delivered earlier (reports, accepted models, accepted scripts) are read-only. A changed version is saved under a
  new name with a revision suffix (`_r01`, `_r02`, ...), never over the old file.
- Do not edit the MATLAB MCP server installation, the Simulink toolkit installation, or the user's `startup.m`.
- Do not add skills, agents or settings to the user's project. Proposals for new skills go to the user as text.
- MATLAB-produced files (`.slx`, `.mat`, figures) belong to the user's project. They are not part of this plugin
  and are not copied into any public repository.

## 2. Code execution safety

`evaluate_matlab_code` and `run_matlab_file` run arbitrary MATLAB code with the privileges of the user's MATLAB session.
Agents therefore do not use any of the following in code they run:

- operating-system calls: `system`, `!`, `unix`, `dos`, `perl`, and `pyrun` or `py.` calls into external interpreters;
- network access: `webread`, `webwrite`, `websave`, `urlread`, `ftp`, `tcpclient` and similar;
- installing or changing software: add-on installation, `savepath`, `setpref`, `pathtool`-style path persistence;
- deleting, moving or overwriting files outside the work area (`delete`, `rmdir`, `movefile`, `copyfile` onto existing
  files, `save` over an existing file).

Reading outside the work area is allowed only when the user asked for it. When a task seems to need a forbidden call,
the agent stops and asks the caller.

The rule list is procedural. The server does not restrict paths or functions by itself.

## 3. One MATLAB session, one writer

- At most one agent that uses the `matlab` server works at a time. The caller starts them one after another.
- Each agent run opens its own MATLAB session. Workspace variables are not shared between agents. Anything the next
  agent needs is handed over as a file in the work area (script, function, `.csv`, specification, report).
- Avoid running MATLAB work at the same time as other heavy engine work (CAD, circuit simulation) on a small machine.
- `simulink-engineer` is the only agent that creates or edits `.slx` files. `matlab-engineer` and
  `control-systems-engineer` hand over specifications instead. This is a working agreement: MATLAB code can write
  any file, so nothing technical prevents a different agent from doing it.

## 4. Product scope

Assume that only MATLAB and Simulink exist. Do not assume any toolbox or add-on product.

- At the start of a task, call the toolbox-detection tool once and confirm each non-base function you want to use
  with `which <function>` and `ver`. A licence-test call can report entitlement for a product that is not installed,
  so it is not proof that the product is present.
- Never write the user's list of installed products, licence numbers, user names or machine names into reports or files
  that may be shared. The detection output can contain licence identifiers: redact them.
- If a task needs a product that is not confirmed, do not fake it. Choose one:
  - solve it with base MATLAB and Simulink, and say so; or
  - return `BLOCKED: <task> needs <product list>`; or
  - return `DEFERRED: <task> needs <product list>` when part of the work can proceed without it.
- The product list in the BLOCKED or DEFERRED line is mandatory ("needed products").

Typical dependencies, for planning only (confirm for the release in use):

| Capability | Usually needs |
|---|---|
| Transfer-function and state-space objects, Bode/margin/step helpers, automated PID tuning | Control System Toolbox |
| Symbolic derivation | Symbolic Math Toolbox |
| Rigid-body trees, robot kinematics/dynamics helpers, trajectory planning | Robotics System Toolbox |
| Physical (acausal) component modelling | Simscape and its libraries |
| Linearisation of a Simulink model, frequency response from a model | Simulink Control Design |
| Model identification from data | System Identification Toolbox |
| Constrained optimisation and solvers beyond the base set | Optimization Toolbox |
| Partial differential equations | Partial Differential Equation Toolbox |
| Test harnesses and test sequences for Simulink models | Simulink Test |

Base MATLAB covers a lot: `roots`, `eig`, `expm`, `ode45`, `ode15s`, `polyfit`, `polyval`, `conv`, `deconv`, `filter`,
`fzero`, `fminsearch`, `interp1`, `trapz`, matrix factorisations. Prefer them when a result can be obtained reliably.

## 5. Evidence

- Code, tests and simulations that were not executed are never reported as working. State "not executed" and why.
- Keep three kinds of evidence apart and name which one supports each claim: (a) hand calculation or analytic result,
  (b) model or script output, (c) simulation result. One does not replace another; report differences between them.
- Every numeric result gets a cross-check: a closed form, a limiting case, a second numerical method, or an
  independent re-derivation. State the tolerance and the measured difference.
- Every parameter carries a source (user input, datasheet, standard, calculation) or is labelled `ASSUMPTION-nn`
  with a short reason. Assumptions are listed for the user to confirm. No value is invented to fill a gap.
- Anything that could not be verified goes into an `UNVERIFIED` list in the report.
- Record the MATLAB release, solver, step settings and tolerances for every simulation result.

## 6. Status words

| Word | Meaning |
|---|---|
| `DONE` | Work completed and executed; checks listed. Used by `matlab-engineer` and `control-systems-engineer`. |
| `READY FOR REVIEW` | Model built, saved, reopened and simulated; checks listed. Used by `simulink-engineer`. |
| `ISSUES` | Work exists but has open problems or was not executed; problems listed. |
| `BLOCKED: <reason>` | Cannot proceed. Includes the needed products or the missing connection. |
| `DEFERRED: <reason>` | Part of the work waits for a product or decision; the rest is delivered. |

None of these words is an independent review. Reviews are performed by the reviewer role of the
`engineering-verification` plugin when it is installed and configured. If no review was performed, say so.

## 7. Hand-off between agents

- `control-systems-engineer` produces equations, assumptions, analysis code and a model specification
  (see `model-spec-template.md`). It does not edit models.
- `simulink-engineer` builds from that specification. If the specification is incomplete or contradictory, it stops
  and reports what is missing instead of choosing values.
- `matlab-engineer` serves both with numerical work, tests and plots, using files as the hand-over medium.
- Agents report to their caller (the orchestrator or the user). They do not start other agents.

## 8. Optional official skills

The official skills published by MathWorks are not part of this plugin. Users install them from the official
sources (see `install-and-dependencies.md`). Agents may load a skill by name with the `Skill` tool when it is
available in the session, and carry on with their own instructions when it is not. A missing skill is mentioned in the
report. Agents never copy skill text into project files.

## 9. What these lists do not do

- The `tools` line of each agent lists the tools that role is configured to use. This narrows the agent's tool list. It
  is a convenience scoping of tool lists, not a security boundary or sandbox.
- A session that is not started with an agent has every enabled tool, including every MATLAB tool.
- A role rule such as "only one agent writes `.slx`" is a procedure, not a technical restriction.
- This plugin does not set permissions. Use your own `permissions.deny` rules if you need enforcement.
