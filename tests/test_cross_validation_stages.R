# Fit/score integration on a small frozen fixture. Fits are deterministic stand-ins; no GAM is fit.
# The fixture deliberately contains a failed candidate and far validation rows.
suppressMessages(source('tools/cv_cover_value.R'))   # brings tools/cross_validate_albedo.R
CV_RESAMPLES = 20L
run_dir = file.path(tempfile('cv2_stages_'), 'run')
dir.create(run_dir, recursive = TRUE)
invisible(file.copy('config.R', file.path(run_dir, 'config_used.R')))
paths = pipeline_paths(NULL, redirected_paths(run_dir))
cal = data.frame(x = c(-78, -77, -76, -75, -74, -73, -72, -71, -75, -73, -120, -121),
                  y = c(41, 42, 43, 44, 45, 46, 42, 43, 42, 45, 60, 61), elev = seq_len(12),
                  OL = c(.4, .5, .2, .3, .4, .1, .2, .3, .1, .05, .1, .05),
                  ET = c(.3, .1, .2, .4, .4, .5, .3, .2, .8, .85, .7, .8))
cal$ST = 1 - cal$OL - cal$ET
cal$jan = seq(.2, .31, length.out = 12)
cal$jan[3] = NA_real_
cal$feb = seq(.3, .41, length.out = 12)
for (name in c('calibration_table', 'lct_paleo', 'albedo_differences')) {
  file = path_file(paths, name)
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  saveRDS(cal, file)
}
directions = data.frame(direction = c('d1', 'd2'), angle = c(90, -30))
membership = data.frame(cal[, c('x', 'y')], d1 = seq_len(nrow(cal)) > 8, inrange = seq_len(nrow(cal)) %in% c(1, 4))
months = c('jan', 'feb')
validation = do.call(rbind, lapply(months, function(m) validation_cells(cal, membership$d1, directions, m, 'd1')))
validation$feasible = TRUE
# Geography is measured from actual monthly complete rows (January's missing row is not training).
jan = validation[validation$month == 'jan', ]
train = complete_rows(cal, 'jan') & !membership$d1
stopifnot(isTRUE(all.equal(jan$km, nearest_km(jan$x, jan$y, cal$x[train], cal$y[train]))),
          any(validation$km < 250), any(validation$km >= 250),
          jan$km[1] > validation$km[validation$month == 'feb'][1])
target = data.frame(group = c(unique(validation$group), 'jan d2 [0.05,0.1)'), weight = 1)
validation$selected = cv_scoring_rows(validation, target)
inrange_cells = do.call(rbind, lapply(months, function(m) validation_cells(cal, membership$inrange, directions, m, 'inrange')))
# Saved, like protocol 2's holdouts, before loc100_varying was appended: they list the first fifteen.
holdouts = list(protocol_version = 2L, models = CV_MODELS[1:15], terms = vapply(CV_MODELS[1:15], calibration_terms, ''),
                coefficients = CV_COEFFICIENTS[1:15], directions = directions, membership = membership,
                feasibility = data.frame(holdout = 'd1', month = months, feasible = TRUE), validation = validation,
                target = target, inrange = data.frame(month = months, feasible = TRUE), inrange_cells = inrange_cells,
                months = months, analysis = run_config(run_dir)$analysis, md5 = unname(input_md5(paths)))
