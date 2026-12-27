# 27 December 2026 · Continuous clamping at the upper limit

The Ki = 0.08 trial stopped near 0.125685 s after 1000 consecutive zero crossings at the internal 12 V saturation and clamping logic. The smaller gain cases had run successfully. The partial batch 20261227_205044 is excluded from results.

In Speed PI under Output Saturation, retain limits 0 and 12 V and select back-calculation with Kb = 40 per second. This uses the difference between limited and requested voltage to unwind the integrator with a nominal 25 ms time constant. Leave zero-crossing diagnostics enabled.

Verification in 20261227_205241 — The same high-gain case completed 5 s with a peak of 3061.123 rpm and final speed of 3000 rpm. Repeat the intentional saturation case whenever the anti-windup implementation changes.
