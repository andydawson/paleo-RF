# Verification buffered-cv-prepare-2: PASS

- verdict: **PASS**
- commit: bc15a9df1645802b3ae4fe55eb38ec7202764ce0
- spec: `docs/cc/verification/2026-12-11_buffered-cv-prepare-2.R`
- started 2026-12-11 19:05:10 UTC, finished 2026-12-11 19:51:21 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/bc15a9d` at bc15a9df1645802b3ae4fe55eb38ec7202764ce0; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/buffered-cv-prepare-2`; configuration `.rundirs/buffered-cv-prepare-2/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_cross_validation.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tests/test_cv_separation.R`: exit status 0
- `tests/test_config.R`: exit status 0
- `tests/test_hindcast_comparison.R`: exit status 0
- `-e 
source('tools/cross_validate_albedo.R')
dir.create('.rundirs/buffered-cv-prepare', recursive = TRUE, showWarnings = FALSE)
stopifnot(!dir.exists('.rundirs/buffered-cv-prepare/cv2-holdouts'), file.copy('/home/expert/Documents/contracting/Andria/paleo-RF-verify/4d033ac/.rundirs/cv2-holdouts', '.rundirs/buffered-cv-prepare', recursive = TRUE, copy.date = TRUE))
stopifnot(unlink(cv_file('.rundirs/buffered-cv-prepare/cv2-holdouts', c('scores.csv', 'groups.csv', 'fit_status.csv', 'tuned_months.csv', 'scores_by_month.csv', 'low_open_land.csv', 'by_region.csv', 'by_distance.csv', 'by_distance_month.csv', 'predicted_nearby_depth.csv', 'selection_notes.txt', 'inrange_scores.csv', 'inrange_by_distance.csv', 'inrange_by_region.csv', 'record_score.txt'))) == 0L)
`: exit status 0
- `tools/cross_validate_albedo.R score .rundirs/buffered-cv-prepare/cv2-holdouts --fill-missing`: exit status 0
- `-e 
source('tools/cross_validate_albedo.R')
files = cv_file('.rundirs/buffered-cv-prepare/cv2-holdouts', c('scores.csv', 'groups.csv', 'fit_status.csv', 'tuned_months.csv', 'scores_by_month.csv', 'low_open_land.csv', 'by_region.csv', 'by_distance.csv', 'by_distance_month.csv', 'predicted_nearby_depth.csv', 'selection_notes.txt', 'inrange_scores.csv', 'inrange_by_distance.csv', 'inrange_by_region.csv', 'record_score.txt'))
stopifnot(all(file.exists(files)))
files = files[basename(files) != 'record_score.txt']
saved = file.path('/home/expert/Documents/contracting/Andria/paleo-RF-verify/4d033ac/.rundirs/cv2-holdouts', 'output/cross_validation_v2', basename(files))
stopifnot(identical(unname(tools::md5sum(files)), unname(tools::md5sum(saved))))
cat(length(files), 'nearby score products match the saved run byte for byte
')
`: exit status 0
- `tools/cross_validate_buffered.R prepare .rundirs/buffered-cv-prepare/cv2-holdouts .rundirs/buffered-cv-prepare/buffer-0 0`: exit status 0
- `tools/cross_validate_buffered.R prepare .rundirs/buffered-cv-prepare/cv2-holdouts .rundirs/buffered-cv-prepare/buffer-590 590`: exit status 0
- `tools/cross_validate_buffered.R prepare .rundirs/buffered-cv-prepare/cv2-holdouts .rundirs/buffered-cv-prepare/buffer-838 838`: exit status 0
- `-e 
source('tools/cross_validate_albedo.R')
run = '.rundirs/buffered-cv-prepare/cv2-holdouts'
paths = pipeline_paths(NULL, redirected_paths(run))
cal = readRDS(path_file(paths, 'calibration_table'))
nearby = readRDS(cv_file(run, 'holdouts.rds'))
key = function(r) paste(sub('_g[1-4]$', '', r$holdout), r$month, r$calibration_row)
for (km in c(0, 590, 838)) {
  out = file.path('.rundirs/buffered-cv-prepare', paste0('buffer-', km))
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
  cat('Geometry checked at', km, 'km
')
  if (km > 0) {
    selected = h$validation[h$validation$selected, ]
    for (f in split(h$feasibility, with(h$feasibility, paste(direction, month)))) {
      rows = subset(selected, month == f$month[1] & holdout %in% f$split)
      usable = f$training_rows >= max(CV_COEFFICIENTS) & f$split %in% rows$holdout
      rows = rows[rows$holdout %in% f$split[usable], ]
      blocks = length(unique(cv_block(rows$x, rows$y)))
      stopifnot(all(f$direction_month_blocks == blocks), identical(f$feasible, usable & blocks >= CV_MIN_BLOCKS))
    }
    print(read.csv(cv_file(out, 'feasibility.csv')), row.names = FALSE)
  }
}
`: exit status 0

## Failures

- none
