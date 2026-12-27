# hil-motor-control-predictive-maintenance
Model-based DC motor control using MATLAB/Simulink and STM32, with hardware validation and predictive maintenance.

### [Stage 3 · Closed-loop speed control](03_speed_control/README.md)

The [simulation report](03_speed_control/PI_TESTS.md) compares three PI settings, tests recovery from voltage saturation and shows how feedback rejects an opposing shaft load. The motor parameters are provisional.

### [Stage 4 · Digital PI and encoder feedback](04_digital_control/README.md)

The [validation report](04_digital_control/VALIDATION.md) compares speed estimation windows and tests counter rollover, command delay and disturbance recovery in simulation. The encoder resolution is assumed. Hardware validation remains open.
