# Verification loc12-full: PASS

- verdict: **PASS**
- commit: 8c6a9934ec4b82f6a73ce30ae254b51304de9223
- spec: `docs/cc/verification/2026-12-14_loc12-full.R`
- started 2026-12-14 20:43:39 UTC, finished 2026-12-15 20:34:57 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/8c6a993` at 8c6a9934ec4b82f6a73ce30ae254b51304de9223; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/loc12-full`; configuration `.rundirs/loc12-full/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=8 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/1_veg_lct_prep.R: exit status 0, 0.4 min, run record `20261214T204356.142Z_884486.md`, 2 outputs
- scripts/2_calibration_lct_bluesky.R: exit status 0, 1.2 min, run record `20261214T204418.274Z_885597.md`, 1 outputs
- scripts/3_plot_cal_lct_albedo.R: exit status 0, 0.8 min, run record `20261214T204529.407Z_889491.md`, 0 outputs
- scripts/4_calibration_model.R: exit status 0, 1268.7 min, run record `20261214T204617.829Z_891715.md`, 193 outputs
- scripts/5_calibration_eval.R: exit status 0, 6.4 min, run record `20261215T175504.340Z_3682976.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 10.8 min, run record `20261215T180127.617Z_3697029.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 76.7 min, run record `20261215T181220.752Z_3721709.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 61.9 min, run record `20261215T192902.791Z_3893906.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261215T203056.844Z_4031334.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261215T203121.186Z_4032276.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261215T203208.330Z_4034054.md`, 1 outputs

## Anchors


## Checks

- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_forcing_breakdown.R`: exit status 0
- `tools/compare_cv_hindcasts.R .rundirs/loc12-full/comparison /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2 /home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb/.rundirs/full-run-dalton .rundirs/loc12-full --fill-missing`: exit status 0

## Failures

- none
