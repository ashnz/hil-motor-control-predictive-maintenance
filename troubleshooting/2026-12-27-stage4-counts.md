# 27 December 2026 · Low-speed feedback jumps

In the 137 rpm no-load test, the 100-count encoder at 5 ms reports mostly 120 rpm with jumps to 240 rpm. The shaft also oscillates because each jump changes the voltage request.

A 5 ms window contains only 1.14 counts on average at this operating point. Rounding the cumulative position before differencing makes each additional edge worth 120 rpm. Do not tune the PI against the displayed staircase alone.

**Verified mitigation in simulation** — Hold gains, command and sample time constant and compare lowCoarse5 against low5 in run_digital.m. At 1024 counts per revolution, each edge is worth 11.71875 rpm. The shaft variation over 4–5 s drops from 9.675 to 0.897 rpm peak to peak. The estimator still jumps between 11 and 12 counts. Check the actual encoder specification before choosing a measurement window. A longer counting window trades finer resolution for delay.
