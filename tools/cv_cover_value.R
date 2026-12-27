# How much land cover adds when a finished cross-validation predicts held-out cells (issue #36). Every CV
# candidate contains cover, so the finished CVs cannot show it. loc12_nocover and loc100_nocover
# (R/model_registry.R) are fitted on exactly the training rows, and scored on exactly the validation rows,
# target weights and resample seed, of a finished nearby (tools/cross_validate_albedo.R) or buffered
# (tools/cross_validate_buffered.R) CV, beside that CV's own loc12_linear and loc100_linear. Reported
# only: a model without cover predicts no vegetation change, so it is never a candidate.
#   Rscript tools/cv_cover_value.R fit <cv-dir> <holdout-or-split> <month> [<month> ...]
#   Rscript tools/cv_cover_value.R score <cv-dir>
# <cv-dir> is the folder the finished CV was given (the nearby run folder, or the buffered <out-dir>).
# Everything is written to <cv-dir>/output/cross_validation_v2/cover_value/; the finished outputs are only read.

source('tools/cross_validate_buffered.R')   # brings tools/cross_validate_albedo.R

NOCOVER_MODELS  = c('loc12_nocover', 'loc100_nocover')
COVER_BASELINES = c('loc12_linear', 'loc100_linear')

cover_file = function(cv_dir, name) {
  dir = cv_file(cv_dir, 'cover_value')
  dir.create(dir, showWarnings = FALSE)
  file.path(dir, name)
}

# The finished CV's holdouts, its inputs checked unchanged (check_inputs); a buffered CV's carry its splits.
# Input paths are resolved without creating product directories in the finished run (buffered_paths).
cover_holdouts = function(cv_dir) {
  h = readRDS(cv_file(cv_dir, 'holdouts.rds'))
  h$buffered = !is.null(h$splits)
  h$paths = buffered_paths(if (h$buffered) h$run_dir else cv_dir)
  check_inputs(h, h$paths)
  h$needed = h$feasibility[h$feasibility$feasible, ]
  h$needed$split = h$needed[[if (h$buffered) 'split' else 'holdout']]
  h
}

# One split-month's training rows and validation cells, as the finished CV's fit stage took them.
split_rows = function(h, cal, split, month) {
  cells = h$validation[h$validation$holdout == split & h$validation$month == month, ]
  train = if (h$buffered) !h$splits[[split]][[month]]$excluded else complete_rows(cal, month) & !membership_for(h, cal, split)
  list(train = cal[train, ], valid = cal[cells$calibration_row, ], cells = cells)
}

stage_cover_fit = function(cv_dir, split, months) {
  h = cover_holdouts(cv_dir)
  cal = readRDS(path_file(h$paths, 'calibration_table'))
  for (m in months) {
    if (!any(h$needed$split == split & h$needed$month == m)) { cat(split, m, ': not a feasible split-month of this CV; not fitted\n'); next }
    r = split_rows(h, cal, split, m)
    cv_fit_split(split, m, NOCOVER_MODELS, r$train, r$valid, r$cells, cover_file(cv_dir, sprintf('predictions_%s_%s.rds', split, m)),
                 cover_file(cv_dir, sprintf('fit_summary_%s_%s.csv', split, m)), holdouts_md5(cv_dir))
  }
}

# Each model's score as the finished CV computes it (same rows, groups, target weights and seed), and the
# paired difference of every model from each baseline with its block-resampled standard error (cv_choose
# with the baseline as the only eligible model). A failed or unconverged fit leaves that model's score missing.
stage_cover_score = function(cv_dir) {
  h = cover_holdouts(cv_dir)
  name = sprintf('predictions_%s_%s.rds', h$needed$split, h$needed$month)
  new = cover_file(cv_dir, name)
  if (!all(file.exists(new))) stop('missing no-cover fits (run the fit command first): ', paste(basename(new[!file.exists(new)]), collapse = ', '))
  finished = read_predictions(cv_dir, cv_file(cv_dir, name))
  predictions = rbind(finished[finished$model %in% COVER_BASELINES, ], read_predictions(cv_dir, new))
  models = c(COVER_BASELINES, NOCOVER_MODELS)
  frozen = h$validation[h$validation$feasible, ]
  cv_check_frozen(predictions, frozen, models)
  valid_prediction = predictions$converged & is.finite(predictions$predicted)
  errors = wide_by_model(predictions, c('holdout', 'month', 'calibration_row', 'x', 'y', 'group'),
                         ifelse(valid_prediction, (predictions$predicted - predictions$observed)^2, NA), models)
  errors$block = cv_block(errors$x, errors$y)
  selected = if (h$buffered) frozen$selected else cv_scoring_rows(frozen, h$target)
  scored = cv_score(errors[selected[match(cv_row_key(errors), cv_row_key(frozen))], ], h$target, models,
                    if (h$buffered) h$seeds[['resample']] else SEEDS$resample)
  out = data.frame(model = models, score = scored$score, rmse = sqrt(scored$score), represented = scored$represented,
                   converged = vapply(models, function(m) all(valid_prediction[predictions$model == m]), TRUE), row.names = NULL)
  for (b in COVER_BASELINES) {
    paired = cv_choose(scored, rep(NA_integer_, length(models)), eligible = models == b)
    out[[paste0('difference_vs_', b)]] = paired$difference
    out[[paste0('se_difference_vs_', b)]] = paired$se_difference
  }
  utils::write.csv(out, cover_file(cv_dir, 'cover_value_scores.csv'), row.names = FALSE)
  print(out, row.names = FALSE, digits = 4)
  invisible(out)
}

if (sys.nframe() == 0L) {
  args = commandArgs(trailingOnly = TRUE)
  usage = 'usage: Rscript tools/cv_cover_value.R fit <cv-dir> <holdout-or-split> <month> [...] | score <cv-dir>'
  if (!length(args) || !isTRUE(switch(args[1], fit = length(args) >= 4, score = length(args) == 2, FALSE))) stop(usage, call. = FALSE)
  if (args[1] == 'fit') {
    suppressPackageStartupMessages(library(mgcv))
    stage_cover_fit(args[2], args[3], check_months(args[-(1:3)]))
  } else stage_cover_score(args[2])
}
