# No-cover comparison (issue #36), fit job 1 of 3: direction d1, the nearby holdout and its four buffered splits,
# every month (months not feasible are skipped). Start after the timing job; split further if its runtimes say so.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-fit-d1', c(list(cv$fit(cv$nearby, 'd1', cv$months)),
                             lapply(paste0('d1', '_g', 1:4), function(s) cv$fit(cv$buffered, s, cv$months))))
