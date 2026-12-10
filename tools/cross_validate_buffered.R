# Buffered cross-validation for the protocol 2 cover tails (design agreed 10 December 2026).
# Preparing first lets Chris inspect the remaining training data before approving any fits.
#   Rscript tools/cross_validate_buffered.R prepare <run-dir> <out-dir> <buffer-km>
#   Rscript tools/cross_validate_buffered.R fit <out-dir> <split> <month> [<month> ...]
#   Rscript tools/cross_validate_buffered.R score <out-dir>
# Run up to six fit commands on different split-months. Results go to
# <out-dir>/output/cross_validation_v2/ for comparison with the finished nearby run.

source('tools/cross_validate_albedo.R')

buffered_groups = function(cal, tail, seed) {
  rows = which(tail)
  rows = rows[order(cal$x[rows], cal$y[rows])]
  lon = cal$x[rows] * pi / 180
  lat = cal$y[rows] * pi / 180
  xyz = 6371 * cbind(cos(lat) * cos(lon), cos(lat) * sin(lon), sin(lat))
  cluster = withr_seed(seed, stats::kmeans(xyz, 4, nstart = 25))$cluster
  lapply(seq_len(4), function(k) seq_len(nrow(cal)) %in% rows[cluster == k])
}

# The ring is around every group member, even one without albedo in the fitted month.
buffered_excluded = function(cal, tail, group, buffer_km) {
  tail | nearest_km(cal$x, cal$y, cal$x[group], cal$y[group]) < buffer_km
}

# Resolve input paths without creating product directories in the finished run.
buffered_paths = function(run_dir) c(redirected_paths(run_dir), list(tag = ALBEDO_TAG))

stage_buffered_prepare = function(run_dir, out_dir, buffer_km) {
  run_dir = normalizePath(run_dir, mustWork = TRUE)
  if (identical(run_dir, normalizePath(out_dir, mustWork = FALSE))) stop('use a separate output directory')
  if (!is.finite(buffer_km) || buffer_km < 0) stop('buffer-km must be finite and nonnegative')
  paths = buffered_paths(run_dir)
  nearby = readRDS(cv_file(run_dir, 'holdouts.rds'))
  check_inputs(nearby, paths)
  if (!all(nearby$feasibility$cut == 0.8)) stop('buffered CV requires the frozen 80% tails')
  cal = readRDS(path_file(paths, 'calibration_table'))
  directions = nearby$directions
  target = nearby$target
  months = nearby$months
  group_seeds = setNames(vapply(directions$direction, function(d) derive_seed(CV_SEED, 'buffered_cv', d), 0L),
                         directions$direction)
  groups = splits = list()
  validation = feasibility = NULL
  for (d in directions$direction) {
    tail = membership_for(nearby, cal, d)
    clustered = buffered_groups(cal, tail, group_seeds[[d]])
    for (k in seq_along(clustered)) {
      split = paste0(d, '_g', k)
      group = groups[[split]] = clustered[[k]]
      excluded = buffered_excluded(cal, tail, group, buffer_km)
      for (m in months) {
        complete = complete_rows(cal, m)
        masks = list(excluded = excluded | !complete, tested = group & complete)
        splits[[split]][[m]] = masks
        cells = validation_cells(cal, group, directions, m, split, excluded = excluded)
        cells$selected = cells$group %in% target$group[target$weight > 0]
        scored = cells[cells$selected, ]
        feasibility = rbind(feasibility, data.frame(split = split, direction = d, month = m,
          training_rows = sum(!masks$excluded), scored_cells = nrow(scored),
          blocks = length(unique(cv_block(scored$x, scored$y))),
          nearest_training_km = if (nrow(cells)) min(cells$km) else NA_real_))
        validation = rbind(validation, cells)
      }
    }
  }
  feasibility$usable = feasibility$training_rows >= 748 & feasibility$scored_cells > 0
  f = match(paste(validation$holdout, validation$month), paste(feasibility$split, feasibility$month))
  direction_month = paste(feasibility$direction, feasibility$month)
  usable = which(validation$selected & feasibility$usable[f])
  pooled = split(cv_block(validation$x[usable], validation$y[usable]), direction_month[f[usable]])
  feasibility$direction_month_blocks = lengths(lapply(pooled[direction_month], unique))
  feasibility$feasible = feasibility$usable & feasibility$direction_month_blocks >= CV_MIN_BLOCKS
  validation$feasible = feasibility$feasible[f]

  seeds = c(base = CV_SEED, resample = SEEDS$resample, group_seeds)
  prepared = c(nearby[c('protocol_version', 'md5', 'membership')],
    list(models = CV_MODELS, terms = vapply(CV_MODELS, calibration_terms, ''),
         run_dir = run_dir, nearby_md5 = holdouts_md5(run_dir), buffer_km = buffer_km, seeds = seeds,
         target = target, directions = directions, months = months, groups = groups, splits = splits,
         validation = validation, feasibility = feasibility))
  saveRDS(prepared, cv_file(out_dir, 'holdouts.rds'))
  utils::write.csv(feasibility, cv_file(out_dir, 'feasibility.csv'), row.names = FALSE)
  write_record(out_dir, paths, 'prepare')
  cat(c(paste('nearby holdouts MD5:', prepared$nearby_md5), paste('buffer km:', buffer_km),
        sprintf('seed %s %d', names(seeds[-2]), seeds[-2])), sep = '\n',
      file = cv_file(out_dir, 'record_prepare.txt'), append = TRUE)
  print(feasibility[, c('split', 'month', 'training_rows', 'scored_cells', 'blocks', 'nearest_training_km', 'feasible')],
        row.names = FALSE, digits = 4)
  omitted = feasibility[!feasibility$feasible, ]
  if (nrow(omitted)) {
    cat('Omitted geographic splits and months:\n')
    summary = aggregate(month ~ split, omitted, paste, collapse = ', ')
    for (s in summary$split) {
      group = groups[[s]]
      cat(sprintf('%s (lon %g to %g, lat %g to %g): %s\n', s, min(cal$x[group]), max(cal$x[group]),
                  min(cal$y[group]), max(cal$y[group]), summary$month[summary$split == s]))
    }
  }
}

