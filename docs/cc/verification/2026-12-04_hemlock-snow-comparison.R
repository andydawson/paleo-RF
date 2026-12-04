# The hemlock snow comparison (design approved by Chris, 4 December 2026:
# docs/cc/2026-12-04_hemlock_snow_comparison_reconciliation_codex_gpt6astra.md). Two things are shown:
#   1. The refactor of tools/compare_cv_hindcasts.R changes nothing: on the inputs of its 16 November
#      verification its five tables and four figures are byte-identical to those of the tool before
#      the refactor (2026-12-04_cv-hindcast-refactor-baseline.R, run first), and its record differs
#      only in the time and code-version lines.
#   2. tools/compare_hemlock_snow.R on the all-days, snowy and snow-free runs: 34 rows (the snowy run
#      has no July or August), the same cells and area for every run of a month, and the all-days rows
#      equal to the CV tool's own northeast numbers for the same run (loc100_linear), whose predictions
#      are byte-identical to the all-days run's and whose forcing agrees with it in value (the two
#      forcing files' MD5 sums differ).
# The tool itself stops unless every fit used its month's calibration rows, the saved fitted albedo
# at the four slices is the fit's, every saved forcing step is reproduced from the saved albedo, and
# the ice-free steps sum to the change between the interval's ends.
verify    = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
cv        = file.path(verify, '1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2')
baseline  = file.path(verify, 'a182855/.rundirs/cv-hindcast-refactor-baseline/comparison')
out       = '.rundirs/hemlock-snow-comparison/cv_comparison'
hemlock   = '.rundirs/hemlock-snow-comparison/hemlock'

refactor_checks = sprintf("
baseline = '%s'; out = '%s'
files = c('albedo_by_month_slice.csv', 'forcing_by_period.csv', 'northeast_by_month.csv', 'validation_and_tested_limits.csv',
          'geographic_support_by_month.csv', 'albedo_series.png', 'albedo_difference_maps.png', 'forcing_difference_maps.png',
          'northeast_cover_response_apr_may.png')
stopifnot(all(file.exists(file.path(baseline, files))), identical(unname(tools::md5sum(file.path(out, files))), unname(tools::md5sum(file.path(baseline, files)))))
version_line = function(lines) grepl('^(time|commit|branch|uncommitted changes):', lines)
before = readLines(file.path(baseline, 'record.txt')); after = readLines(file.path(out, 'record.txt'))
stopifnot(sum(version_line(before)) == 4, identical(before[!version_line(before)], after[!version_line(after)]))
cat('the refactored CV tool: tables and figures byte-identical, record identical apart from time and version\\n')
", baseline, out)

hemlock_checks = sprintf("
read = function(file) read.csv(file, comment.char = '#')
h = read(file.path('%s', 'hemlock_by_month_and_run.csv'))
months = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec')
stopifnot(nrow(h) == 34, identical(unique(h$month), months), !any(h$run == 'snowy' & h$month %%in%% c('jul', 'aug')),
          identical(as.vector(table(h$run)[c('all_days', 'snowy', 'snow_free')]), c(12L, 10L, 12L)),
          all(tapply(h$cells, h$month, function(v) length(unique(v)) == 1)), all(tapply(h$area_m2, h$month, function(v) length(unique(v)) == 1)),
          all(is.finite(as.matrix(h[, -(1:2)]))))
# The all-days rows against the CV tool's loc100_linear rows (northeast table; HadGEM3 vegetation part of 4.5 - 6 ka).
days = h[h$run == 'all_days', ]
cv = read(file.path('%s', 'northeast_by_month.csv')); cv = cv[cv$run == 'loc100_linear', ]; cv = cv[match(days$month, cv$month), ]
f = read(file.path('%s', 'forcing_by_period.csv'))
f = f[f$region == 'northeast' & f$kernel == 'hadgem' & f$run == 'loc100_linear' & f$period == '4.5 - 6 ka', ]; f = f[match(days$month, f$month), ]
stopifnot(all(cv$cells == days$cells), max(abs(cv$change_6_to_4.5ka - days$change_6_to_4.5ka)) < 1e-12,
          max(abs(cv$change_6_to_4.5ka_simulated - days$change_6_to_4.5ka_simulated)) < 1e-12,
          max(abs(f$vegetation_forcing - days$vegetation_forcing_simulated)) < 1e-12, all(f$area_m2 == days$area_m2))
cat('hemlock-snow-comparison: every table check passed\\n')
", hemlock, out, out)

list(
  name    = 'hemlock-snow-comparison',
  commit  = '0a531b220d902b4998943a9034117232783bb835',
  config  = 'config.R',
  scripts = character(),
  checks  = list('tests/test_hindcast_comparison.R',
                 c('tools/compare_cv_hindcasts.R', out, cv, file.path(verify, 'f05628d/.rundirs/cv-mod8'),
                   file.path(verify, '1d31cfc/.rundirs/cv2-winner'), file.path(verify, 'e82f399/.rundirs/cv-chosen'), '--fill-missing'),
                 c('-e', refactor_checks),
                 c('tools/compare_hemlock_snow.R', hemlock, file.path(verify, '50649fb/.rundirs/full-run-dalton'),
                   file.path(verify, '85057e2/.rundirs/loc100-snowy-full'), file.path(verify, '85057e2/.rundirs/loc100-snowfree-full')),
                 c('-e', hemlock_checks)),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
