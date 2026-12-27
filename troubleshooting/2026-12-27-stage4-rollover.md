# 27 December 2026 · Wrap on overflow in the simulated timer

Simulink warned at Timer16 and Signed delta during high-speed tests. A 16-bit counter returns to zero after 65535. Direct subtraction across the boundary would produce a false speed spike. For example, a change from 65530 to 10 means 16 forward counts in this test.

In XD3420_Validated, leave integer saturation off for these two conversions. Read both unsigned timer samples into double, subtract the older value and wrap the result to signed 16-bit before converting to rpm. This requires fewer than 32768 counts of travel per measurement window in either direction. Missed samples or faster motion can invalidate the assumption.

Verification — [Part 2 results](../04_digital_control/results/20261227_211229/validation.csv) show three rollovers in each 3000 rpm case. The full-precision position count independently predicted every speed sample within 1e−8 rpm. Keep the diagnostics enabled and investigate overflow elsewhere separately.
