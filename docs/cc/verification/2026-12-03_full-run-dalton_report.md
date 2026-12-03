# Verification full-run-dalton: PASS

- verdict: **PASS**
- commit: 50649fb6fff774b00d6552b72755f36830c4bb9f
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/questions/docs/cc/verification/2026-12-02_full-run-dalton.R`
- started 2026-12-02 22:19:09 UTC, finished 2026-12-03 01:11:56 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb` at 50649fb6fff774b00d6552b72755f36830c4bb9f; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/full-run-dalton`; configuration `.rundirs/full-run-dalton/config_used.R` (from `config.R`); 193 files copied in
- runner `tools/rscript.sh` with THREADS=8 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/1_veg_lct_prep.R: exit status 0, 0.4 min, run record `20261202T221928.800Z_843104.md`, 2 outputs
- scripts/2_calibration_lct_bluesky.R: exit status 0, 1.2 min, run record `20261202T221951.510Z_846056.md`, 1 outputs
- scripts/3_plot_cal_lct_albedo.R: exit status 0, 0.8 min, run record `20261202T222103.465Z_854403.md`, 0 outputs
- scripts/5_calibration_eval.R: exit status 0, 6.4 min, run record `20261202T222153.241Z_859561.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 10.7 min, run record `20261202T222819.972Z_878375.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 76.8 min, run record `20261202T223908.424Z_903072.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 74.2 min, run record `20261202T235555.441Z_1074706.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261203T011009.022Z_1235903.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261203T011035.269Z_1236863.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261203T011123.210Z_1238650.md`, 1 outputs

## Anchors


## Checks

- `-e stopifnot(unname(tools::md5sum('.rundirs/full-run-dalton/data/calibration_modern_lct_interp_bluesky.RDS')) == '67f258c3a2d97f729bb7139ae4940fc5')`: exit status 0
- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_forcing_breakdown.R`: exit status 0

## Failures

- none
