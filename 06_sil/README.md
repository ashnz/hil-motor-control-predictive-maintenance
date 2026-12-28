# Stage 6 · Generated C software-in-the-loop

28 December 2026 • [Interface](../05_stm32_integration/README.md) • [Processor test](../07_pil/README.md)

MATLAB Coder 26.1 generated C from speed_tick.m. A Windows native DLL built with Zig 0.14.1 runs that source through ctypes. This is a custom SIL harness. No compiler settings were changed in MATLAB.

![Generated C with analytical plant](closed_loop.png)

## Reproduce

1. In MATLAB R2026a, make 06_sil current and run generate_phase2. It reads combined, slowCombined and overload from the local Stage 4 results/20261227_211229. If those private MAT files are absent, rerun run_validation and point base at the new results folder. The CSV columns are seconds, timer, request, Stage 4 rpm and volts, MATLAB single rpm, volts and compare.
2. In PowerShell from 06_sil install the local compiler with `python -m pip install --target .tools --only-binary=:all: --no-deps ziglang==0.14.1` if missing. Run `./build_host.ps1` then `python check.py` and `python closed_loop.py`. Python requires NumPy, SciPy and Matplotlib. These scripts write replaceable derived test files. Archive any results you want to keep before repeating.
3. check.py creates vectors.inc for Stage 7. The host and target run the same generated algorithm with floating-point contraction disabled. Keep generated files and tool caches private.

## Evidence

[Replay metrics](summary.csv) · [Closed-loop metrics](closed_loop_summary.csv)

Three 5 s traces, each 1001 ticks, plus ten reset, signed rollover, invalid request and re-arm samples. All 3013 passed. Tolerances against the double-precision Stage 4 trajectories were 1e−5 rpm and 0.0001 V. Compare values were checked against the single-precision MATLAB reference to one count. Observed maxima were 0 rpm, 9.715 µV and 0 counts.

The closed-loop test uses an exact zero-order-hold state transition for armature current, speed and position under constant average voltage and torque over each 5 ms tick. At 3000 rpm an opposing 0.008 N·m load from 2 to 3.5 s gave a sampled minimum of 2878.46 rpm and final-second mean 3000.004 rpm. Low-speed mean was 136.997 rpm. The unreachable 4000 rpm request stepped down to 2000 rpm at 2 s and settled at 2000 rpm. Duty quantization changed shaft speed at sampled instants by at most 1.001 rpm versus unrounded voltage. Average voltage error stayed within half a compare count (1.429 mV).

The model omits switching ripple, driver losses, missed encoder transitions and physical hardware. Current sampled at 5 ms cannot resolve the sub-millisecond winding transient.
