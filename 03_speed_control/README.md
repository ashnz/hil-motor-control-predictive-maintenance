# Stage 3 · XD-3420 speed control

## Part 2 · Selected controller

Run `run_pi_tests` with XD3420_PI_Tests.slx closed to repeat the nine simulations. The selected gains are Kp = 0.0038 and Ki = 0.06 with back-calculation. [Read the test report](PI_TESTS.md) for the current tradeoff, speed changes, saturation recovery and load rejection. The supplied models run independently of the earlier Stage 2 files. Rebuilding the Part 1 diagrams from scratch requires the local rebuilt Stage 2 model.

## Part 1 · First continuous PI loop

27 December 2026 · The fixed 12 V check reproduced 3500 rpm, 0.310 A steady and 3.03739 A peak. The 3000 rpm command settled at 3000 rpm with 0.13764 s rise, 0.32018 s settling and 3066.03 rpm peak (2.201% overshoot). Current peaked at 1.59249 A and settled at 0.26571 A. Voltage peaked at 11.0206 V and settled at 10.2857 V. Neither limit was active after the step.

[Diagram](results/20261227_204340/diagram.png) · [Response](results/20261227_204340/response.png) · [Metrics](results/20261227_204340/metrics.csv)

Run `run_stage3` from this directory with both models closed in MATLAB R2026a with Simulink, Simscape and Simscape Electrical. The script runs the 12 V check first, checks the feedback connections and gains, and writes timestamped MAT files, metrics and plots. To review the diagram afterwards, run `open_system('XD3420_PI')`. To regenerate the models in a clean sibling folder, copy the five MATLAB files there and run `create_stage3` before `run_stage3`. The builder needs the rebuilt ../02_motor_modelling/XD3420_OpenLoop.slx and protects existing models. The saved Stage 3 models use their local xd3420_parameters.m.

### Follow the wires

1. In XD3420_SourceCheck, replace the DC Supply on a copy with a Controlled Voltage Source. Feed a Constant of 12 through the Simulink-PS Converter named Volts, unit V. Verify the same unloaded speed, final current and peak current as Stage 2.
2. In XD3420_PI, replace the constant with a Step named Target rpm (0 to 3000 at 0.1 s). Connect it to the left + input of Speed error. Connect Shaft Sensor W through the RPM converter (rpm) to the bottom − input. Sum signs are `|+-`. Motor speed scope inputs 1 and 2 show target and shaft speed respectively.
3. Feed error to Speed PI (PID Controller, PI, continuous parallel form, initial integral output 0). Connect its output through an external Saturation [0, 12] V to Volts. Log the request before limiting and voltage after limiting.
4. At rest the proportional term immediately requests 0.002 × 3000 = 6 V. The integral builds while speed is low. Above target the error becomes negative and the integral falls. At zero error the stored integral supplies the holding voltage.

### Why these trial gains?

With zero external load, winding current i and shaft speed ω in rad/s obey L di/dt = V − Ri − Ke ω and J dω/dt = Kt i − Bω. Eliminating i and converting speed to rpm gives

```
G(s) = (60/2π) Kt / [(Ls + R)(Js + B) + Kt Ke]
     ≈ 0.2814 / (2.2596e−8 s² + 6.5356e−5 s + 9.6474e−4) rpm/V
C(s) = Kp + Ki/s
```

[pi_design.m](pi_design.m) checks the original trial pair against a reduced model. Since L/R ≈ 0.346 ms is short compared with τ ≈ 67.71 ms, use G ≈ K/(τs+1), K = 291.667 rpm/V for initial design only. The closed-loop denominator becomes τs² + (1 + K Kp)s + K Ki. Choosing damping ratio 0.8 and natural frequency 14.7 rad/s near 1/τ as a consistency check gives

- Kp = (2ζωnτ − 1)/K ≈ 0.00203 V/rpm, rounded to 0.002.
- Ki = τωn²/K ≈ 0.05017 V/(rpm·s), rounded to 0.05.

The full linear model retains inductance. Its closed-loop poles are approximately −2869 and −11.7 ± 8.9j per second. The controller zero at −25 per second also affects overshoot. These poles describe unsaturated operation.

### Simulation conditions and limits

Start from rest, no external torque, 5 s normal simulation, ode23t, maximum step 1 ms, relative tolerance 1e−6. Rise time uses interpolated 300 and 2700 rpm crossings. Settling uses the last return to 2940–3060 rpm relative to the command time. Final values are time averages over the last 0.5 s. Peaks are sampled. Limit durations use left samples after the command, ignoring sub-picosecond timestamp rounding.

The provisional motor fit still needs physical validation. This ideal voltage source and shaft sensor omit PWM, driver losses, encoder quantization, sampling and current protection. The first loop has no anti-windup. Loaded performance and recovery from clipping remain open.
