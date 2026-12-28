# 28 December 2026 · ST-LINK core ID after processor replay

After a verified download the hot-plug read reported DEV_TARGET_CMD_ERR and failed to get the core ID. The test enters wait-for-interrupt after finishing. The exact cause of the debug connection failure was not isolated.

With the same USB-powered F446RE and programmer 2.18.0, connect under hardware reset, halt before application initialization, upload the retained SRAM region, then run. The tested CLI options were `-c port=SWD mode=UR reset=HWrst -halt -u 0x20008000 48224 records.bin -run`. This interrupts and restarts the program. It does not write flash. Capture before disconnecting power. Do not use it to read unrelated firmware.

Two 48,224-byte records files matched byte for byte. The completion marker, record count and clock passed checks and all 3013 outputs matched SIL. Keep the original capture and use a new filename on repeat.
