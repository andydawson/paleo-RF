# Buffered cross-validation at 590 km (Chris, 11 December 2026): score the six verified fit jobs
# (2026-12-1{1,2}_buffered-cv-fit-{1..6}_report.md) in their shared folder, at the reviewed code bc15a9d.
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
  name = 'buffered-cv-score', commit = 'bc15a9df1645802b3ae4fe55eb38ec7202764ce0', config = 'config.R', scripts = character(),
  checks = list(c('tools/cross_validate_buffered.R', 'score', out), c('-e', checks)),
  rscript = 'tools/rscript.sh', env = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
