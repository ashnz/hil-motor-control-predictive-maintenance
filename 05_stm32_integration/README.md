# Stage 5 · STM32F446RE controller interface

28 December 2026 • [Interactive Phase 2 lesson](Phase_2_lab.html) • [Stage 6](../06_sil/README.md) • [Stage 7](../07_pil/README.md)

![Controller ports](interface.png)

Open F446_Controller.slx with this directory current in MATLAB R2026a. The MATLAB Function block calls speed_tick.m. The three root inputs require a timed data set for a meaningful run. The saved model is a fixed-step 5 ms simulation harness. The Arm adapter is separate.

| Function | Pin or resource | Configuration |
|---|---|---|
| Encoder A/B | PB6 and PB7, AF2 | TIM4 CH1/CH2, mode 3, ARR 65535, no prescaler |
| PWM compare | PA8, AF1 | TIM1 CH1 mode 1, PSC 0, ARR 4199, output disabled |
| Tick | TIM6 | PSC 83, ARR 4999, poll update flag |
| Debug | PA13/PA14 | SWD preserved |
| Serial | PA2/PA3 | USART2 reserved, unused by replay |

The installed CubeMX F446R(C-E)Tx pin database confirms the three alternate functions. The Stage 1 clock profile gives both timer buses 84 MHz. At that timer clock TIM1 yields 84 MHz / 4200 = 20 kHz and TIM6 yields 84 MHz / 84 / 5000 = 200 Hz. The replay uses a separate 16 MHz reset clock and excludes these timers.

**Controller contract.** Initialize with enable false. Each tick reads a uint16 timer and a finite single-precision request. A disabled or out-of-range request clears delayed output, integral and count history. The simulated upper test command is 4000 rpm. The two-tick count difference wraps to signed range. Conversion assumes 1024 counts/rev, 10 ms window and travel below 32768 counts per window. Kp 0.0038, Ki 0.06, back-calculation 40/s, 0–12 V and one-tick delay carry over from Stage 4. Compare = round(350 × delayed volts), 0–4200. The C entry point is stateful, non-reentrant and assumes finite input.

**Verification.** The three sets of 1001 Simulink samples matched the MATLAB single-precision reference with zero rpm and compare differences and under 5e−14 V CSV roundoff. Run Stage 6 generation first. To rebuild, use create_interface in a clean copy without an existing SLX. Run link_io.ps1 to compile and partially link the CMSIS adapter and generated code. C math symbols are supplied by libm during final executable linking.

**Boundary.** f446_io.c is a build-only disarmed adapter. It assumes prior clock setup and a caller that polls faster than 5 ms. No live timer or pin validation, scheduler deadline test or motor actuation was performed. No driver enable, current limit, fault handling, watchdog or physical encoder specification has been validated. The 20 kHz carrier is a design choice. Confirm the driver, logic levels, encoder resolution and actual clocks before physical integration.
