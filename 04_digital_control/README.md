# Stage 4 · Digital speed control

## Part 2 · Validated simulation

Start with [the validation report](VALIDATION.md) and [the final model](XD3420_Validated.slx). The selected loop estimates speed over 10 ms, computes a new command every 5 ms and applies it one tick later. Run `run_validation` with the model closed for all 12 checks. Part 1 below records the original 5 ms estimate for comparison.

[Count resolution](../troubleshooting/2026-12-27-stage4-counts.md) · [PI verification](../troubleshooting/2026-12-27-stage4-pi-check.md) · [Counter rollover](../troubleshooting/2026-12-27-stage4-rollover.md)

## Part 1 · Sampled PI and ideal incremental encoder

[Model diagram](results/20261227_210732/diagram.png) · [Plots](results/20261227_210732/digital.png) · [Metrics](results/20261227_210732/metrics.csv) · [Example pulse data](results/20261227_210732/pulse_example.csv)

The independent recurrence below matched the applied voltage at every tick of all eight digital trials. In the coarse 137 rpm test the final return inside ±2% lasted only about 2.4 ms before the run ended. Treat that case as persistent ripple. Its reported 4.898 s last crossing provides no evidence of sustained settling.

27 December 2026 · Simulink and Simscape R2026a · Simulation only

The working design uses a **5 ms control interval (200 Hz)** and an assumed 256 cycles per shaft revolution per channel with ×4 decoding. The project report mentions encoder feedback but gives no verified resolution. All results use the provisional Stage 3 plant. There is no STM32 deployment.

### Reproduce the experiment

From 04_digital_control, close XD3420_Digital and XD3420_PI_Tests and run `dest = run_digital`. The script loads the continuous model from the sibling 03_speed_control folder, then runs eight digital cases on XD3420_Digital.slx. Both use the same xd3420_parameters.m values. Generated MAT logs remain local. Use `analyse_digital(dest)` to repeat analysis. For a fresh build in a clean sibling directory, copy the MATLAB files and run `create_digital` first. The builder refuses to replace an existing model.

To explore the model interactively, open XD3420_Digital.slx. Set **Use encoder** to 1 for count feedback or 0 for sampled ideal shaft speed. Run and open **Motor speed** for reference and actual speed. Compare out.measured_rpm with out.speed_rpm to distinguish what the PI sees from what the shaft does. The script overrides parameters per case without saving those changes.

### Follow the blocks

1. **Reference ZOH** samples the command. **Speed error** subtracts measured rpm at its bottom − port from the reference at its left + port.
2. **Speed PI** uses discrete time, parallel form, Forward Euler, initial integral output 0 V, Kp = 0.0038 V/rpm, Ki = 0.06 V/(rpm·s), back-calculation Kb = 40/s. Internal and external output limits are 0–12 V. The voltage is held between ticks while the motor evolves continuously.
3. **Shaft Sensor** port A → **Revolutions** (rev) → **Sample angle** → **Counts per rev** → **Edge counter** (floor). **Delta counts** subtracts the output of **Previous count** (Unit Delay, initial 0) from the current integer count. **Encoder rpm** converts that difference to rpm. **Feedback** selects the signal sent to Speed error.
4. The ideal counter accumulates all edges between samples. A/B pulses in the plot are an illustration reconstructed from interpolated angular position over 5 ms at low speed. The model does not poll two logic pins at 200 Hz. It assumes an ideal external quadrature counter, without rollover, missed edges, noise or latency.

```
count[k] = floor(N × shaft revolutions[k])
rpm[k]   = (count[k] − count[k−1]) × 60 / (N × Ts)
raw[k]   = Kp × error[k] + integral[k]
u[k]     = min(12, max(0, raw[k]))
integral[k+1] = integral[k] + Ts × (Ki × error[k] + Kb × (u[k] − raw[k]))
```

### Choosing the interval

At 3000 rpm the shaft moves 50 turns per second. With 1024 counts per turn that gives 256 counts per 5 ms. The approximate mechanical time constant is 67.7 ms, about 13.5 updates. The speed estimate averages the previous interval, so longer windows add delay. A 5 ms trial balances resolution and load response across the tested points.

| Feedback | rpm per count | Startup overshoot | Minimum under load (rpm) | Recovery (s) |
|---|---:|---:|---:|---:|
| Continuous ideal | — | 0.039% | 2893.79 | 0.1532 |
| Sampled ideal, 5 ms | — | 0.181% | 2889.93 | 0.1528 |
| Encoder, 1 ms | 58.594 | 0.074% | 2892.49 | 0.1528 |
| Encoder, 5 ms | 11.719 | 0.245% | 2887.37 | 0.1516 |
| Encoder, 10 ms | 5.859 | 0.685% | 2879.89 | 0.1508 |

### Test conditions and interpretation

Five seconds from rest, 3000 rpm at 0.1 s, −0.008 N·m from 2 to 3.5 s. The 5 ms encoder case settled in 0.1813 s, reached 2999.999 rpm averaged over the final 0.1 s of load and peaked at 2.886 A. The ideal drive has no current protection. The discrete controller uses the same gains as Stage 3. A shorter settling time here comes with more overshoot.

For 137 rpm from 0.1 s without load, expect 11.69 counts per 5 ms. The estimate switches between 128.91 and 140.63 rpm. Mean shaft speed over 4–5 s was 136.999 rpm. Reducing resolution to 100 counts per turn increased shaft variation from 0.897 to 9.675 rpm peak to peak. The two low-speed panels use different vertical scales.

Startup settling and load recovery measure time from the event to the first sample after the last ±2% violation in the relevant interval. Startup ends at the load event or at 5 s for unloaded runs. The CSV reports shaft and feedback peak-to-peak ranges and mean shaft speed over 4–5 s. Count RMSE compares the estimate to the unquantized angle change over each window ending in that second. NaN marks inapplicable metrics or no settling. Solver ode23t uses a 1 ms maximum step and 1e−6 relative tolerance. Refining to 0.2 ms and 1e−8 changed the 5 ms load minimum by less than 0.006 rpm.
