# Stage 3 · PI tuning and disturbance rejection

27 December 2026 · MATLAB R2026a · Simulation only

![Simulation results](results/20261227_205241/comparison.png)

## Controller choice

For a 3000 rpm step from rest at 0.1 s, prioritize short settling with little overshoot. Keep current visible as a separate constraint. The three trials use continuous parallel PI. Kp is in V/rpm and Ki in V/(rpm·s).

| Trial | Kp | Ki | Rise (s) | Settling (s) | Overshoot | Peak A | Peak V |
|---|---:|---:|---:|---:|---:|---:|---:|
| Initial | 0.0020 | 0.05 | 0.1376 | 0.3210 | 2.201% | 1.592 | 11.021 |
| Selected | 0.0038 | 0.06 | 0.1237 | 0.2096 | 0.039% | 2.898 | 11.454 |
| Higher Ki | 0.0038 | 0.08 | 0.0956 | 0.2209 | 2.037% | 2.923 | 12.000 |

The selected pair settled fastest and had the smallest overshoot of these trials. Its proportional term starts at 11.4 V. The resulting 82% increase in peak current versus the initial controller matters for future driver selection. No current limit is modeled. Retain the initial controller as a lower-current comparison.

## Three checks

1. **Command changes.** At 0.1, 1.5 and 3 s the targets were 1500, 3000 and 2000 rpm. Each reached its target with settling times of 0.209, 0.177 and 0.178 s.
2. **Saturation.** An intentionally unreachable 4000 rpm request at 0.1 s held the plant near 3500 rpm. At 2 s the target dropped to 2000 rpm. Without protection the PI requested up to 73.12 V upstream of the external 12 V limit. The applied voltage never exceeded 12 V. With back-calculation the controller output is already limited, so the logged 12 V is after internal limiting. Recovery to ±2% improved from 0.917 to 0.147 s. Both trials use the selected gains.
3. **Opposing torque.** Both simulations started the disturbance at 3000 rpm. The open-loop case uses zero P and I gains and a constant initial integral output of 10.285714 V from time zero. The closed loop starts at 0.1 s. Compare only the settled disturbance interval. A −0.008 N·m torque from 2 to 3.5 s reduced fixed-voltage speed to 2693.47 rpm throughout the settled loaded interval. PI dipped to 2893.79 rpm, returned within ±60 rpm in 0.153 s and held 3000 rpm at 0.537 A. Load removal caused a 3106.21 rpm peak. Both returned to 3000 rpm.

## How to reproduce

With the model closed, run `run_pi_tests` in 03_speed_control. This runs nine cases and writes a fresh results folder. For the diagram only, open XD3420_PI_Tests.slx and press Run for the selected load case. To rebuild the test model in a clean folder use `create_pi_tests` with XD3420_PI.slx and xd3420_parameters.m present.

- In Speed PI, enable output limits [0, 12] V and choose back-calculation, Kb = 40 per second. The integrator receives Ki × error plus Kb × (limited voltage − requested voltage). A 25 ms tracking time is a trial setting. Keep the external Saturation block for all cases.
- Follow Torque Nm through the Simulink-PS Converter in N·m to S of the Ideal Torque Source. Port R connects to the shaft and C to the fixed reference. Negative torque opposes positive rotation. Both From Workspace inputs hold their values between breakpoints.
- Use ode23t, 5 s, 1 ms maximum step, relative tolerance 1e−6. Rise uses interpolated 10–90% crossings. Settling uses the first recorded sample after the last ±2% violation within each interval. This explains the sub-millisecond difference from Part 1 interpolation. NaN means no recovery during the load. Loaded means use samples from 3.4 to 3.5 s.
- The open-loop drop agrees with (60/2π) R |T| / (RB + Kt Ke) within 0.1 rpm. Refining to 0.2 ms maximum step and 1e−8 relative tolerance changed both PI disturbance extrema by less than 0.003 rpm. Solver agreement checks numerical consistency. The provisional plant, ideal voltage drive and ideal shaft measurement still require physical validation.

[Diagram](results/20261227_205241/diagram.png) · [Tuning](results/20261227_205241/tuning.csv) · [Tracking](results/20261227_205241/commands.csv) · [Windup](results/20261227_205241/windup.csv) · [Load](results/20261227_205241/disturbance.csv)
