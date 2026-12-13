# Re-run of 2026-12-10_cv-ranges.R at the commit adding the correlation-at-buffer column. Check ranges on protocol 2's saved predictions against the verified 4 December scores.
run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'
baseline = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/a3df6c3/.rundirs/cv-autocorr-check-4/out'
out = '.rundirs/cv-ranges/out'

table_checks = sprintf("
baseline = '%s'
out = '%s'
read_table = function(dir, name) read.csv(file.path(dir, paste0(name, '.csv')))
# The run predates loc100_varying, whose rows are empty here; every original row must be unchanged.
for (name in c('distance_scores', 'distance_feasibility', 'far_by_direction', 'far_by_block', 'far_at_place')) {
  new = read_table(out, name)
  if (!is.null(new$model)) new = new[new$model != 'loc100_varying', ]
  rownames(new) = NULL
  if (!identical(new, read_table(baseline, name))) stop(name, ' differs from the 4 December baseline')
}
original = read_table(baseline, 'semivariogram')
raw = subset(read_table(out, 'semivariogram'), errors == 'raw', select = names(original))
rownames(raw) = NULL
stopifnot(nrow(raw) == 1512L, identical(raw, original))

# Each original model, month and holdout must still be represented exactly once.
series = function(rows) with(rows, paste(model, month, holdout))
expected = unique(series(original))
ranges = read_table(out, 'semivariogram_ranges')
stopifnot(nrow(ranges) == 72L, sum(ranges$correlation_at_buffer[ranges$model == 'lin_cover_noloc'] == 0, na.rm = TRUE) == 17L, !anyDuplicated(series(ranges)), setequal(series(ranges), expected))
cat('cv-ranges: unchanged scores and one range row per series\\n')
", baseline, out)

list(
  name    = 'cv-ranges-2',
  commit  = 'bc15a9df1645802b3ae4fe55eb38ec7202764ce0',
  config  = 'config.R',
  scripts = character(),
  checks  = list('tests/test_cross_validation.R',
                 'tests/test_cross_validation_stages.R',
                 c('tools/check_cv_far_cells.R', run, out),
                 c('-e', table_checks)),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
