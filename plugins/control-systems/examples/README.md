# Examples

All examples are synthetic and written for this plugin. They are source text only: the repository contains no `.slx`
or `.mat` files. Models and data files are generated on your machine, in your own work folder.

## first-order-pid

A feedback loop around a first-order plant `G(s) = K / (tau*s + 1)` with a PID controller whose derivative term is
filtered. The shipped parameters set `Kd = 0`, so the controller is a PI controller placed by pole placement
(`wn = 8 rad/s`, `zeta = 0.8`). A derivative term is not needed for a first-order plant, and an ideal derivative acting
on a step reference produces an impulse; the filtered form is kept in the code so that you can experiment with it.

| File | Needs | Purpose |
|---|---|---|
| `first_order_pid_params.m` | MATLAB | One place for the invented parameter values and the pole-placement formulas. |
| `first_order_pid_analysis.m` | MATLAB (no toolbox functions) | Poles from polynomial algebra and from the state matrix, step response by `expm` and by direct `ode45` integration, overshoot, rise and settling time, self-checks. |
| `build_first_order_pid_model.m` | MATLAB and Simulink (base blocks) | Script that creates, saves, reopens and simulates the same loop as a `.slx` file, then compares it with the analysis result. Refuses to overwrite an existing file. |

### Use

Copy the three files into your MATLAB work folder (for example `matlab-work/first-order-pid/`), then in MATLAB:

```matlab
res = first_order_pid_analysis();
build_first_order_pid_model(pwd, "first_order_pid_r01");
```

Or ask `control-systems-engineer` to review and adapt the analysis, and `simulink-engineer` to build the model from a
specification written with `guides/model-spec-template.md`.

### Expected behaviour (hand calculation and an independent re-computation)

For the shipped parameters the closed-loop characteristic polynomial of the PI case is
`0.5*s^2 + 6.4*s + 32 = 0`, which gives poles at `-6.4 +/- 4.8i` (natural frequency 8 rad/s, damping 0.8). The loop also
contains the pole at `-1/Tf = -100` of the derivative filter, which is cancelled by a zero while `Kd = 0`. The closed-loop
DC gain is 1 because of the integrator.

An independent re-computation outside MATLAB (a Python fourth-order Runge-Kutta integration of the same loop equations,
not part of this repository) gave about 11.4 % overshoot, about 0.126 s 10-90 % rise time and about 0.63 s 2 %
settling time. The overshoot is larger than the 1.5 % of an ideal second-order system with this damping, because the
PI controller adds a closed-loop zero at `-Ki/Kp`.

### Status

Run once by the author in a private setup (MATLAB R2026b with Simulink, macOS, outside this repository). Both scripts
completed and every self-check printed `OK` (poles and state-space agree to about 1e-13, `expm` and `ode45` responses
agree to about 4e-11, the Simulink output agrees with the state-space response to about 9e-6). The printed overshoot,
rise time and settling time (11.43 %, 0.126 s, 0.628 s) match the independent computation above.

This is a development run, not a verification of the published package: it was not repeated from an exported copy of
the repository, not on Windows, and not through the MCP server or the agents. Treat the examples as UNVERIFIED for your
installation until you have run them. The script messages `OK` and `MISMATCH` are self-checks of the script, not a review.
