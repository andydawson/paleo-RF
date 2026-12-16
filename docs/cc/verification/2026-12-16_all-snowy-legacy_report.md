# Verification all-snowy-legacy: PASS

- verdict: **PASS**
- commit: 0072f5b07f0192a62d0a32490d9ea06d53f6546f
- spec: `docs/cc/verification/2026-12-16_all-snowy-legacy.R`
- started 2026-12-16 07:19:17 UTC, finished 2026-12-16 07:41:55 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/0072f5b` at 0072f5b07f0192a62d0a32490d9ea06d53f6546f; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/all-snowy-legacy`; configuration `.rundirs/all-snowy-legacy/config_used.R` (from `configs/legacy_config.R`); 194 files copied in
- runner `tools/rscript.sh` with THREADS=8 CORES=8-15

## Scripts

- scripts/5_calibration_eval.R: exit status 0, 8.3 min, run record `20261216T071937.320Z_1286791.md`, 13 outputs
- scripts/6_prediction_model.R: exit status 0, 13.6 min, run record `20261216T072757.608Z_1306397.md`, 38 outputs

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
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/9c8dea1/.rundirs/gate-legacy-full .rundirs/all-snowy-legacy`: exit status 0

## Failures

- none
