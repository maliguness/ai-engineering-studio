# Install and dependencies

This plugin contains agents and guides only. It does not contain, download or install any MathWorks software, skill,
MCP server or toolkit. You obtain those yourself from the official sources, under MathWorks' own terms.

Status of this guide: written from the upstream documentation and a private development setup. It has not been
tested on the public package, and not on Windows. See the verification table in the plugin README.

## 1. What you need

| Component | Source | Needed for |
|---|---|---|
| MATLAB, with your own licence | MathWorks | everything in this module |
| Simulink, with your own licence | MathWorks | `simulink-engineer`, model-based work of `control-systems-engineer` |
| MATLAB MCP Server (official) | https://github.com/matlab/matlab-mcp-server | running MATLAB code from the agents (`mcp__matlab__*` tools) |
| Simulink Agentic Toolkit (official) | https://github.com/matlab/simulink-agentic-toolkit | the model inspection/editing tools (`model_*`) that the server loads as an extension |
| MATLAB Agentic Toolkit (official, optional) | https://github.com/matlab/matlab-agentic-toolkit | MATLAB skills the agents can load by name |
| Simulink skills repository (official, optional) | https://github.com/simulink/skills | one additional Simulink skill |
| Claude Code `>=2.1.334` | Anthropic | the agents; behaviour was observed on 2.1.334 only |
| Plugins `engineering-orchestrator`, `engineering-verification` | this marketplace | installed automatically as declared dependencies |

Without the MATLAB MCP Server the agents can still write scripts, but nothing is executed and every result must be
reported as not executed. Without the Simulink toolkit extension the `model_*` tools are missing and
`simulink-engineer` cannot build or inspect models.

## 2. MathWorks licence terms and attribution

- Each upstream repository carries its own licence file. Read it before you install or redistribute anything.
  The terms of the MATLAB and Simulink toolkits and server are BSD-style notice-retention conditions plus a
  restriction to use together with MathWorks products and services. The separate Simulink skills repository
  states a different licence in its own file.
- If you copy or redistribute any MathWorks file, you are responsible for keeping the copyright notice, the licence
  conditions and the disclaimer that the upstream licence requires, and for observing its field-of-use limitation.
- This plugin does not include MathWorks material and does not relicense it. Naming a tool or skill in an agent file
  is a reference, not a copy.
- Your MATLAB and Simulink use stays under your own MathWorks Software License Agreement.
- MATLAB and Simulink are registered trademarks of The MathWorks, Inc. This project is not affiliated with, endorsed
  by or sponsored by The MathWorks, Inc.

## 3. Upstream usage notes (stated by MathWorks; repeated here as facts you should know)

- The MCP server is meant for local use by one person with that person's own MATLAB. MathWorks excludes use of one
  server instance by a group. Do not host a server for several people; ask MathWorks if you need shared use.
- The server can send anonymised usage data to MathWorks. Collection is on by default; upstream documents the option
  `--disable-telemetry=true` to opt out. The registration example below sets it. Remove it only if you accept
  collection.
- `--matlab-session-mode=new` starts a separate MATLAB session for the server. The `existing` mode connects to a session
  you prepared in advance and needs an additional MATLAB add-on; the default `auto` mode tries that first. Read the
  upstream README before using either.
- The agents' rules assume that each agent run has its own session and that state is exchanged through files
  (see `agent-rules.md`).

## 4. Install steps

1. Install MATLAB (and Simulink) following MathWorks' instructions. Note the MATLAB root folder.
2. Download the official MATLAB MCP Server release for your platform from the repository above and place the binary
   somewhere you control. Verify the download the way the upstream README recommends. On macOS you can also inspect
   the code signature in your own terminal.
3. Optional but required for Simulink model tools: obtain the Simulink Agentic Toolkit from the repository above and
   follow its README to install it and to find its tool extension file. Note the path of that JSON file.
4. Optional: install the official skills from their repositories, following each README. This plugin does not
   install or update them.
5. Create the work folder for MATLAB tasks, for example `matlab-work/` in your project root.
6. Register the server in your own project under the name `matlab` (the agents' tool lists use
   `mcp__matlab__*`; a different name hides the tools from them):

   ```text
   claude mcp add --transport stdio --scope project matlab -- <MATLAB_MCP_SERVER_BINARY> \
     --matlab-root=<MATLAB_ROOT> \
     --matlab-session-mode=new \
     --matlab-display-mode=nodesktop \
     --initial-working-folder=<ABSOLUTE_PATH_TO_PROJECT>/matlab-work \
     --disable-telemetry=true \
     --extension-file=<PATH_TO_SIMULINK_TOOLKIT_EXTENSION_JSON>
   ```

   Replace every `<...>` placeholder with your own absolute path. Drop the `--extension-file` line if you did not
   install the Simulink toolkit. A project-scope registration is shown as pending until you approve it.
   The repository's `config-templates` folder may contain an equivalent template for the `matlab` server.
7. Start a new Claude Code session in the project, run `/mcp`, and confirm that `matlab` is connected.

## 5. Check the setup

Ask `matlab-engineer` to run a short check and report the result:

1. Print the MATLAB release (`version`) and the list returned by the toolbox-detection tool, with licence identifiers
   removed.
2. Run `which` for one function you intend to use from a non-base product, if any.
3. Evaluate a small expression such as `2 + 2` and report the output.
4. If Simulink is installed: ask `simulink-engineer` to report whether the `model_*` tools are visible.

If a step fails, the agent must report the error text, not guess a cause.

## 6. Skills the agents may use when they are installed

Names only; the content belongs to MathWorks and stays upstream.

| Agent | Skill names it may load |
|---|---|
| `matlab-engineer` | `matlab-debug-code`, `matlab-review-code`, `matlab-write-tests`, `matlab-run-tests`, `matlab-analyze-data`, `matlab-import-export-data`, `matlab-build-chart`, `matlab-optimize-performance`, `matlab-create-live-script`, `matlab-read-documentation` |
| `simulink-engineer` | `building-simulink-models`, `simulating-simulink-models`, `specifying-plant-models`, `specifying-mbd-algorithms`, `arranging-simulink-layouts`, `finding-simulink-examples`, `simulink-solver-profiler-analyzer` |
| `control-systems-engineer` | `specifying-plant-models`, `specifying-mbd-algorithms`, `matlab-write-tests`, `matlab-run-tests`, `matlab-review-code`, `matlab-build-chart`, `matlab-read-documentation` |

Some of these skills assume products that you may not have. The agents follow `agent-rules.md` section 4 in that case.

## 7. Known limits

- Windows (native) is NOT TESTED.
- Whether the server starts MATLAB at session start or on first use was not measured for this package. Register the
  server only in projects that need it.
- Any server enabled in a session is part of that session's tool pool; see the README statements.
- Tools added to the server or toolkit in later versions are not in the agents' `tools` lists and are therefore not
  offered to them until the lists are updated.
