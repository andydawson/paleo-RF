What this is: Fable's independent code review of the CV range analysis (a762e8c..896f826), 10 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Merge after one deletion and two small additions; arithmetic and design right; the "provisional" curves are data, not fit.

**Hand check** (no-location twin, direction 3, detrended; 20 bins under 2,000 km; weights pairs/mean-km²). July, 160 km: unconstrained nugget −0.00022, so the boundary refit applies: sill = Σwsγ/Σws² = 2.0787e-4/0.14974 = 0.0013882 (saved). Loss 1.311e-8, against 1.334e-8 (150 km), 1.315e-8 (170), 1.88e-8 (350), 2.30e-8 (flat). August, 210 km (nugget 0.000291, sill 0.001230): both normal equations hold. Detrending lowers every series' variance; first-bin semivariance moves at most 4%. Raw rows (42 compared) and distance_scores.csv match 4 December.

**Deletion.** `R/cross_validation.R:223-224`: the "Too few distinct fit lags" return is unreachable here (20 bins always filled) and untested; the tie and levelling-off rules already return NA. −2 lines.

**Fixes: tests and spec.**
1. Should-fix, `tests/test_cross_validation.R:286-294`: nothing reaches the zero-nugget refit (`R/cross_validation.R:232`), which sets 31 of the 72 saved fits. Add the recovery case lowered by 0.012: by hand, nugget 0, range 220 km, sill 0.03851. +2 lines.
2. Should-fix, spec `docs/cc/verification/2026-12-10_cv-ranges.R:10-17`: the 4 December pair-count and variance identities were dropped although cv_semivariogram() changed. Add: raw rows equal the 4 December semivariogram.csv on its columns. +3 lines.
3. Nit, `tools/check_cv_far_cells.R:123`: `pairs` counts pairs beyond 2,000 km that the fit ignores (up to 51%). ±0.

**Sol's note: the data.** The raw curves, unchanged from 4 December, peak at 350 km, fall to a quarter by 1,250 km, then exceed the variance beyond 2,000 km; no monotone model fits. Four lags carry 80% of the weight, so the plateau is a compromise and 160–230 km understates a rise ending near 350 km; the chosen model's same months (210, 230 km) match but are unlisted. Its direction 2 February (1,330 km) is a peak at 1.7 times the variance. Sampled at 950, 1,450 and 1,950 km, 34 of 70 fitted curves lie over a quarter below their plateau, 16 over a quarter above.

**NA and Chris's question.** NA arose twice (no-location, still rising at 2,000 km; fewer than two bins beyond the best range): long, not missing. The code computes no summary, so: count them as long, or drop them? No-location median 655 km against 590 km; chosen model 565 km. Kept as numbers, the flagged ranges move no median or upper quartile.

**Not worth doing.** A rule blanking non-level curves; per-panel y-scales; calendar month order.

**Not checked.** R not run (tests traced by reading); diff rebuilt against 4 December copies; loss at six of 200 ranges; cell locations.
