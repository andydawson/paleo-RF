# Verification loc100-snowfree-full: PASS

- verdict: **PASS**
- commit: 85057e275fc48580208ea9dcca92272ba0083bbe
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-refit/docs/cc/verification/2026-12-03_loc100-snowfree-full.R`
- started 2026-12-03 21:58:20 UTC, finished 2026-12-04 00:57:29 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2` at 85057e275fc48580208ea9dcca92272ba0083bbe; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/loc100-snowfree-full`; configuration `.rundirs/loc100-snowfree-full/config_used.R` (from `config.R`); 192 files copied in
- runner `tools/rscript.sh` with THREADS=8 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/1_veg_lct_prep.R: exit status 0, 0.4 min, run record `20261203T215837.419Z_4016375.md`, 2 outputs
- scripts/2_calibration_lct_bluesky.R: exit status 0, 1.2 min, run record `20261203T215900.103Z_4017556.md`, 1 outputs
- scripts/3_plot_cal_lct_albedo.R: exit status 0, 0.8 min, run record `20261203T220011.798Z_4020182.md`, 0 outputs
- scripts/5_calibration_eval.R: exit status 0, 6.5 min, run record `20261203T220059.892Z_4021924.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 10.8 min, run record `20261203T220729.353Z_4036055.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 80.7 min, run record `20261203T221821.007Z_4059586.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 76.7 min, run record `20261203T233902.910Z_40311.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261204T005544.850Z_205288.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261204T005610.245Z_206255.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261204T005657.837Z_207933.md`, 1 outputs

## Anchors


## Checks

- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_forcing_breakdown.R`: exit status 0

## Failures

- none
