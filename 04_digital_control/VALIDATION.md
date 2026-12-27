# Digital PI validation · Stage 4 Part 2

27 December 2026 · MATLAB R2026a, Simulink and Simscape · Simulation only

**Selected design:** estimate speed over a rolling 10 ms window and update the PI every 5 ms. The model includes one 5 ms delay between computing and applying voltage. This is a latency test assumption. The physical encoder and execution time remain unverified.

![Window, load and 16-bit rollover tests](results/20261227_211229/validation.png)

## What changed

The new [XD3420_Validated model](XD3420_Validated.slx) starts from XD3420_Digital. It retains the 1024 counts/revolution assumption, forward Euler PI, Kp 0.0038, Ki 0.06, back-calculation gain 40/s and 0–12 V limits.

1. **Timer16** casts cumulative edges to unsigned 16-bit with saturation disabled. **Read timer** converts to double before subtraction. **Window** stores the previous reading from W ticks ago, initially zero.
2. **Delta counts** subtracts the delayed reading (−) from the current reading (+). **Signed delta** wraps the difference to int16. **To double** converts it before scaling. This recovers signed travel only when the actual magnitude is strictly below 32768 counts per window.
3. **Encoder rpm** multiplies signed travel by 60/(1024 × W × 0.005). W = 2 averages the last two 5 ms count increments, equivalent to a moving average. The measurement resolution is 5.859375 rpm per count. The PI still runs at 200 Hz.
4. **Latency** delays the limited PI output one sample before the external voltage limit. The first applied voltage is zero. The block models a fixed computation delay and excludes jitter.

## Window selection

All three rows below include the same one-tick delay. The first two columns of results come from unloaded 137 rpm trials over 4–5 s. The last two come from separate 3000 rpm trials with opposing torque.

| Window | Feedback range (rpm) | Shaft range (rpm) | Load minimum (rpm) | Release peak (rpm) |
|---|---:|---:|---:|---:|
| 5 ms | 11.719 | 0.908 | 2881.28 | 3118.71 |
| **10 ms** | **5.859** | **0.640** | **2877.57** | **3121.88** |
| 20 ms | 2.930 | 0.417 | 2870.33 | 3130.28 |

The 10 ms window cuts feedback variation in half and reduces shaft variation by about 30% compared with 5 ms. The cost is an extra 3.71 rpm dip under load. The longer 20 ms window adds another 7.24 rpm dip. These tests support 10 ms as a compromise. The actual hardware may change that decision.

## Independent checks

- **Delay alone.** At 10 ms window length the load minimum fell from 2884.26 to 2877.57 rpm when one tick of delay was added. The 5 ms window without delay reproduced Part 1's 2887.37 rpm minimum.
- **Selected setup.** From rest, command 3000 rpm at 0.1 s. Settling took 0.1713 s with 0.290% overshoot and peak current of 2.891 A. Apply −0.008 N·m from 2 to 3.5 s. The simulated shaft returned within ±60 rpm after 0.1481 s and averaged 3000.04 rpm over the final 0.1 s of load.
- **Rollover.** Three wraps occurred in each 3000 rpm run. The expected Simulink wrap diagnostics at Timer16 and Signed delta were left enabled. Every measured value was checked against travel from the unwrapped edge counter. Every controller and delayed voltage sample was checked against a separate PI recurrence. See the [troubleshooting note](../troubleshooting/2026-12-27-stage4-rollover.md).
- **Saturation.** An unreachable 4000 rpm command followed by 2000 rpm at 2 s recovered to ±2% in 0.1861 s. Peak current was 3.037 A. This ideal drive lacks current protection.
- **Numerics.** All runs last 5 s with ode23t, maximum step 1 ms and relative tolerance 1e−6. Refining to 0.2 ms, relative tolerance 1e−8 and absolute tolerance 1e−10 changed the load minimum by 0.0053 rpm. This checks numerical consistency only.

## Repeat the 12 tests

With the model closed, run `dest = run_validation` from 04_digital_control. The saved model itself is the combined case. Other cases use temporary overrides. Run `analyse_validation(dest)` to recheck saved MAT outputs. To rebuild the diagram, use `create_validated` in a clean folder with XD3420_Digital.slx and xd3420_parameters.m. Keep both scripts and model workspace files together.

[Diagram](results/20261227_211229/diagram.png) · [All metrics](results/20261227_211229/validation.csv) · [Test matrix](run_validation.m) · [Checks](analyse_validation.m)

Settling and recovery use the first sample after the last ±2% violation, requiring at least 50 ms of observation following the violation. The startup interval ends before 2 s. Shaft statistics use a 0.1 ms interpolation grid and feedback uses controller ticks over 4–5 s. Ranges are peak to peak. NaN marks inapplicable or unreached metrics. For the overload case the final target is 2000 rpm. Hardware timer configuration, missed edges, encoder noise, PWM, driver losses and code execution are outside this simulation.