stage_buffered_fit = function(out_dir, split, months) {
  fitted_against = holdouts_md5(out_dir)
  h = readRDS(cv_file(out_dir, 'holdouts.rds'))
  paths = buffered_paths(h$run_dir)
  check_inputs(h, paths)
  cal = readRDS(path_file(paths, 'calibration_table'))
  for (m in months) {
    feasible = h$feasibility$feasible[h$feasibility$split == split & h$feasibility$month == m]
    if (length(feasible) != 1) stop('split or month was not frozen in the prepare stage')
    if (!feasible) { cat(split, m, ': not feasible; not fitted\n'); next }
    masks = h$splits[[split]][[m]]
    cells = h$validation[h$validation$holdout == split & h$validation$month == m, ]
    file = cv_file(out_dir, sprintf('predictions_%s_%s.rds', split, m))
    summary = cv_file(out_dir, sprintf('fit_summary_%s_%s.csv', split, m))
    if (cv_fit_split(split, m, CV_MODELS, cal[!masks$excluded, ], cal[masks$tested, ], cells, file, summary, fitted_against))
      write_record(out_dir, paths, sprintf('fit_%s_%s', split, m))
  }
}

stage_buffered_score = function(out_dir) {
  h = readRDS(cv_file(out_dir, 'holdouts.rds'))
  needed = h$feasibility[h$feasibility$feasible, ]
  predictions = if (nrow(needed))
    read_predictions(out_dir, cv_file(out_dir, sprintf('predictions_%s_%s.rds', needed$split, needed$month)))
  frozen = h$validation[h$validation$feasible, ]
  choice = cv_score_predictions(predictions, frozen, h$target, frozen$selected, h$seeds[['resample']])$choice
  coverage = h$target
  coverage$represented = coverage$group %in% frozen$group[frozen$selected]
  coverage$represented_weight = coverage$weight * coverage$represented / sum(coverage$weight)
  nearby = utils::read.csv(cv_file(h$run_dir, 'scores.csv'))
  cols = c('model', 'score', 'rmse', 'difference', 'se_difference', 'chosen')
  comparison = merge(nearby[, cols], choice[, cols], by = 'model', suffixes = c('_nearby', '_buffered'), sort = FALSE)
  utils::write.csv(choice, cv_file(out_dir, 'scores.csv'), row.names = FALSE)
  utils::write.csv(cv_fit_status(predictions), cv_file(out_dir, 'fit_status.csv'), row.names = FALSE)
  utils::write.csv(coverage, cv_file(out_dir, 'coverage.csv'), row.names = FALSE)
  utils::write.csv(frozen[, c('holdout', 'month', 'x', 'y', 'km', 'distance', 'selected')],
                   cv_file(out_dir, 'achieved_distances.csv'), row.names = FALSE)
  utils::write.csv(comparison, cv_file(out_dir, 'comparison.csv'), row.names = FALSE)
  invisible(choice)
}

if (sys.nframe() == 0L) {
  args = commandArgs(trailingOnly = TRUE)
  usage = 'usage: Rscript tools/cross_validate_buffered.R prepare <run-dir> <out-dir> <buffer-km> | fit <out-dir> <split> <month> [...] | score <out-dir>'
  if (length(args) < 2 || !args[1] %in% c('prepare', 'fit', 'score') ||
      (args[1] == 'prepare' && length(args) != 4) || (args[1] == 'fit' && length(args) < 4) ||
      (args[1] == 'score' && length(args) != 2)) stop(usage, call. = FALSE)
  if (args[1] == 'fit') suppressPackageStartupMessages(library(mgcv))
  switch(args[1],
    prepare = stage_buffered_prepare(args[2], args[3], as.numeric(args[4])),
    fit = stage_buffered_fit(args[2], args[3], check_months(args[-(1:3)])),
    score = stage_buffered_score(args[2]))
}
