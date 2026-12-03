# Verification full-run-nadi1: PASS

- verdict: **PASS**
- commit: 50649fb6fff774b00d6552b72755f36830c4bb9f
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/questions/docs/cc/verification/2026-12-02_full-run-nadi1.R`
- started 2026-12-03 01:11:56 UTC, finished 2026-12-03 03:53:16 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb` at 50649fb6fff774b00d6552b72755f36830c4bb9f; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/full-run-nadi1`; configuration `.rundirs/full-run-nadi1/config_used.R` (from `config.R`); 193 files copied in
- runner `tools/rscript.sh` with THREADS=8 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/1_veg_lct_prep.R: exit status 0, 0.4 min, run record `20261203T011210.753Z_1240530.md`, 2 outputs
- scripts/2_calibration_lct_bluesky.R: exit status 0, 1.2 min, run record `20261203T011232.779Z_1241383.md`, 1 outputs
- scripts/3_plot_cal_lct_albedo.R: exit status 0, 0.8 min, run record `20261203T011343.297Z_1243960.md`, 0 outputs
- scripts/5_calibration_eval.R: exit status 0, 6.4 min, run record `20261203T011432.401Z_1245832.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 11.0 min, run record `20261203T012054.650Z_1259811.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 76.6 min, run record `20261203T013158.658Z_1283917.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 63.0 min, run record `20261203T024832.351Z_1451327.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261203T035132.792Z_1586156.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261203T035158.218Z_1587084.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261203T035244.561Z_1588918.md`, 1 outputs

## Anchors


## Checks

- `-e stopifnot(unname(tools::md5sum('.rundirs/full-run-nadi1/data/calibration_modern_lct_interp_bluesky.RDS')) == '67f258c3a2d97f729bb7139ae4940fc5')`: exit status 0
- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_forcing_breakdown.R`: exit status 0

## Failures

- none
