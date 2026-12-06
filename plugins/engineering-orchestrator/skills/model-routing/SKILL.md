---
name: model-routing
description: Alias-based model roles (planner, implementer, reviewer) used by the agents in these plugins, how to read them, and how to change them. Use when the user asks which model an agent uses, about cost or speed, or how to change a role's model.
---

# Model routing

The plugins assign models by role using aliases only. No agent pins a full model identifier, so an alias follows whatever the installed Claude Code release maps it to.

## Role to alias
| Role | Alias | Used by |
|---|---|---|
| Orchestrator | `opus` | `engineering-orchestrator:orchestrator` |
| Planner (requirements, design, calculations, control design) | `opus` | the planner agents of the domain plugins |
| Reviewer (domain review, independent review coordination) | `opus` | the reviewer agents and `independent-review-coordinator` |
| Implementer or builder (writes model files, circuit files, scripts) | `sonnet` | the implementer and builder agents |
| Analysis and interpretation roles | follows the domain plugin's agent file | see each agent's frontmatter |
| Any role the user wants to follow the main session | `inherit` | set by the user, not shipped as default |

The authoritative value is the `model:` line in each agent file. This table describes the intent; if they differ, the agent file wins and the table should be corrected.

## Why this split
- Planning and review decide what is right, and mistakes there are expensive to find later, so they use the stronger alias.
- Implementation follows an approved plan with explicit checks, so it uses the faster alias. Errors are caught by G4 and G5, not by the implementer's confidence.
- A stronger model does not remove the need for verification. Do not skip a gate because a role runs on a stronger alias.

## Changing a model
- Per run: ask the user to choose; Claude Code lets the caller set a model when an agent is started, subject to its current rules. Check the current Claude Code documentation for the exact precedence between the caller's choice, an environment override and the agent file.
- Persistently: copy the agent file into your own project agents folder under a different name, edit `model:`, and refer to that copy. Do not edit files inside the installed plugin cache; an update overwrites them.
- Keep aliases (`opus`, `sonnet`, `haiku`, `inherit`) rather than full identifiers in your copy, so it keeps working after Claude Code updates.

## What not to do
- Do not assume the alias resolves to the same model on every machine or date.
- Do not use a weaker alias for a reviewer to save cost on a critical calculation.
- Do not use model names from memory in reports; report the alias and, if the user needs it, the identifier shown by the running session.
