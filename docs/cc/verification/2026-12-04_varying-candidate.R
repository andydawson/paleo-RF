# The varying-coefficient candidate loc100_varying (approved by Chris, 4 December 2026; design in
# docs/cc/2026-12-04_varying_coefficient_candidate_reconciliation_codex_gpt6astra.md). On a copy of
# protocol 2's run: the fit stage fits only the candidate (3 holdouts x 12 months = 36 fits) and a
# repeat fits nothing; the score stage scores sixteen models with the fifteen saved scores unchanged to
# the last digit; the far-cell check gives the candidate its coefficient count; the planted 'varying'
# truth is fitted by loc100_varying, loc100_linear and model 8 (20 datasets x 2 months = 120 fits) and
# summarised with recovery_statistics(); one saved model is refitted against its saved predictions.
# The copy keeps the relative path .rundirs/cv2-holdouts, which frozen.rds of the separation stores.
source_run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'
run = '.rundirs/cv2-holdouts'; me = '.rundirs/varying-candidate'; far = file.path(me, 'far')
months = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec')
fit = lapply(c('d1', 'd2', 'd3'), function(h) c('tools/cross_validate_albedo.R', 'fit', run, h, months, '--fill-missing'))
saved_files = "f = c(Sys.glob(file.path(run, 'output/cross_validation_v2/predictions_*.rds')), Sys.glob(file.path(run, 'output/cross_validation_v2/fit_summary_*.csv')), Sys.glob(file.path(run, 'output/cross_validation_v2/record_fit_*.txt')))"

copy = sprintf("stopifnot(!dir.exists('%s'), file.copy('%s', '.rundirs', recursive = TRUE, copy.date = TRUE))", run, source_run)
snapshot = sprintf("run = '%s'; %s; saveRDS(tools::md5sum(f), '%s/after_fit_md5.rds')", run, saved_files, me)

checks = sprintf("
suppressMessages(source('tools/check_cv_separation.R')); suppressPackageStartupMessages(library(mgcv))
run = '%s'; source_run = '%s'; me = '%s'; far = '%s'; %s
p2 = function(dir, name) cv_file(dir, name)
# Fit stage: each holdout's log names only the candidate, once per month; the repeat changed no file and fitted nothing.
for (k in 5:7) { fits = grep(': [0-9.]+ min; ', readLines(sprintf('%%s/check_%%02d.log', me, k)), value = TRUE)
  stopifnot(length(fits) == 12, all(grepl(' loc100_varying: ', fits))) }
for (k in 10:12) stopifnot(sum(grepl('every model already fitted', readLines(sprintf('%%s/check_%%02d.log', me, k)))) == 12)
stopifnot(identical(tools::md5sum(f), readRDS(file.path(me, 'after_fit_md5.rds'))),
          unname(tools::md5sum(p2(run, 'holdouts.rds'))) == unname(tools::md5sum(p2(source_run, 'holdouts.rds'))))
# Every saved prediction row kept as it was; the candidate added for every frozen row.
h = readRDS(p2(run, 'holdouts.rds'))
for (k in paste(h$feasibility$holdout, h$feasibility$month, sep = '_')) {
  old = readRDS(p2(source_run, sprintf('predictions_%%s.rds', k))); new = readRDS(p2(run, sprintf('predictions_%%s.rds', k)))
  stopifnot(isTRUE(all.equal(new[seq_len(nrow(old)), ], old, tolerance = 0, check.attributes = FALSE)),
            nrow(new) == nrow(old) * 16 / 15, setequal(new$model, CV_MODELS))
}
# Sixteen models scored; the fifteen saved scores to the last digit.
old = read.csv(p2(source_run, 'scores.csv')); new = read.csv(p2(run, 'scores.csv')); n15 = new[match(old$model, new$model), ]
stopifnot(identical(new$model, CV_MODELS), is.finite(new$score[new$model == 'loc100_varying']),
          identical(n15$score, old$score), identical(n15$rmse, old$rmse), identical(n15$eligible, old$eligible),
          identical(n15$selection_rmse_se, old$selection_rmse_se), identical(n15$represented, old$represented))
print(new, digits = 4)
# Far-cell check: the candidate has its coefficient count, not NA.
d = read.csv(file.path(far, 'distance_scores.csv'))
stopifnot(!anyNA(d$coefficients), all(d$coefficients[d$model == 'loc100_varying'] == 157L))
# Varying recovery: 20 named-seed datasets per month, each fitted by the trio; existing seeds unchanged.
stopifnot(identical(tools::md5sum(separation_file(run, 'seeds.csv'))[[1]], tools::md5sum(separation_file(source_run, 'seeds.csv'))[[1]]))
summaries = NULL
for (month in c('apr', 'may')) {
  r = readRDS(separation_file(run, sprintf('recovery_%%s_varying.rds', month))); x = r$replicates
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
saved = readRDS(p2(run, 'predictions_d1_apr.rds')); saved = saved[saved$model == 'loc100_linear', ]
cat('refit: largest difference from the saved predictions', max(abs(refit$predicted - saved$predicted)), '\\n')
stopifnot(identical(saved$calibration_row, cells$calibration_row), max(abs(refit$predicted - saved$predicted)) < 1e-6)
cat('varying-candidate: every check passed\\n')
", run, source_run, me, far, saved_files)

list(
  name    = 'varying-candidate',
  commit  = '0f8b29b779500254abc37af26196a0e24c1268ee',
  config  = 'config.R',
  scripts = character(),
  checks  = c(list('tests/test_model_registry.R', 'tests/test_cross_validation_stages.R', 'tests/test_cv_separation.R',
                   c('-e', copy)),                                                     # check 4
              fit,                                                                     # checks 5-7: 36 fits
              list(c('tools/cross_validate_albedo.R', 'score', run, '--fill-missing'), # check 8
                   c('-e', snapshot)),                                                 # check 9
              fit,                                                                     # checks 10-12: the repeat
              list(c('tools/check_cv_far_cells.R', run, far),                          # check 13
                   c('tools/check_cv_separation.R', 'recovery', run, 'apr', 'varying'),
                   c('tools/check_cv_separation.R', 'recovery', run, 'may', 'varying'),
                   c('-e', checks))),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
