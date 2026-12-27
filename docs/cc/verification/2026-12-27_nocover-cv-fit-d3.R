# No-cover comparison (issue #36), fit job 3 of 3: direction d3, the nearby holdout and its four buffered splits,
# every month (months not feasible are skipped). Start after the timing job; split further if its runtimes say so.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-fit-d3', c(list(cv$fit(cv$nearby, 'd3', cv$months)),
                             lapply(paste0('d3', '_g', 1:4), function(s) cv$fit(cv$buffered, s, cv$months))))
