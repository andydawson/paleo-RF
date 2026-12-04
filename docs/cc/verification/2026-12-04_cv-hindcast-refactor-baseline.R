# The reference for the hindcast-comparison refactor (hemlock snow comparison, 4 December 2026): the
# CV comparison tool BEFORE its run readers, record, table writer, saved-fit check and area mean moved
# into R/hindcast_comparison.R, on the inputs of its 16 November verification, with --fill-missing.
# No pipeline script runs and no model is fitted. Run it before
# 2026-12-04_hemlock-snow-comparison.R, which compares the refactored tool's outputs with these.
verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
list(
  name    = 'cv-hindcast-refactor-baseline',
  commit  = 'a1828555ba93b119f3249ef4fbfdd31fa5d9dc10',   # the branch's base, before the refactor
  config  = 'config.R',
  scripts = character(),
  checks  = list(c('tools/compare_cv_hindcasts.R', '.rundirs/cv-hindcast-refactor-baseline/comparison',
                   file.path(verify, '1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2'),
                   file.path(verify, 'f05628d/.rundirs/cv-mod8'), file.path(verify, '1d31cfc/.rundirs/cv2-winner'),
                   file.path(verify, 'e82f399/.rundirs/cv-chosen'), '--fill-missing')),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