saveRDS(holdouts, cv_file(run_dir, 'holdouts.rds'))
seen = list()
train_key = function(month, train) paste(month, paste(train$x, train$y, collapse = '/'))
fit_and_predict = function(id, month, train, valid) {
  key = train_key(month, train)
  if (!is.null(seen[[key]])) stopifnot(identical(seen[[key]], train))
  seen[[key]] <<- train
  out = data.frame(model = id, predicted = rep(mean(train[[month]]) + .001 * match(id, CV_MODELS), nrow(valid)),
                    converged = !(id == 'loc12_tp50' && month == 'jan'), status = 'stand-in', warnings = '', retries = 0L, attempts = 'stand-in')
  attr(out, 'fit_summary') = data.frame(term = 'elevation', edf = 2, smoothing_parameter = 1)
  out
}
invisible(capture.output({ stage_fit(run_dir, paths, 'd1', months); stage_score(run_dir, paths) }))
# The no-cover models (tools/cv_cover_value.R) stand in as their baselines: each must train on a table the finished
# CV trained on (seen), score as its baseline row by row, and leave the finished files unchanged.
cover_twin = function(stand_in) { force(stand_in); function(id, month, train, valid) {
  stopifnot(identical(seen[[train_key(month, train)]], train))
  transform(stand_in(sub('nocover', 'linear', id), month, train, valid), model = id)
} }
cover_value = function(cv_dir, splits) {
  finished = tools::md5sum(list.files(cv_file(cv_dir, ''), '\\.(rds|csv)$', full.names = TRUE))
  invisible(capture.output({ for (s in splits) stage_cover_fit(cv_dir, s, months); out = stage_cover_score(cv_dir) }))
  stopifnot(identical(finished, tools::md5sum(names(finished))), all(out$difference_vs_loc12_linear[out$model == 'loc12_nocover'] == 0),
            all(out$difference_vs_loc100_linear[out$model == 'loc100_nocover'] == 0), !any(NOCOVER_MODELS %in% c(CV_MODELS, names(CV_COEFFICIENTS))))
}
stand_in = fit_and_predict; fit_and_predict = cover_twin(stand_in); cover_value(run_dir, 'd1')
# A no-cover file missing one frozen row is refused, never scored on fewer rows.
file = cover_file(run_dir, 'predictions_d1_jan.rds'); p = readRDS(file)
saveRDS(structure(p[-1, ], holdouts_md5 = attr(p, 'holdouts_md5')), file)
stopifnot(grepl('every frozen validation row', tryCatch({ stage_cover_score(run_dir); '' }, error = conditionMessage)))
fit_and_predict = stand_in
out = function(name) utils::read.csv(cv_file(run_dir, name))
score_before = readLines(cv_file(run_dir, 'scores.csv'))
scores = out('scores.csv')
stopifnot(!scores$eligible[scores$model == 'loc12_tp50'], any(scores$chosen), all(scores$represented < 1),
          scores$coefficients[scores$model == 'loc100_varying'] == 157,
          file.exists(cv_file(run_dir, 'fit_summary_d1_jan.csv')),
          !any(grepl('AIC', names(out('fit_summary_d1_jan.csv')))))
# Independently hand-scored from this fixture, including the unrepresented third group.
linear_score = scores[scores$model == 'lin_cover_noloc', ]
stopifnot(nrow(linear_score) == 1L,
          abs(linear_score$score - 0.002323295918367347) < 1e-15,
          abs(linear_score$represented - 2 / 3) < 1e-15)
notes = readLines(cv_file(run_dir, 'selection_notes.txt'))
stopifnot(paste('Chosen:', scores$model[scores$chosen]) %in% notes,
          any(grepl('Model 8 completed every required fit', notes, fixed = TRUE)))
# The manual score uses only the frozen positive-target nearby rows, all configurations together.
p = read_predictions(run_dir, cv_file(run_dir, paste0('predictions_d1_', months, '.rds')))
errors = wide_by_model(p, c('holdout', 'month', 'x', 'y', 'group', 'km'),
                       ifelse(p$converged, (p$predicted - p$observed)^2, NA), CV_MODELS)
errors$block = cv_block(errors$x, errors$y)
manual = cv_score(errors[cv_scoring_rows(errors, target), ], target, CV_MODELS, SEEDS$resample)
stopifnot(isTRUE(all.equal(unname(manual$score), scores$score)))
by_distance = out('by_distance.csv')
shares = unique(by_distance[by_distance$region == 'all', c('holdout', 'own_direction', 'km_band', 'cover_band', 'score_weight_share')])
stopifnot(isTRUE(all.equal(sum(shares$score_weight_share), 1)),
          all(by_distance$score_weight_share[by_distance$km_band %in% c('[250,500)', '[500,Inf)')] == 0),
          all(by_distance$difference[by_distance$model == 'mod8'] == 0, na.rm = TRUE),
          any(by_distance$missing_prediction_pairs[by_distance$model == 'loc12_tp50'] > 0),
          all(c('own_direction', 'signed_error', 'cells', 'blocks', 'positive_target_count', 'represented', 'missing') %in% names(by_distance)))
# In-range is exactly model 8 and the winner; diagnostics cannot change the selection.
invisible(capture.output({ stage_fit(run_dir, paths, 'inrange', months); stage_score(run_dir, paths) }))
stopifnot(identical(readLines(cv_file(run_dir, 'scores.csv')), score_before),
          setequal(out('inrange_scores.csv')$model, unique(c('mod8', scores$model[scores$chosen]))))
