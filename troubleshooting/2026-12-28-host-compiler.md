# 28 December 2026 · Host compiler absent from MATLAB

MATLAB Coder was available but mex listed no installed C compiler. Arm GCC targets the microcontroller and cannot produce the required Windows DLL.

Generate portable C with GenCodeOnly. Build it locally with Zig 0.14.1 using build_host.ps1. The first sandboxed compiler invocation exited unsuccessfully. The approved native build succeeded. MATLAB settings were unchanged. Run python check.py in 06_sil to verify all 3013 ticks. The independent closed-loop script checks the quantized PWM command against the motor equations.
