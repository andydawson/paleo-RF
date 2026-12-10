# Verification varying-candidate: FAIL

- verdict: **FAIL**
- commit: f533cad6c9fdfd7b6708acee943ab3a449de9a14
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/varcoef/docs/cc/verification/2026-12-04_varying-candidate.R`
- started 2026-12-10 06:51:40 UTC, finished 2026-12-10 09:58:21 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/f533cad` at f533cad6c9fdfd7b6708acee943ab3a449de9a14; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/varying-candidate`; configuration `.rundirs/varying-candidate/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_model_registry.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tests/test_cv_separation.R`: exit status 0
- `-e stopifnot(!dir.exists('.rundirs/cv2-holdouts'), file.copy('/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts', '.rundirs', recursive = TRUE, copy.date = TRUE))`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d1 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d2 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d3 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/cross_validate_albedo.R score .rundirs/cv2-holdouts --fill-missing`: exit status 0
- `-e run = '.rundirs/cv2-holdouts'; f = c(Sys.glob(file.path(run, 'output/cross_validation_v2/predictions_*.rds')), Sys.glob(file.path(run, 'output/cross_validation_v2/fit_summary_*.csv')), Sys.glob(file.path(run, 'output/cross_validation_v2/record_fit_*.txt'))); saveRDS(tools::md5sum(f), '.rundirs/varying-candidate/after_fit_md5.rds')`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d1 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d2 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/cross_validate_albedo.R fit .rundirs/cv2-holdouts d3 jan feb mar apr may jun jul aug sep oct nov dec --fill-missing`: exit status 0
- `tools/check_cv_far_cells.R .rundirs/cv2-holdouts .rundirs/varying-candidate/far`: exit status 0
- `tools/check_cv_separation.R recovery .rundirs/cv2-holdouts apr varying`: exit status 0
- `tools/check_cv_separation.R recovery .rundirs/cv2-holdouts may varying`: exit status 0
- `-e 
suppressMessages(source('tools/check_cv_separation.R')); suppressPackageStartupMessages(library(mgcv))
run = '.rundirs/cv2-holdouts'; source_run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; me = '.rundirs/varying-candidate'; far = '.rundirs/varying-candidate/far'; f = c(Sys.glob(file.path(run, 'output/cross_validation_v2/predictions_*.rds')), Sys.glob(file.path(run, 'output/cross_validation_v2/fit_summary_*.csv')), Sys.glob(file.path(run, 'output/cross_validation_v2/record_fit_*.txt')))
# Fit stage: each holdout's log names only the candidate, once per month; the repeat changed no file and fitted nothing.
for (k in 5:7) { fits = grep(': [0-9.]+ min; ', readLines(sprintf('%s/check_%02d.log', me, k)), value = TRUE)
  stopifnot(length(fits) == 12, all(grepl(' loc100_varying: ', fits))) }
for (k in 10:12) stopifnot(sum(grepl('every model already fitted', readLines(sprintf('%s/check_%02d.log', me, k)))) == 12)
stopifnot(identical(tools::md5sum(f), readRDS(file.path(me, 'after_fit_md5.rds'))),
          unname(tools::md5sum(cv_file(run, 'holdouts.rds'))) == unname(tools::md5sum(cv_file(source_run, 'holdouts.rds'))))
# Every saved prediction row kept as it was; the candidate added for every frozen row.
h = readRDS(cv_file(run, 'holdouts.rds'))
for (k in paste(h$feasibility$holdout, h$feasibility$month, sep = '_')) {
  old = readRDS(cv_file(source_run, sprintf('predictions_%s.rds', k))); new = readRDS(cv_file(run, sprintf('predictions_%s.rds', k)))
  stopifnot(isTRUE(all.equal(new[seq_len(nrow(old)), ], old, tolerance = 0, check.attributes = FALSE)),
            nrow(new) == nrow(old) * 16 / 15, setequal(new$model, CV_MODELS))
}
# Sixteen models scored; the fifteen saved scores to the last digit.
old = read.csv(cv_file(source_run, 'scores.csv')); new = read.csv(cv_file(run, 'scores.csv')); n15 = new[match(old$model, new$model), ]
stopifnot(identical(new$model, CV_MODELS), identical(new$coefficients, unname(CV_COEFFICIENTS)),
          identical(n15$score, old$score), identical(n15$rmse, old$rmse), identical(n15$eligible, old$eligible),
          identical(n15$selection_rmse_se, old$selection_rmse_se), identical(n15$represented, old$represented))