# A candidate appended to a finished run: with its rows removed, the fit stage fits only it (both
# months) and keeps every saved row; a repeat fits nothing.
stand_in = fit_and_predict; fitted_ids = character()
fit_and_predict = function(id, month, train, valid) { fitted_ids <<- c(fitted_ids, id); stand_in(id, month, train, valid) }
files = cv_file(run_dir, paste0('predictions_d1_', months, '.rds'))
before = lapply(files, readRDS)
for (i in seq_along(files)) saveRDS(structure(before[[i]][before[[i]]$model != 'loc100_varying', ], holdouts_md5 = holdouts_md5(run_dir)), files[i])
invisible(capture.output(stage_fit(run_dir, paths, 'd1', months)))
stopifnot(identical(fitted_ids, rep('loc100_varying', 2)),
          all(mapply(function(f, b) isTRUE(all.equal(readRDS(f), b, check.attributes = FALSE)), files, before)))
invisible(capture.output(stage_fit(run_dir, paths, 'd1', months)))
stopifnot(length(fitted_ids) == 2)
fit_and_predict = stand_in
# All fits failed: preserve reports and make no choice. A missing entire candidate row is an error.
files = cv_file(run_dir, paste0('predictions_d1_', months, '.rds'))
original = lapply(files, readRDS)
for (i in seq_along(files)) {
  failed = original[[i]]
  failed$converged = FALSE
  failed$predicted = NA_real_
  saveRDS(failed, files[i])
}
invisible(capture.output(stage_score(run_dir, paths)))
stopifnot(!any(out('scores.csv')$chosen), !any(out('scores.csv')$eligible), !any(out('scores.csv')$comparison_complete))
notes = readLines(cv_file(run_dir, 'selection_notes.txt'))
stopifnot(any(startsWith(notes, 'No automatic choice:')),
          any(startsWith(notes, 'Model 8 failed a required fit:')))
for (i in seq_along(files)) saveRDS(original[[i]], files[i])
short = original[[1]][-1, ]
attr(short, 'holdouts_md5') = holdouts_md5(run_dir)
saveRDS(short, files[1])
stopifnot(grepl('every frozen validation row', tryCatch({ stage_score(run_dir, paths); '' }, error = conditionMessage)))
saveRDS(original[[1]], files[1])
# An in-range file from different holdouts is refused, as are old protocol-1 holdouts.
inrange_file = cv_file(run_dir, 'predictions_inrange_jan.rds')
r = readRDS(inrange_file)
attr(r, 'holdouts_md5') = 'older holdouts'
saveRDS(r, inrange_file)
message = tryCatch({ invisible(capture.output(stage_score(run_dir, paths))); '' }, error = conditionMessage)
stopifnot(grepl('predictions_inrange_jan.rds', message, fixed = TRUE))
holdouts$protocol_version = 1L
saveRDS(holdouts, cv_file(run_dir, 'holdouts.rds'))
stopifnot(grepl('not from protocol 2', tryCatch({ stage_score(run_dir, paths); '' }, error = conditionMessage)))
# No feasible fold is a reportable no-choice outcome, without fitting or reading predictions.
holdouts$protocol_version = 2L
holdouts$feasibility$feasible = FALSE
saveRDS(holdouts, cv_file(run_dir, 'holdouts.rds'))
invisible(capture.output(stage_score(run_dir, paths)))
stopifnot(!any(out('scores.csv')$chosen), all(out('scores.csv')$missing == 1))
# A run saved before analysis$ice$fraction_source existed (Chris, 18 November 2026): its config_used.R
# and holdouts lack the setting. Fit and score stop on it; with fill_missing both are completed in
# memory only (holdouts.rds keeps the bytes its predictions are tied to) and the scores are as before.
# Against a configuration that names NADI-1 ice, such holdouts still differ.
holdouts$feasibility$feasible = TRUE
holdouts$analysis$ice$fraction_source = NULL
saveRDS(holdouts, cv_file(run_dir, 'holdouts.rds'))
unlink(Sys.glob(cv_file(run_dir, 'predictions_inrange_*.rds')))   # made for other holdouts above
saved_md5 = holdouts_md5(run_dir)
config_lines = readLines('config.R')
source_line = grepl('^ *fraction_source = ', config_lines)
writeLines(config_lines[!source_line], file.path(run_dir, 'config_used.R'))
stopifnot(sum(source_line) == 1, grepl('--fill-missing', tryCatch({ stage_fit(run_dir, paths, 'd1', months); '' }, error = conditionMessage), fixed = TRUE))
invisible(capture.output(suppressWarnings({ stage_fit(run_dir, paths, 'd1', months, fill_missing = TRUE); stage_score(run_dir, paths, fill_missing = TRUE) })))
stopifnot(identical(readLines(cv_file(run_dir, 'scores.csv')), score_before), identical(holdouts_md5(run_dir), saved_md5))
config_lines[source_line] = '      fraction_source = "nadi1_optimal",'
writeLines(config_lines, file.path(run_dir, 'config_used.R'))
stopifnot(grepl('analysis configuration changed since holdouts', tryCatch({ suppressWarnings(stage_score(run_dir, paths, fill_missing = TRUE)); '' }, error = conditionMessage)))
# A complete configuration (the setting written out) against those old holdouts (change review,
# 18 November): strictly they differ; with fill_missing they agree, with one warning that names the
# holdout file and the value assumed for it (the complete configuration fills nothing, so warns
# nothing). holdouts.rds is still not rewritten.
config_lines[source_line] = '      fraction_source = "dalton_ice",'
writeLines(config_lines, file.path(run_dir, 'config_used.R'))
stopifnot(grepl('analysis configuration changed since holdouts', tryCatch({ stage_score(run_dir, paths); '' }, error = conditionMessage)))
warned = character()
invisible(capture.output(withCallingHandlers(stage_score(run_dir, paths, fill_missing = TRUE),
                                             warning = function(w) { warned <<- c(warned, conditionMessage(w)); invokeRestart('muffleWarning') })))
