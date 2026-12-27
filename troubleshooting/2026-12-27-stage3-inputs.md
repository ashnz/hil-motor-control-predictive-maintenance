# 27 December 2026 · Piecewise constant inputs

The first compile of XD3420_PI_Tests failed for Target rpm and Torque Nm. Both From Workspace blocks had interpolation disabled while their default end behavior still requested extrapolation.

In create_pi_tests.m set Interpolate to off and OutputAfterFinalValue to Holding final value on both blocks. This holds each command to the next breakpoint. The next build compiled and the initial step reproduced the Part 1 peak of 3066.033 rpm. Check both settings together when adding new inputs.
