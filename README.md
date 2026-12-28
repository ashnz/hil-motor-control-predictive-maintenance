# hil-motor-control-predictive-maintenance
Model-based DC motor control using MATLAB/Simulink and STM32, with hardware validation and predictive maintenance.

### [Stage 3 · Closed-loop speed control](03_speed_control/README.md)

The [simulation report](03_speed_control/PI_TESTS.md) compares three PI settings, tests recovery from voltage saturation and shows how feedback rejects an opposing shaft load. The motor parameters are provisional.

### [Stage 4 · Digital PI and encoder feedback](04_digital_control/README.md)

The [validation report](04_digital_control/VALIDATION.md) compares speed estimation windows and tests counter rollover, command delay and disturbance recovery in simulation. The encoder resolution is assumed. Hardware validation remains open.

### Phase 2 · Embedded controller verification

[Stage 5 controller interface](05_stm32_integration/README.md) → [Stage 6 native C simulation](06_sil/README.md) → [Stage 7 STM32 replay](07_pil/README.md)

The F446RE reproduced all 3013 host controller outputs. The test used recorded encoder counts and no motor actuation.