stopifnot(length(warned) == 1, grepl(cv_file(run_dir, 'holdouts.rds'), warned, fixed = TRUE),
          grepl('analysis$ice$fraction_source = "dalton_ice"', warned, fixed = TRUE), identical(holdouts_md5(run_dir), saved_md5))

# Four separated tail groups. Three represent target weight in enough distinct blocks.
suppressMessages(source('tools/cross_validate_buffered.R'))
fit_and_predict = function(...) stop('prepare must not fit a model')
grid = expand.grid(x = seq(-129.5, -75.5), y = seq(23.5, 37.5))
tail = do.call(rbind, lapply(c(-130, -100, -70, -40), function(x)
  expand.grid(x = x + c(-.5, .5), y = c(40.5, 44.5, 45.5))))
ring = nrow(grid) + 1:3
cal = rbind(grid, data.frame(x = c(-129.5, -126.5, -129.5), y = c(47.5, 45.5, 48.5)), tail)
withheld = seq_len(nrow(cal)) > max(ring)
cal$elev = seq_len(nrow(cal))
cal$ET = rep(c(.3, .3, .45), length.out = nrow(cal))
cal$OL = rep(c(.15, .55, .275), length.out = nrow(cal))
cal$ET[ring[1]] = .5
cal$OL[ring[1]] = .25
cal$ET[withheld] = c(.56, rep(.7, 5), rep(.56, 3), rep(.7, 9), rep(.53, 6))
cal$OL[withheld] = (1 - cal$ET[withheld]) / 2
cal$ST = 1 - cal$OL - cal$ET
cal$jan = cal$feb = .2
anchor = which(cal$x == -129.5 & cal$y == 45.5)
cal$feb[anchor] = NA_real_
directions = data.frame(direction = 'd1', angle = 90)
nearby = do.call(rbind, lapply(months, function(m) validation_cells(cal, withheld, directions, m, 'd1')))
target = data.frame(group = as.vector(outer(months, c('d1 [0.05,0.1)', 'd1 [0.1,Inf)'), paste)), weight = 1)
saveRDS(cal, path_file(paths, 'calibration_table'))
saveRDS(list(protocol_version = 2L, models = CV_MODELS, terms = vapply(CV_MODELS, calibration_terms, ''),
             directions = directions, membership = data.frame(cal[c('x', 'y')], d1 = withheld),
             feasibility = data.frame(holdout = 'd1', month = months, cut = .8),
             validation = nearby, target = target, months = months, analysis = run_config(run_dir)$analysis,
             md5 = unname(input_md5(paths))), cv_file(run_dir, 'holdouts.rds'))
zero_dir = file.path(dirname(run_dir), 'zero')
buffer_dir = file.path(dirname(run_dir), 'buffered')
run_file_md5 = function()
  tools::md5sum(list.files(run_dir, all.files = TRUE, full.names = TRUE, recursive = TRUE))
