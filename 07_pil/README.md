# Stage 7 · Processor-in-the-loop replay

28 December 2026 • NUCLEO-F446RE Rev A, device 0x421 • ST-LINK SWD

![Processor comparison and timing](processor.png)

## What actually ran

An Arm Cortex-M4F executable ran the MATLAB-generated speed controller on recorded inputs. The host embedded the three Stage 4 traces and ten edge cases in flash. The target ran them back-to-back and wrote 3013 records to SRAM. ST-LINK returned the records for host comparison. This is batch PIL with a simulated 5 ms time base. It tests compiled arithmetic on silicon. It does not measure real-time scheduling, host round trips, peripheral operation or a physical motor.

The 13,344-byte firmware replaced the prior blink in flash sector 0 only. The pre-test 512 KiB flash backup remains private as before_phase2.bin. Its prefix matched the prior blink image. Download verification passed. The board now repeats the test after reset, then waits with no LED or motor output. The disarmed I/O module is excluded. No restore was requested.

## Results

[Case results](summary.csv) · [Cycle distribution](timing.csv)

Two 48,224-byte readbacks matched exactly. All 3013 processor results matched native SIL for rpm, delayed voltage and PWM compare. Maximum error versus Stage 4 was 9.715 µV. DWT measured 86–341 cycles around the call, including call overhead. Median and maximum were 341 cycles, nominally 21.3125 µs at the 16 MHz HSI reset clock, about 0.43% of 5 ms. This is an observed maximum, not a worst-case execution guarantee. Interrupts were masked for replay.

## Build and verify

Run the [SIL steps](../06_sil/README.md) first. build_arm.ps1 uses STM32CubeCLT 1.17.0, the installed F4 V1.28.3 CMSIS headers and MATLAB extern headers. It builds pil.elf and pil.bin without programming a target. The linker reserves 32 KiB of flash, the actual tested binary fits within sector 0. Firmware SHA-256 was 5154CB4BA2AD5E1A16C5DB3029FC1BD954A9332A2E6C6529839F26BDDEDBDD01.

For the existing run, from the project root run `python 06_sil/check.py --pil` and `python 07_pil/evidence.py`. They need the private captured records and host.npy. The evidence script also checks the repeat capture. No flashing occurs. New deployment requires a separate hardware decision and checking the connected board, current flash and image size.

Results start at 0x20008000 with four little-endian uint32 words (completion 0x50494C31, record count, nominal clock, format version). Each record is float32 rpm, float32 volts, uint32 compare and uint32 elapsed cycles. A read under reset recovered SRAM after hot-plug failed. See [readback procedure](../troubleshooting/2026-12-28-pil-readback.md).
