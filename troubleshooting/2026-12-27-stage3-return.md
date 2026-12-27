# 27 December 2026 · Occupied Simscape return port

The first source replacement failed at Electrical Reference with “The second port already has a line connection”. Removing the supply branch left other branches connected. Moving connected blocks also left awkward bends.

In create_stage3.m, clear all top-level lines on the new model copy before moving blocks, then rebuild each net once. Preserve the original. The final build compiled and reproduced 3500 rpm, 0.310 A and 3.037393 A peak at 12 V. Check the [diagram](../03_speed_control/results/20261227_204340/diagram.png) after future wiring changes.
