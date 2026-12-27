# 27 December 2026 · Gain overrides

The first batch stopped before simulation. SimulationInput.setBlockParameter interpreted I as a new block path because the call supplied several parameter pairs after one path.

In run_pi_tests.m use a separate call with the full Speed PI block path for each override. Retain the returned SimulationInput each time. The initial and balanced tests then ran with distinct peak currents of 1.5925 and 2.8985 A. Keep temporary experiment settings separate from the saved model.