run_before = run_file_md5()
invisible(capture.output({
  stage_buffered_prepare(run_dir, zero_dir, 0)
  stage_buffered_prepare(run_dir, buffer_dir, 250)
}))
zero = readRDS(cv_file(zero_dir, 'holdouts.rds'))
buffered = readRDS(cv_file(buffer_dir, 'holdouts.rds'))
stopifnot(length(buffered$groups) == 4, all(Reduce(`+`, buffered$groups) == withheld))
split = names(buffered$groups)[vapply(buffered$groups, function(g) g[anchor], TRUE)]
jan = buffered$splits[[split]]$jan
feb = buffered$splits[[split]]$feb
# North 222 km and east 234 km leave. North 334 km stays. In February the missing anchor
# is the only group member near the east neighbour, which still leaves.
group = buffered$groups[[split]] & seq_len(nrow(cal)) != anchor
stopifnot(identical(jan$excluded[ring], c(TRUE, TRUE, FALSE)), all(jan$excluded[withheld]),
          !feb$tested[anchor], feb$excluded[ring[2]],
          nearest_km(cal$x[ring[2]], cal$y[ring[2]], cal$x[group], cal$y[group]) >= 250)
matched = function(rows) match(paste(rows$month, rows$calibration_row), paste(nearby$month, nearby$calibration_row))
geometry = setdiff(names(nearby), 'holdout')
cells = buffered$validation
training_rows = vapply(zero$feasibility$month, function(m) sum(complete_rows(cal, m) & !withheld), 0L)
stopifnot(nrow(zero$validation) == nrow(nearby),
          identical(zero$groups, buffered$groups),
          isTRUE(all.equal(zero$validation[geometry], nearby[matched(zero$validation), geometry], check.attributes = FALSE)),
          identical(zero$feasibility$training_rows, unname(training_rows)),
          all(buffered$feasibility$training_rows <= training_rows),
          all(cells$km >= 250), all(cells$distance + 1e-12 >= nearby$distance[matched(cells)]),
          any(cells$distance > nearby$distance[matched(cells)] + 1e-6))

# Pool one .01 and three .09 errors across two splits in the shallower target band.
low_band = cells[cells$feasible & cells$selected & cells$month == 'jan' & cells$ET == .56, ]
stopifnot(setequal(as.integer(table(low_band$holdout)), c(1, 3)),
          !any(cv_scoring_rows(cells, target)), any(buffered$feasibility$scored_cells == 0))

# Losing the .01 row changes January's score. February has one distant cell, too few blocks.
closer = cells$x < -120 & cells$ET == .56
buffered$validation$km = ifelse(cells$month == 'jan' & !closer, 838, 837)
feb_far = which(cells$month == 'feb' & cells$feasible & cells$selected)[1]
buffered$validation$km[feb_far] = 838
saveRDS(buffered, cv_file(buffer_dir, 'holdouts.rds'))
fit_and_predict = function(id, month, train, valid) {
  stopifnot(any(valid$ET > .53))
  seen[[train_key(month, train)]] <<- train
  mse = ifelse(valid$ET == .56, ifelse(valid$x < -120, .01, .09), .07)
  if (id == 'loc12_tp50') mse = mse + ifelse(valid$x < -120, .01, .02)
  data.frame(model = id, predicted = valid[[month]] + sqrt(mse), converged = TRUE, status = 'stand-in')
}
notes = capture.output({
  for (s in names(buffered$groups)) stage_buffered_fit(buffer_dir, s, months)
  stage_buffered_score(buffer_dir)
})
stopifnot(identical(run_file_md5(), run_before))
fit_and_predict = cover_twin(fit_and_predict); cover_value(buffer_dir, names(buffered$groups))
choice = utils::read.csv(cv_file(buffer_dir, 'scores.csv'))
stopifnot(isTRUE(all.equal(choice$score[choice$chosen], .07)))
comparison = utils::read.csv(cv_file(buffer_dir, 'comparison.csv'))
chosen = comparison[comparison$chosen_838km, ]
competitor = comparison[comparison$model == 'loc12_tp50', ]
stopifnot(identical(chosen$model, choice$model[choice$chosen]),
          isTRUE(all.equal(chosen$score_838km, .08)), isTRUE(all.equal(chosen$rmse_838km, sqrt(.08))),
          identical(chosen$represented_838km, .5),
          competitor$difference_838km > 0, competitor$se_difference_838km > 0,
          any(grepl('50.0% of target weight). The 10-block minimum excluded 1 of 2 direction-months.', notes, fixed = TRUE)))
unlink(dirname(run_dir), recursive = TRUE)
cat('test_cross_validation_stages: all tests passed\n')
