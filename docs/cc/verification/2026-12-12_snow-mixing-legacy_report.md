# Verification snow-mixing-legacy: PASS

- verdict: **PASS**
- commit: c0c8f1368f01f12487e288ada2b84a57dd3c63c3
- spec: `docs/cc/verification/2026-12-12_snow-mixing-legacy.R`
- started 2026-12-12 18:35:57 UTC, finished 2026-12-12 18:57:12 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/c0c8f13` at c0c8f1368f01f12487e288ada2b84a57dd3c63c3; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/snow-mixing-legacy`; configuration `.rundirs/snow-mixing-legacy/config_used.R` (from `configs/legacy_config.R`); 194 files copied in
- runner `tools/rscript.sh` with THREADS=8 CORES=8-15

## Scripts

- scripts/5_calibration_eval.R: exit status 0, 7.8 min, run record `20261212T183612.719Z_2471678.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 12.8 min, run record `20261212T184400.789Z_2488590.md`, 38 outputs

## Anchors

- tests/anchors/interp-seed1-2026-10-14: every file MATCH
```
calibration_model_stats.csv                      MATCH
paleo_interp_predict_gam_summary_bluesky.RDS     MATCH
paleo_interp_predict_gam_samps_apr_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_aug_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_dec_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_feb_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_jan_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_jul_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_jun_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_mar_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_may_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_nov_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_oct_bluesky.RDS   MATCH
paleo_interp_predict_gam_samps_sep_bluesky.RDS   MATCH
paleo_interp_predict_gam_summary_apr_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_aug_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_dec_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_feb_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_jan_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_jul_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_jun_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_mar_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_may_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_nov_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_oct_bluesky.RDS MATCH
paleo_interp_predict_gam_summary_sep_bluesky.RDS MATCH
```

## Checks

- `-e 
source('R/paths.R')
dirs = commandArgs(TRUE)
paths = list(tag = ALBEDO_TAG)
files = c(vapply(MONTHS, function(m) path_file(paths, 'prediction_point_month', m), ''),
          path_file(paths, 'prediction_point'))
expected = unname(tools::md5sum(file.path(dirs[1], files)))
stopifnot(!anyNA(expected), identical(unname(tools::md5sum(file.path(dirs[2], files))), expected))
cat(length(files), 'point prediction files are byte-identical to the seed-1 gate\n')
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/9c8dea1/.rundirs/gate-legacy-full .rundirs/snow-mixing-legacy`: exit status 0

## Failures

- none