print(new, digits = 4)
# Far-cell check: the candidate has its coefficient count, not NA, in all six cutoff-sides.
d = read.csv(file.path(far, 'distance_scores.csv'))
stopifnot(!anyNA(d$coefficients), sum(d$coefficients[d$model == 'loc100_varying'] == 157L) == 6)
# Varying recovery: 20 named-seed datasets per month, each fitted by the trio.
summaries = NULL
for (month in c('apr', 'may')) {
  r = readRDS(separation_file(run, sprintf('recovery_%s_varying.rds', month))); x = r$replicates
  stopifnot(identical(r$models, c('loc100_varying', 'loc100_linear', 'mod8')), nrow(r$attempts[r$attempts$attempt == 1, ]) == 60,
            all(x$seed == vapply(x$replicate, function(i) derive_seed(CV_SEED, 'cross_validation', 'recovery', month, 'varying', i), 0L)))
  for (model in r$models) for (exchange in c('fixed', 'historical')) for (subset in c('all', 'inside', 'outside')) {
    rows = x[x$model == model & x$exchange == exchange & x$subset == subset, ]
    summaries = rbind(summaries, data.frame(month = month, model = model, exchange = exchange, subset = subset, cells = rows$cells[1],
      exact = rows$exact[1], recovery_statistics(rows$contrast, rows$converged, rows$exact[1], rows$reference[1], FALSE, rows$cells[1])))
  }
}
write.csv(summaries, file.path(me, 'varying_recovery_summaries.csv'), row.names = FALSE)
print(summaries[summaries$subset == 'all', ], digits = 3)
# One saved model refitted against its saved predictions (protocol 2's winner, d1, April).
cal = readRDS(path_file(pipeline_paths(NULL, redirected_paths(run)), 'calibration_table'))
cells = h$validation[h$validation$holdout == 'd1' & h$validation$month == 'apr', ]
refit = fit_and_predict('loc100_linear', 'apr', cal[complete_rows(cal, 'apr') & !membership_for(h, cal, 'd1'), ], cal[cells$calibration_row, ])
saved = readRDS(cv_file(run, 'predictions_d1_apr.rds')); saved = saved[saved$model == 'loc100_linear', ]
cat('refit: largest difference from the saved predictions', max(abs(refit$predicted - saved$predicted)), '\n')
stopifnot(identical(saved$calibration_row, cells$calibration_row), max(abs(refit$predicted - saved$predicted)) < 1e-6)
cat('varying-candidate: every check passed\n')
`: exit status 1

## Failures

- check failed: -e 
suppressMessages(source('tools/check_cv_separation.R')); suppressPackageStartupMessages(library(mgcv))
run = '.rundirs/cv2-holdouts'; source_run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; me = '.rundirs/varying-candidate'; far = '.rundirs/varying-candidate/far'; f = c(Sys.glob(file.path(run, 'output/cross_validation_v2/predictions_*.rds')), Sys.glob(file.path(run, 'output/cross_validation_v2/fit_summary_*.csv')), Sys.glob(file.path(run, 'output/cross_validation_v2/record_fit_*.txt')))
# Fit stage: each holdout's log names only the candidate, once per month; the repeat changed no file and fitted nothing.
for (k in 5:7) { fits = grep(': [0-9.]+ min; ', readLines(sprintf('%s/check_%02d.log', me, k)), value = TRUE)
  stopifnot(length(fits) == 12, all(grepl(' loc100_varying: ', fits))) }
for (k in 10:12) stopifnot(sum(grepl('every model already fitted', readLines(sprintf('%s/check_%02d.log', me, k)))) == 12)
stopifnot(identical(tools::md5sum(f), readRDS(file.path(me, 'after_fit_md5.rds'))),
          unname(tools::md5sum(cv_file(run, 'holdouts.rds'))) == unname(tools::md5sum(cv_file(source_run, 'holdouts.rds'))))
# Every saved prediction row kept as it was; the candidate added for every frozen row.
h = readRDS(cv_file(run, 'holdouts.rds'))
for (k in paste(h$feasibility$holdout, h$feasibility$month, sep = '_')) {
  old = readRDS(cv_file(source_run, sprintf('predictions_%s.rds', k))); new = readRDS(cv_file(run, sprintf('predictions_%s.rds', k)))
  stopifnot(isTRUE(all.equal(new[seq_len(nrow(old)), ], old, tolerance = 0, check.attributes = FALSE)),
            nrow(new) == nrow(old) * 16 / 15, setequal(new$model, CV_MODELS))
}
# Sixteen models scored; the fifteen saved scores to the last digit.
old = read.csv(cv_file(source_run, 'scores.csv')); new = read.csv(cv_file(run, 'scores.csv')); n15 = new[match(old$model, new$model), ]
stopifnot(identical(new$model, CV_MODELS), identical(new$coefficients, unname(CV_COEFFICIENTS)),
          identical(n15$score, old$score), identical(n15$rmse, old$rmse), identical(n15$eligible, old$eligible),
          identical(n15$selection_rmse_se, old$selection_rmse_se), identical(n15$represented, old$represented))
print(new, digits = 4)
# Far-cell check: the candidate has its coefficient count, not NA, in all six cutoff-sides.
d = read.csv(file.path(far, 'distance_scores.csv'))
stopifnot(!anyNA(d$coefficients), sum(d$coefficients[d$model == 'loc100_varying'] == 157L) == 6)
# Varying recovery: 20 named-seed datasets per month, each fitted by the trio.
summaries = NULL
for (month in c('apr', 'may')) {
  r = readRDS(separation_file(run, sprintf('recovery_%s_varying.rds', month))); x = r$replicates
  stopifnot(identical(r$models, c('loc100_varying', 'loc100_linear', 'mod8')), nrow(r$attempts[r$attempts$attempt == 1, ]) == 60,
            all(x$seed == vapply(x$replicate, function(i) derive_seed(CV_SEED, 'cross_validation', 'recovery', month, 'varying', i), 0L)))
  for (model in r$models) for (exchange in c('fixed', 'historical')) for (subset in c('all', 'inside', 'outside')) {
    rows = x[x$model == model & x$exchange == exchange & x$subset == subset, ]
    summaries = rbind(summaries, data.frame(month = month, model = model, exchange = exchange, subset = subset, cells = rows$cells[1],
      exact = rows$exact[1], recovery_statistics(rows$contrast, rows$converged, rows$exact[1], rows$reference[1], FALSE, rows$cells[1])))
  }
}
write.csv(summaries, file.path(me, 'varying_recovery_summaries.csv'), row.names = FALSE)
print(summaries[summaries$subset == 'all', ], digits = 3)
# One saved model refitted against its saved predictions (protocol 2's winner, d1, April).
cal = readRDS(path_file(pipeline_paths(NULL, redirected_paths(run)), 'calibration_table'))
cells = h$validation[h$validation$holdout == 'd1' & h$validation$month == 'apr', ]
refit = fit_and_predict('loc100_linear', 'apr', cal[complete_rows(cal, 'apr') & !membership_for(h, cal, 'd1'), ], cal[cells$calibration_row, ])
saved = readRDS(cv_file(run, 'predictions_d1_apr.rds')); saved = saved[saved$model == 'loc100_linear', ]
cat('refit: largest difference from the saved predictions', max(abs(refit$predicted - saved$predicted)), '\n')
stopifnot(identical(saved$calibration_row, cells$calibration_row), max(abs(refit$predicted - saved$predicted)) < 1e-6)
cat('varying-candidate: every check passed\n')
 (log: /home/expert/Documents/contracting/Andria/paleo-RF-verify/f533cad/.rundirs/varying-candidate/checks.log)
