# No-cover comparison (issue #36), all fits: the three nearby holdouts and the twelve buffered splits, every month
# (the tool skips split-months already fitted, as the timing job's two, and infeasible ones).
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-fit', c(lapply(paste0('d', 1:3), function(s) cv$fit(cv$nearby, s, cv$months)),
                            lapply(paste0('d', rep(1:3, each = 4), '_g', 1:4), function(s) cv$fit(cv$buffered, s, cv$months))))
