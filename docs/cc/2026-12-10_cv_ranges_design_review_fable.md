What this is: Fable's independent review of Astra's error-correlation range design, 10 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Revise before building: right approach, but the fit as written can return wrong ranges; both fixes delete code.

**Deletions first**
1. **Fit under 2,000 km on the existing bins.** Bins beyond carry about 1% of the pairs/km² weight, yet hold contrasts no buffer reaches: direction 1 (less evergreen) in April is two groups (215 cells at 60°N or beyond, 329 south of 50°N), and the no-location semivariance is 0.109 beyond 2,000 km against 0.015 at most nearer. No plateau reads "beyond 2,000 km".
2. **No `optim()`, bounds, starting values, convergence rule or three statuses** (statuses need Chris's approval). Nugget and sill are linear: for each range from 200 to 2,000 km in 10 km steps fit them by weighted `lm`; keep the best. Bounded `optim` stops once the objective falls by under about 1e-8; where summer semivariances are 5e-5 to 3e-4 the whole objective is below that, so it would return its starting range, flagged converged.
3. Cut point sizes, the input checksum, the saved-candidate-list edit, the second design record.

**Question 1**
- Plane: three coefficients over 259–563 cells cannot absorb buffer-scale correlation. For direction 1's no-location errors in spring it removes a step of about 0.4 by tilting both groups: a few per cent of the curve at 250 km, a quarter at 1,000 km (estimate). Compare with the saved undetrended figure.
- The no-location twin matches the precedent's non-spatial residuals; the chosen model's errors were made with neighbours in training, so its range is a floor.
- Spherical, pairs/km² and 100 km bins: fine. Mean pair distance is needed: the first bin holds only east–west neighbours, about 75 km apart.
- Precedent, from memory: Roberts takes the in-sample residual range as a minimum; Telford–Birks detrend along the environmental gradient, not geography; Ploton compares several radii; Valavi's variograms are of predictors. None fits held-back errors: call the procedure ours.

**Question 3.** Cleared: a cell in two holdouts sits in separate series; smallest bin 166 pairs, smallest series 259 cells; no positive longitudes.

**Hand check.** Astra's values right. Undetrended, direction 2 (less open land), January, no-location: nugget 0, sill 0.0077, range 765 km give 0.0011, 0.0022, 0.0036, 0.0049 at 75, 150, 250, 350 km; saved 0.0010, 0.0023, 0.0037, 0.0052. Expect winter ranges near 750 km, three times 250.

**Lines (+/−), Astra vs Fable.** R/cross_validation.R 85/8 vs 33/4; tools/check_cv_far_cells.R 40/20 vs 21/13; tools/cross_validate_buffered.R 4/1 vs 2/1; tests 35/4 vs 15/0; spec 35/0 vs 30/0; records 99/1 vs 32/1. Code 56/18 against 129/29.

**Tests to add.** Plane in, zeros out; known parameters recovered; errors a hundred times smaller, same range; a straight-line semivariogram, no range.

**Question for Chris.** Which ranges set the distance: the no-location twin's, the chosen model's, or the longer? Meanwhile both are shown.

**Not worth doing.** gstat; other model families; a projection.

**Not checked.** No R; optimiser claim from optim's documented defaults; no web.
