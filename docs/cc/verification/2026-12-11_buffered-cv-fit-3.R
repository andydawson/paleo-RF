# Buffered cross-validation fits at 590 km (Chris, 11 December 2026), job 3 of 6: two of the twelve groups, every
# month (months not feasible are skipped by the fit stage). All six jobs write to one shared folder, a copy of the
# verified 590 km preparation (2026-12-11_buffered-cv-prepare_report.md, holdouts.rds MD5 6242e5a6...). Each job
# is pinned to a different commit with code identical to 57b3cbb, so the six run in separate worktrees.
out = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/buffered-590-fits'
splits = paste0(c('d1', 'd1', 'd1', 'd1', 'd2', 'd2', 'd2', 'd2', 'd3', 'd3', 'd3', 'd3'), '_g', rep(1:4, 3))[c(3, 3 + 6)]
months = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec')

list(
  name = 'buffered-cv-fit-3', commit = '199daf3fe2e60b3ce18aea41347e8e5de4d860c2', config = 'config.R', scripts = character(),
  checks = lapply(splits, function(s) c('tools/cross_validate_buffered.R', 'fit', out, s, months)),
  rscript = 'tools/rscript.sh', env = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
