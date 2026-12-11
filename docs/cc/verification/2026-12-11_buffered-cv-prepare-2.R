# Re-run of 2026-12-10_buffered-cv-prepare.R at the commit adding the correlation column and the 838 km re-score (code changed in the shared block count). Protocol 2 score parity and buffered feasibility before Chris chooses a distance.
source_run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/4d033ac/.rundirs/cv2-holdouts'
scratch = '.rundirs/buffered-cv-prepare'
run = file.path(scratch, 'cv2-holdouts')
distances = c(0, 590, 838)
out = file.path(scratch, paste0('buffer-', distances))
score_files = c('scores.csv', 'groups.csv', 'fit_status.csv', 'tuned_months.csv', 'scores_by_month.csv',
                'low_open_land.csv', 'by_region.csv', 'by_distance.csv', 'by_distance_month.csv',
                'predicted_nearby_depth.csv', 'selection_notes.txt', 'inrange_scores.csv',
                'inrange_by_distance.csv', 'inrange_by_region.csv', 'record_score.txt')
files = paste(shQuote(score_files), collapse = ', ')

# Re-run of 2026-12-10_buffered-cv-prepare.R at the commit adding the correlation column and the 838 km re-score (code changed in the shared block count). Remove the score products in the copy so the comparison requires them to be regenerated.
copy = sprintf("
source('tools/cross_validate_albedo.R')
dir.create('%s', recursive = TRUE, showWarnings = FALSE)
stopifnot(!dir.exists('%s'), file.copy('%s', '%s', recursive = TRUE, copy.date = TRUE))
stopifnot(unlink(cv_file('%s', c(%s))) == 0L)
", scratch, run, source_run, scratch, run, files)

parity = sprintf("
source('tools/cross_validate_albedo.R')
files = cv_file('%s', c(%s))
stopifnot(all(file.exists(files)))
files = files[basename(files) != 'record_score.txt']
saved = file.path('%s', 'output/cross_validation_v2', basename(files))
stopifnot(identical(unname(tools::md5sum(files)), unname(tools::md5sum(saved))))
cat(length(files), 'nearby score products match the saved run byte for byte\n')
", run, files, source_run)

geometry = sprintf("
source('tools/cross_validate_albedo.R')
run = '%s'
paths = pipeline_paths(NULL, redirected_paths(run))
cal = readRDS(path_file(paths, 'calibration_table'))
nearby = readRDS(cv_file(run, 'holdouts.rds'))
key = function(r) paste(sub('_g[1-4]$', '', r$holdout), r$month, r$calibration_row)
for (km in c(0, 590, 838)) {
  out = file.path('%s', paste0('buffer-', km))
  h = readRDS(cv_file(out, 'holdouts.rds'))
  stopifnot(!anyDuplicated(key(h$validation)), setequal(key(h$validation), key(nearby$validation)))
  for (i in seq_len(nrow(h$feasibility))) {
    f = h$feasibility[i, ]
    split = h$splits[[f$split]][[f$month]]
    complete = complete_rows(cal, f$month)
    train = !split$excluded
    original = complete & !membership_for(nearby, cal, f$direction)
    rows = subset(h$validation, holdout == f$split & month == f$month)
    saved = nearby$validation[match(key(rows), key(nearby$validation)), ]
    stopifnot(identical(rows$calibration_row, which(split$tested)), sum(train) == f$training_rows)
    if (km == 0) {
      cols = setdiff(names(saved), c('holdout', 'feasible', 'selected'))
      stopifnot(identical(train, original),
                isTRUE(all.equal(rows[, cols], saved[, cols], tolerance = 0, check.attributes = FALSE)))
    } else {
      nearest = nearest_km(rows$x, rows$y, cal$x[train], cal$y[train])
      stopifnot(identical(nearest, rows$km), all(nearest >= km), all(!train | original),
                all(rows$distance + 1e-12 >= saved$distance))
    }
  }
  cat('Geometry checked at', km, 'km\n')
  if (km > 0) {
    selected = h$validation[h$validation$selected, ]
    for (f in split(h$feasibility, with(h$feasibility, paste(direction, month)))) {
      rows = subset(selected, month == f$month[1] & holdout %%in%% f$split)
      usable = f$training_rows >= max(CV_COEFFICIENTS) & f$split %%in%% rows$holdout
      rows = rows[rows$holdout %%in%% f$split[usable], ]
      blocks = length(unique(cv_block(rows$x, rows$y)))
      stopifnot(all(f$direction_month_blocks == blocks), identical(f$feasible, usable & blocks >= CV_MIN_BLOCKS))
    }
    print(read.csv(cv_file(out, 'feasibility.csv')), row.names = FALSE)
  }
}
", run, scratch)

list(
  name = 'buffered-cv-prepare-2', commit = 'bc15a9df1645802b3ae4fe55eb38ec7202764ce0', config = 'config.R', scripts = character(),
  checks = c(list('tests/test_cross_validation.R', 'tests/test_cross_validation_stages.R',
                  'tests/test_cv_separation.R',
                  'tests/test_config.R', 'tests/test_hindcast_comparison.R', c('-e', copy),
                  c('tools/cross_validate_albedo.R', 'score', run, '--fill-missing'), c('-e', parity)),
             lapply(seq_along(distances), function(i) c('tools/cross_validate_buffered.R', 'prepare', run, out[i], distances[i])),
             list(c('-e', geometry))),
  rscript = 'tools/rscript.sh', env = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
