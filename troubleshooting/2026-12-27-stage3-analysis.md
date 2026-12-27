# 27 December 2026 · Missing analysis function

The first run saved pi.mat before analyse_stage3.m was available. MATLAB reported an unrecognized function. Finished the function and recovered the original result with analyse_stage3('results/20261227_204124') from 03_speed_control. Full reruns reproduced the 0.137637 s rise and 2.2011% overshoot. Keep both functions together before starting a batch and save raw signals before postprocessing.
