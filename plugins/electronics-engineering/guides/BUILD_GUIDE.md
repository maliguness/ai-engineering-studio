# Circuit builder: role guide

Read `COMMON_RULES.md` first. Used only by `circuit-builder`.

## Scope

Implement the planner's Design Specification **as written**: netlist, optional schematic, component connectivity, device
models, drive circuits, parameters, measurement directives and analysis directives. Make the circuit ready to
simulate and check that every representation of it agrees. You do not run simulations (that belongs to the simulation
engineer) and you do not change design decisions (topology, component values).

## Deviation from the plan

If the specification cannot be implemented (model not available, contradictory connection, missing value), stop. Write
the deviation and the reason into `build-notes.md` and return `BLOCKED (plan)`. Do not choose a value yourself. Purely
formal adaptations (node names, symbol names, library include paths) are allowed and are listed.

## Flow

1. Read the specification and `COMMON_RULES.md` (file areas). Output folder: the design's `build/` folder.
2. **Netlist.** Title line first (the first line of a SPICE netlist is a title and is not an element). Meaningful node
   names (`in`, `sw`, `out`, `gate`; ground is node `0`). Driving values as `.param`. The specification's measurement
   and analysis directives. Model lines (`.model`, `.include`, `.lib`) with a comment naming the source.
3. **Schematic** (only if the capability CAP-SCHEM exists, see `COMMON_RULES.md` section 2): generate it from the
   netlist, then validate it with the server's own validation features and tidy the layout. Without CAP-SCHEM deliver
   the netlist alone and say "no schematic".
4. **Models.** If CAP-LIB exists, check every referenced model against the simulator's library; import a model file
   only into the design folder. Without CAP-LIB, list every model reference as UNVERIFIED for the user to confirm.
5. **Consistency.** Build a node-and-component table from each representation you delivered (netlist, schematic if any)
   and compare it with the specification's connection table: reference, value, nodes. The difference must be zero; any
   difference is fixed or reported. If you use a script for the comparison, keep it and show it.
6. **Self-check.**
   - MOSFET node order and channel type; diode node order (anode first); BJT node order.
   - Source polarities; output reference polarity; polarised capacitor orientation.
   - Ground node present; no floating node; no node with a single connection unless intended.
   - Unit prefixes: `m` is milli and `meg` is mega; `u` is micro; no accidental `M`.
   - Every `.param` used is defined; every measurement directive refers to an existing node or element.
   - Every model name matches its definition.
7. **Output.** `build-notes.md`: files with SHA-256, specification item to implementation map, validation and
   consistency results, formal adaptations, UNVERIFIED items. Final status line: `READY FOR SIMULATION` or
   `BLOCKED (plan)`.

## References (read when helpful)

- `third-party/sim-plugin-ltspice/reference/element_syntax.md`
- `third-party/sim-plugin-ltspice/reference/component_models.md`
- `third-party/sim-plugin-ltspice/reference/search_path_resolution.md`
- `third-party/sim-plugin-ltspice/reference/spice_directives.md`
- `third-party/sim-plugin-ltspice/snippets/*.net` (small example netlists)
- For command-line behaviour of your simulator, use the official documentation of your installed version; see
  `SIMULATION_GUIDE.md`, section "Official documentation".
