# No-cover comparison (issue #36), fit job 2 of 3: direction d2, the nearby holdout and its four buffered splits,
# every month (months not feasible are skipped). Start after the timing job; split further if its runtimes say so.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-fit-d2', c(list(cv$fit(cv$nearby, 'd2', cv$months)),
                             lapply(paste0('d2', '_g', 1:4), function(s) cv$fit(cv$buffered, s, cv$months))))
