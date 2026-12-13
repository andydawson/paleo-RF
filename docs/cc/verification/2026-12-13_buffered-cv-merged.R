# Buffered cross-validation merged with chris-dev (snow mixing) at 7cc91a5, before merging back (Chris approved the
# merge, 13 December 2026): score again from the six verified fit jobs, and run the tests the merge touches.
# Scoring reads every feasible split-month's predictions and stops if one is missing or made for other holdouts.
out = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/buffered-590-fits'

checks = sprintf("
dir = file.path('%s', 'output', 'cross_validation_v2')
read = function(name) read.csv(file.path(dir, paste0(name, '.csv')))
feasibility = read('feasibility')
stopifnot(sum(feasibility$feasible) == 135L)
status = read('fit_status')
stopifnot(nrow(unique(status[c('holdout', 'month')])) == 135L)
cat('fits not converged:', sum(!status$converged), 'of', nrow(status), '\\n')
print(status[!status$converged, ], row.names = FALSE)
print(read('comparison'), row.names = FALSE, digits = 4)
", out)

list(
  name = 'buffered-cv-merged', commit = '7cc91a524a56817cae922fcd0fd97777e6442c05', config = 'config.R', scripts = character(),
  checks = c(list(c('tools/cross_validate_buffered.R', 'score', out), c('-e', checks)),
    as.list(file.path('tests', c('test_cross_validation.R', 'test_cross_validation_stages.R', 'test_cv_separation.R', 'test_snow_mixing.R',
                                 'test_config.R', 'test_paths.R', 'test_hindcast_comparison.R', 'test_check_merge_evidence.R')))),
  rscript = 'tools/rscript.sh', env = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
