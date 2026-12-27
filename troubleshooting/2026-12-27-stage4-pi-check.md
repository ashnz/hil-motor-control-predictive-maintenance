# 27 December 2026 · Checking discrete PI output

The independent comparison in analyse_digital.m failed when it used only a cumulative sum of Ki × Ts × error. That calculation assumes an unlimited controller. The model has saturation and back-calculation.

Recompute each voltage with the current integral, clip it to 0–12 V, then update the next integral using both error and 40 × (limited − raw) before advancing. Apply the same formula even when the normal 3000 rpm trial appears unsaturated.

Replayed all eight saved digital traces in 20261227_210732. The maximum absolute voltage difference was zero for every trial. The Simulink gains and model were unchanged. Keep the independent recurrence check when adding new test profiles.
