# tools/cv_cover_value.R on a small frozen fixture (as test_cross_validation_stages.R): the no-cover models are
# never CV candidates, and they are scored on exactly the finished CV's rows. Fits are stand-ins; no GAM is fit.
suppressMessages(source('tools/cv_cover_value.R'))
stopifnot(all(NOCOVER_MODELS %in% names(CALIBRATION_MODELS)), !any(NOCOVER_MODELS %in% c(CV_MODELS, names(CV_COEFFICIENTS))))
CV_RESAMPLES = 20L
run_dir = tempfile('cover_value_')
cal = data.frame(x = c(-78:-71, -75, -73, -120, -121), y = c(41:46, 42, 43, 42, 45, 60, 61), elev = 1:12,
                 OL = c(.4, .5, .2, .3, .4, .1, .2, .3, .1, .05, .1, .05), ET = c(.3, .1, .2, .4, .4, .5, .3, .2, .8, .85, .7, .8))
cal = transform(cal, ST = 1 - OL - ET, jan = seq(.2, .31, length.out = 12), feb = seq(.3, .41, length.out = 12))
for (name in c('calibration_table', 'lct_paleo', 'albedo_differences')) {
  dir.create(dirname(path_file(buffered_paths(run_dir), name)), recursive = TRUE, showWarnings = FALSE)
  saveRDS(cal, path_file(buffered_paths(run_dir), name))
}
directions = data.frame(direction = 'd1', angle = 90)
validation = do.call(rbind, lapply(c('jan', 'feb'), function(m) validation_cells(cal, 1:12 > 8, directions, m, 'd1')))
validation$feasible = TRUE
saveRDS(list(protocol_version = 2L, models = CV_MODELS, terms = vapply(CV_MODELS, calibration_terms, ''),
             membership = data.frame(cal[, c('x', 'y')], d1 = 1:12 > 8), validation = validation,
             feasibility = data.frame(holdout = 'd1', month = c('jan', 'feb'), feasible = TRUE),
             target = data.frame(group = unique(validation$group), weight = 1), md5 = unname(input_md5(buffered_paths(run_dir)))),
        cv_file(run_dir, 'holdouts.rds'))
# Each no-cover stand-in predicts what its baseline does, row by row: any misaligned row would show a difference.
fit_and_predict = function(id, month, train, valid) data.frame(model = id, predicted = valid$elev / 100 + .01 * grepl('100', id),
  converged = TRUE, status = 'stand-in', warnings = '', retries = 0L, attempts = 'stand-in')
h = cover_holdouts(run_dir)
for (m in c('jan', 'feb')) with(split_rows(h, readRDS(path_file(h$paths, 'calibration_table')), 'd1', m),
  cv_fit_split('d1', m, COVER_BASELINES, train, valid, cells, cv_file(run_dir, sprintf('predictions_d1_%s.rds', m)), tempfile(), holdouts_md5(run_dir)))
outputs = function() tools::md5sum(list.files(dirname(cv_file(run_dir, 'holdouts.rds')), '\\.rds$', full.names = TRUE))
finished = outputs()
invisible(capture.output({ stage_cover_fit(run_dir, 'd1', c('jan', 'feb')); s = stage_cover_score(run_dir) }))
stopifnot(identical(finished, outputs()), nrow(s) == 4,
          s$difference_vs_loc12_linear[s$model == 'loc12_nocover'] == 0, s$se_difference_vs_loc12_linear[s$model == 'loc12_nocover'] == 0,
          s$difference_vs_loc100_linear[s$model == 'loc100_nocover'] == 0, s$difference_vs_loc12_linear[s$model == 'loc100_nocover'] != 0)
# A no-cover file missing one frozen row is refused, never scored on fewer rows.
file = cover_file(run_dir, 'predictions_d1_jan.rds')
p = readRDS(file); saveRDS(structure(p[-1, ], holdouts_md5 = attr(p, 'holdouts_md5')), file)
stopifnot(grepl('every frozen validation row', tryCatch({ stage_cover_score(run_dir); '' }, error = conditionMessage)))
cat("test_cv_cover_value: all tests passed\n")
