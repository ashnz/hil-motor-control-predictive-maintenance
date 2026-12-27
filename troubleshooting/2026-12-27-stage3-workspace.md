# 27 December 2026 · Static MATLAB workspace

All nine simulations completed, then the analytical check failed when xd3420_parameters tried to add Va to the static workspace of a function containing a nested reporting function.

Run the parameter script in a separate local function fixedPrediction and return only the predicted loaded speed. Reanalysis of 20261227_205241 passed the analytical and refined-solver checks. The batch 20261227_205356 reproduced the results. Preserve raw outputs before analysis and isolate parameter scripts from nested functions.
