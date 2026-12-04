# Verification loc100-snowy-full: PASS

- verdict: **PASS**
- commit: 85057e275fc48580208ea9dcca92272ba0083bbe
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-refit/docs/cc/verification/2026-12-03_loc100-snowy-full.R`
- started 2026-12-03 21:58:50 UTC, finished 2026-12-04 00:17:40 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2` at 85057e275fc48580208ea9dcca92272ba0083bbe; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/loc100-snowy-full`; configuration `.rundirs/loc100-snowy-full/config_used.R` (from `config.R`); 160 files copied in
- runner `tools/rscript.sh` with THREADS=8 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/1_veg_lct_prep.R: exit status 0, 0.4 min, run record `20261203T215904.891Z_4017813.md`, 2 outputs
- scripts/2_calibration_lct_bluesky.R: exit status 0, 1.2 min, run record `20261203T215927.013Z_4018551.md`, 1 outputs
- scripts/3_plot_cal_lct_albedo.R: exit status 0, 0.7 min, run record `20261203T220038.346Z_4021165.md`, 0 outputs
- scripts/5_calibration_eval.R: exit status 0, 4.9 min, run record `20261203T220122.933Z_4022858.md`, 11 outputs
- scripts/6_prediction_model.R: exit status 0, 8.6 min, run record `20261203T220618.017Z_4033415.md`, 32 outputs
- scripts/7_plot_preds.R: exit status 0, 64.7 min, run record `20261203T221458.239Z_4052261.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 56.4 min, run record `20261203T231938.577Z_4192019.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261204T001604.396Z_120016.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.7 min, run record `20261204T001628.188Z_120853.md`, 3 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261204T001710.132Z_122411.md`, 1 outputs

## Anchors


## Checks

- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_forcing_breakdown.R`: exit status 0

## Failures

- none
